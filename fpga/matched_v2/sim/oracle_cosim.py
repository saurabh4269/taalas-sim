#!/usr/bin/env python3
"""Drive matched RTL cosim with WP01 oracle scoreboard (simulated)."""

from __future__ import annotations

import json
import random
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.oracle.accumulate import SIGNED_A8_PROBE, contribution_op  # noqa: E402
from eval.matched_v2.oracle.checkpoint import load_b2_q, load_pr16_b1_q, load_t16_b0_q  # noqa: E402
from eval.matched_v2.oracle.codec import trits_from_word  # noqa: E402
from eval.matched_v2.oracle.scoreboard import (  # noqa: E402
    DutResponse,
    Mismatch,
    Scoreboard,
)
from eval.matched_v2.oracle.transactions import WeightTransaction  # noqa: E402
from eval.matched_v2.oracle.transactions import iter_op_transactions  # noqa: E402


def _open_cosim(exe: Path, cwd: Path) -> subprocess.Popen[str]:
    return subprocess.Popen(
        [str(exe)],
        cwd=cwd,
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        bufsize=1,
    )


def _cmd(proc: subprocess.Popen[str], line: str) -> list[str]:
    assert proc.stdin and proc.stdout
    proc.stdin.write(line + "\n")
    proc.stdin.flush()
    return proc.stdout.readline().strip().split()


def _op_lanes_from_rsp(parts: list[str], p: int) -> list[int]:
    """Parse P uint32 lanes concatenated as 8-hex-digit chunks at index 6."""
    blob = parts[6]
    need = 8 * p
    if len(blob) < need:
        raise ValueError(f"rsp op blob too short: {len(blob)} need {need}")
    return [int(blob[8 * i : 8 * i + 8], 16) for i in range(p)]


def _expected_partial_ops(trits: list[int], act: int, p: int) -> list[int]:
    return [(int(trits[lane]) * int(act)) & 0xFFFFFFFF for lane in range(p)]


def run_scoreboard_suite(
    *,
    exe: Path,
    cell_cwd: Path,
    image: str,
    p: int,
    exhaustive: bool,
    max_txn: int | None = None,
) -> dict:
    ckpt = ROOT / "model" / "checkpoint"
    if not ckpt.is_dir():
        raise SystemExit("checkpoint missing")
    if image == "t16":
        pw = load_t16_b0_q(ckpt)
    elif image == "b2q":
        pw = load_b2_q(ckpt)
    else:
        pw = load_pr16_b1_q(ckpt)
    txs = list(iter_op_transactions(pw, p))
    if max_txn is not None:
        txs = txs[:max_txn]
    elif not exhaustive:
        txs = txs[:64] + txs[-4:] + [txs[len(txs) // 2]]

    proc = _open_cosim(exe, cell_cwd)
    sb = Scoreboard(p=p)
    sb.expect_stream(list(txs))
    _cmd(proc, "RESET")

    act_i = 0
    mac_mismatches = 0
    mid_stream_reset_events = 0
    for idx, tx in enumerate(txs):
        if exhaustive and idx > 0 and idx % 47 == 0:
            _cmd(proc, "RESET")
            sb.after_reset(response_seen=False)
            for _ in range(8):
                _cmd(proc, "TICK 1")
            sb.expect_stream(txs[idx:])
            mid_stream_reset_events += 1
        act = SIGNED_A8_PROBE[act_i % len(SIGNED_A8_PROBE)]
        act_i += 1
        sb.accept_request(tx, (act,))
        req_parts = _cmd(
            proc,
            f"REQ {tx.word_addr} {tx.tag} {act} {int(tx.first)} {int(tx.last)}",
        )
        if req_parts and req_parts[0] == "ERR":
            mac_mismatches += p
            sb.mismatches.append(
                Mismatch("protocol", "req_ready timeout after request", tx.tag)
            )
            continue
        parts = _cmd(proc, "POLL 48")
        if parts[0] != "RSP" or parts[1] != "1":
            raise RuntimeError(f"no rsp for tag {tx.tag}: {parts}")
        tag = int(parts[2])
        err = bool(int(parts[3]))
        fatal = bool(int(parts[4]))
        trit_word = int(parts[5], 16) & ((1 << (2 * p)) - 1)
        if err or fatal:
            mac_mismatches += p
        elif not err and not fatal:
            trits = trits_from_word(trit_word, p)
            got_ops = _op_lanes_from_rsp(parts, p)
            expect_ops = _expected_partial_ops(trits, act, p)
            for lane in range(p):
                if (got_ops[lane] & 0xFFFFFFFF) != expect_ops[lane]:
                    mac_mismatches += 1
        sb.observe_response(
            DutResponse(
                tag=tag,
                trit_word=trit_word,
                activation=(act,),
                error=err,
                fatal=fatal,
            )
        )
        if idx % 7 == 3:
            _cmd(proc, "TICK 0")
            _cmd(proc, "TICK 0")

    # Bubble: no requests while clock runs
    _cmd(proc, "TICK 1")
    _cmd(proc, "TICK 1")

    sb.drain_complete()
    _cmd(proc, "RESET")
    sb.after_reset(response_seen=False)
    proc.stdin.write("QUIT\n")
    proc.stdin.flush()
    proc.wait(timeout=60)
    ok = not sb.mismatches and mac_mismatches == 0
    return {
        "pass": ok,
        "pending": len(sb.pending),
        "mismatches": [{"kind": m.kind, "detail": m.detail} for m in sb.mismatches],
        "mac_mismatches": mac_mismatches,
        "mac_lanes_checked": p,
        "mid_stream_reset_events": mid_stream_reset_events,
    }


def _pollstall(proc: subprocess.Popen[str], hold: int, mx: int = 256) -> tuple[list[str], int]:
    assert proc.stdin and proc.stdout
    proc.stdin.write(f"POLLSTALL {mx} {hold}\n")
    proc.stdin.flush()
    line1 = proc.stdout.readline().strip().split()
    hold_ok = 1
    if len(line1) >= 2 and line1[0] == "RSP" and line1[1] == "1":
        line2 = proc.stdout.readline().strip().split()
        if line2 and line2[0] == "HOLD":
            hold_ok = int(line2[1])
    return line1, hold_ok


def _issue_req(
    proc: subprocess.Popen[str], tx, act: int
) -> None:
    _cmd(
        proc,
        f"REQ {tx.word_addr} {tx.tag} {act} {int(tx.first)} {int(tx.last)}",
    )


def _setreq(proc: subprocess.Popen[str], tx, act: int) -> None:
    _cmd(
        proc,
        f"SETREQ {tx.word_addr} {tx.tag} {act} {int(tx.first)} {int(tx.last)}",
    )


def _beat(proc: subprocess.Popen[str], rsp_ready: int) -> tuple[int, list[str] | None]:
    """One clock: observe accept/rsp before the edge; return (accepted, rsp_parts)."""
    assert proc.stdin and proc.stdout
    proc.stdin.write(f"BEAT {rsp_ready}\n")
    proc.stdin.flush()
    rsp_parts: list[str] | None = None
    line = proc.stdout.readline().strip().split()
    if line and line[0] == "RSP" and line[1] == "1":
        rsp_parts = line
        line = proc.stdout.readline().strip().split()
    if not line or line[0] != "BEAT":
        return 0, rsp_parts
    return int(line[1]), rsp_parts


def _observe_rsp_parts(sb: Scoreboard, parts: list[str], p: int, *, act: int | None = None) -> None:
    trit_word = int(parts[5], 16) & ((1 << (2 * p)) - 1)
    if act is not None:
        use_act = (act,)
    elif sb.expected_activation is not None:
        use_act = sb.expected_activation
    else:
        use_act = (SIGNED_A8_PROBE[0],)
    err = bool(int(parts[3]))
    fatal = bool(int(parts[4]))
    if not err and not fatal:
        trits = trits_from_word(trit_word, p)
        got_ops = _op_lanes_from_rsp(parts, p)
        expect_ops = _expected_partial_ops(trits, use_act[0], p)
        for lane in range(p):
            if (got_ops[lane] & 0xFFFFFFFF) != expect_ops[lane]:
                sb.mismatches.append(
                    Mismatch("mac", f"lane {lane} partial_op mismatch", int(parts[2]))
                )
    sb.observe_response(
        DutResponse(
            tag=int(parts[2]),
            trit_word=trit_word,
            activation=use_act,
            error=err,
            fatal=fatal,
        )
    )


def _pipeline_rsp_observe(
    sb: Scoreboard,
    parts: list[str],
    p: int,
    inflight: list[tuple[WeightTransaction, int]],
) -> None:
    """Scoreboard observe for pipelined accepts (L-184)."""
    if not inflight:
        sb.mismatches.append(
            Mismatch("ordering", "response without prior accept", int(parts[2]))
        )
        return
    tx, act = inflight.pop(0)
    sb.accept_request(tx, (act,))
    _observe_rsp_parts(sb, parts, p, act=act)


def run_stall_qualification(
    *,
    exe: Path,
    cell_cwd: Path,
    image: str,
    p: int,
    seed: int = 0xA11CE,
) -> dict:
    ckpt = ROOT / "model" / "checkpoint"
    if image == "t16":
        pw = load_t16_b0_q(ckpt)
    elif image == "b2q":
        pw = load_b2_q(ckpt)
    else:
        pw = load_pr16_b1_q(ckpt)
    txs = list(iter_op_transactions(pw, p))
    sample = txs[: min(256, len(txs))]
    if len(sample) < 32:
        sample = txs

    proc = _open_cosim(exe, cell_cwd)
    meta = json.loads((cell_cwd / "cell_meta.json").read_text())
    depth = int(meta["depth_words"])
    lat_parts = _cmd(proc, f"LAT {min(1, depth - 1)}")
    _cmd(proc, "RESET")
    pipe_depth = int(lat_parts[1]) if lat_parts[0] == "LAT" and lat_parts[1] != "-1" else 6

    violations: list[str] = []
    hold_failures = 0
    act_i = 0
    rng = random.Random(seed ^ (p << 4) ^ hash(image))
    # --- L-167 regression: back-to-back req_valid, rsp_ready=1 every beat, no per-rsp poll. ---
    burst_n = min(pipe_depth + 4, len(sample), 12)
    sb_burst = Scoreboard(p=p)
    _cmd(proc, "RESET")
    sb_burst.after_reset(response_seen=False)
    sb_burst.expect_stream(sample[:burst_n])
    _setreq(proc, sample[0], SIGNED_A8_PROBE[0])
    _cmd(proc, "REQVAL 1")
    guard = 0
    # L-184: pipelined DUT may accept multiple reqs before first rsp; queue then scoreboard.
    inflight_burst: list[tuple[WeightTransaction, int]] = []
    act_index = 0
    while act_index < burst_n and guard < burst_n * 20:
        guard += 1
        accepted, rsp_p = _beat(proc, 1)
        if rsp_p:
            _pipeline_rsp_observe(sb_burst, rsp_p, p, inflight_burst)
        if accepted and act_index < burst_n:
            tx = sample[act_index]
            act = SIGNED_A8_PROBE[act_index % len(SIGNED_A8_PROBE)]
            inflight_burst.append((tx, act))
            act_index += 1
            if act_index < burst_n:
                _setreq(
                    proc,
                    sample[act_index],
                    SIGNED_A8_PROBE[act_index % len(SIGNED_A8_PROBE)],
                )
    issued = act_index
    _cmd(proc, "REQVAL 0")
    guard = 0
    while (sb_burst.pending or inflight_burst) and guard < burst_n * 80:
        guard += 1
        _, rsp_p = _beat(proc, 1)
        if rsp_p:
            _pipeline_rsp_observe(sb_burst, rsp_p, p, inflight_burst)
    sb_burst.drain_complete()
    burst_mismatch_count = len(sb_burst.mismatches)

    # --- Output hold under stall (SNAP). ---
    for stage_wait in range(pipe_depth + 1):
        _cmd(proc, "RESET")
        _setreq(proc, sample[0], SIGNED_A8_PROBE[0])
        _cmd(proc, "REQVAL 1")
        for _ in range(stage_wait):
            _cmd(proc, "TICK 1")
        for _ in range(rng.randint(3, 12)):
            _cmd(proc, "TICK 0")
        snap_a = _cmd(proc, "SNAP")
        _cmd(proc, "TICK 0")
        snap_b = _cmd(proc, "SNAP")
        if len(snap_a) > 1 and int(snap_a[1]) == 1 and snap_a != snap_b:
            violations.append(f"output_moved_under_stall@stage{stage_wait}")
        _cmd(proc, "REQVAL 0")
        _cmd(proc, "RESET")

    # --- Full stream: req_valid held until accepted; randomized rsp_ready. ---
    sb = Scoreboard(p=p)
    _cmd(proc, "RESET")
    sb.after_reset(response_seen=False)
    sb.expect_stream(sample)
    next_i = 0
    req_on = False
    ii_ready_beats = 0
    ii_accepts = 0
    mid_stream_reset_events = 0
    inflight: list[tuple[WeightTransaction, int]] = []
    max_cycles = len(sample) * 40 + 500
    for cyc in range(max_cycles):
        # Exercise mid-stream reset/backpressure (was ~1/4096/cycle → often 0 resets on short streams).
        if cyc > 0 and cyc % 32 == 0 and rng.randint(0, 3) == 0:
            _cmd(proc, "REQVAL 0")
            req_on = False
            _cmd(proc, "RESET")
            peek = _cmd(proc, "PEEK")
            if len(peek) > 2 and int(peek[2]) != 0:
                violations.append("rsp_valid_after_reset")
            inflight.clear()
            if sb.expected_activation is not None or sb.mismatches:
                violations.append("scoreboard_dirty_at_reset")
            sb.after_reset(response_seen=False)
            sb.expect_stream(sample[next_i:])
            mid_stream_reset_events += 1
        if not req_on and next_i < len(sample):
            act = SIGNED_A8_PROBE[act_i % len(SIGNED_A8_PROBE)]
            _setreq(proc, sample[next_i], act)
            _cmd(proc, "REQVAL 1")
            req_on = True
        rr = 1 if rng.randint(0, 3) else 0
        if rr == 1 and req_on and next_i < len(sample):
            ii_ready_beats += 1
        accepted, rsp_p = _beat(proc, rr)
        if rsp_p:
            _pipeline_rsp_observe(sb, rsp_p, p, inflight)
            if rr == 1:
                ii_accepts += 1
        if accepted and req_on and next_i < len(sample):
            act = SIGNED_A8_PROBE[act_i % len(SIGNED_A8_PROBE)]
            act_i += 1
            inflight.append((sample[next_i], act))
            next_i += 1
            if next_i < len(sample):
                _setreq(proc, sample[next_i], SIGNED_A8_PROBE[act_i % len(SIGNED_A8_PROBE)])
            else:
                _cmd(proc, "REQVAL 0")
                req_on = False
        if next_i >= len(sample) and not sb.pending and not inflight:
            break
    else:
        violations.append("sim_cycle_limit")

    while sb.pending or inflight:
        _, rsp_p = _beat(proc, 1)
        if rsp_p:
            _pipeline_rsp_observe(sb, rsp_p, p, inflight)
        else:
            violations.append("drain_stuck")
            break

    parts, hold_ok = _pollstall(proc, rng.randint(4, 20))
    if hold_ok != 1:
        hold_failures += 1

    ii_ratio = ii_accepts / max(1, ii_ready_beats)
    if ii_ready_beats > pipe_depth + 8 and ii_ratio < 0.7:
        violations.append(f"ii1_low:{ii_ratio:.2f}")

    proc.stdin.write("QUIT\n")
    proc.stdin.flush()
    proc.wait(timeout=180)

    ok = (
        not violations
        and hold_failures == 0
        and burst_mismatch_count == 0
        and not sb.mismatches
        and sb_burst.drain_complete()
        and sb.drain_complete()
    )
    return {
        "ok": ok,
        "violations": violations,
        "hold_failures": hold_failures,
        "scoreboard_mismatches": [{"kind": m.kind, "detail": m.detail} for m in sb.mismatches],
        "pending": len(sb.pending),
        "directed_pipeline_depth": pipe_depth,
        "sample_txns": len(sample),
        "ii_accepts": ii_accepts,
        "ii_ready_beats": ii_ready_beats,
        "burst_mismatch_count": burst_mismatch_count,
        "mid_stream_reset_events": mid_stream_reset_events,
        "seed": seed,
    }


def measure_latencies(
    exe: Path, cell_cwd: Path, depth_words: int, *, addr_w: int | None = None
) -> dict[int, int]:
    proc = _open_cosim(exe, cell_cwd)
    meta = json.loads((cell_cwd / "cell_meta.json").read_text())
    aw = addr_w or int(meta.get("addr_w", (depth_words - 1).bit_length()))
    last = depth_words - 1
    words = {0, 1, last, depth_words // 2, min((1 << aw) - 1, last)}
    for bit in range(aw):
        w_on = 1 << bit
        if w_on < depth_words:
            words.add(w_on)
    words = {w for w in words if w < depth_words}
    lats: dict[int, int] = {}
    for w in sorted(words):
        parts = _cmd(proc, f"LAT {w}")
        if parts[0] == "LAT" and parts[1] != "-1":
            lats[w] = int(parts[1])
    proc.stdin.write("QUIT\n")
    proc.stdin.flush()
    proc.wait(timeout=15)
    return lats


def main() -> int:
    import argparse

    ap = argparse.ArgumentParser()
    ap.add_argument("--exe", type=Path, required=True)
    ap.add_argument("--cell-dir", type=Path, required=True)
    ap.add_argument("--image", choices=("t16", "pr16", "b2q"), required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--exhaustive", action="store_true")
    ap.add_argument("--latency-only", action="store_true")
    ap.add_argument("--stall-suite", action="store_true")
    args = ap.parse_args()
    meta = json.loads((args.cell_dir / "cell_meta.json").read_text())
    if args.latency_only:
        print(
            json.dumps(
                measure_latencies(
                    args.exe,
                    args.cell_dir,
                    int(meta["depth_words"]),
                    addr_w=int(meta.get("addr_w", 0)) or None,
                )
            )
        )
        return 0
    if args.stall_suite:
        rep = run_stall_qualification(
            exe=args.exe,
            cell_cwd=args.cell_dir,
            image=args.image,
            p=args.p,
        )
        print(json.dumps(rep, indent=2))
        return 0 if rep["ok"] else 1
    rep = run_scoreboard_suite(
        exe=args.exe,
        cell_cwd=args.cell_dir,
        image=args.image,
        p=args.p,
        exhaustive=args.exhaustive,
    )
    print(json.dumps(rep, indent=2))
    ok = not rep["mismatches"] and rep["pending"] == 0 and rep["mac_mismatches"] == 0
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())