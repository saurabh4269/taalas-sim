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
from eval.matched_v2.oracle.checkpoint import load_pr16_b1_q, load_t16_b0_q  # noqa: E402
from eval.matched_v2.oracle.codec import trits_from_word  # noqa: E402
from eval.matched_v2.oracle.scoreboard import DutResponse, Mismatch, Scoreboard  # noqa: E402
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


def run_scoreboard_suite(
    *,
    exe: Path,
    cell_cwd: Path,
    image: str,
    p: int,
    exhaustive: bool,
) -> dict:
    ckpt = ROOT / "model" / "checkpoint"
    if not ckpt.is_dir():
        raise SystemExit("checkpoint missing")
    pw = load_t16_b0_q(ckpt) if image == "t16" else load_pr16_b1_q(ckpt)
    txs = list(iter_op_transactions(pw, p))
    if not exhaustive:
        txs = txs[:64] + txs[-4:] + [txs[len(txs) // 2]]

    proc = _open_cosim(exe, cell_cwd)
    sb = Scoreboard(p=p)
    sb.expect_stream(list(txs))
    _cmd(proc, "RESET")

    act_i = 0
    mac_mismatches = 0
    for idx, tx in enumerate(txs):
        act = SIGNED_A8_PROBE[act_i % len(SIGNED_A8_PROBE)]
        act_i += 1
        sb.accept_request(tx, (act,))
        _cmd(
            proc,
            f"REQ {tx.word_addr} {tx.tag} {act} {int(tx.first)} {int(tx.last)}",
        )
        parts = _cmd(proc, "POLL 48")
        if parts[0] != "RSP" or parts[1] != "1":
            raise RuntimeError(f"no rsp for tag {tx.tag}: {parts}")
        tag = int(parts[2])
        err = bool(int(parts[3]))
        fatal = bool(int(parts[4]))
        trit_word = int(parts[5], 16) & ((1 << (2 * p)) - 1)
        op_lane0 = int(parts[6])
        if not err and not fatal:
            trits = trits_from_word(trit_word, p)
            expect0 = contribution_op([trits[0]], act) & 0xFFFFFFFF
            if (op_lane0 & 0xFFFFFFFF) != (expect0 & 0xFFFFFFFF):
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

    _cmd(proc, "RESET")
    sb.drain_complete()
    sb.after_reset(response_seen=False)
    proc.stdin.write("QUIT\n")
    proc.stdin.flush()
    proc.wait(timeout=60)
    return {
        "pending": len(sb.pending),
        "mismatches": [{"kind": m.kind, "detail": m.detail} for m in sb.mismatches],
        "mac_mismatches": mac_mismatches,
    }


def _pollstall(proc: subprocess.Popen[str], hold: int, mx: int = 256) -> tuple[list[str], int]:
    assert proc.stdin and proc.stdout
    proc.stdin.write(f"POLLSTALL {mx} {hold}\n")
    proc.stdin.flush()
    line1 = proc.stdout.readline().strip().split()
    hold_ok = 0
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
        raise RuntimeError(f"missing BEAT result: {line}")
    return int(line[1]), rsp_parts


def _observe_rsp_parts(sb: Scoreboard, parts: list[str], p: int) -> None:
    trit_word = int(parts[5], 16) & ((1 << (2 * p)) - 1)
    act = sb.expected_activation
    if act is not None:
        tx = sb.pending[0]
        if (int(parts[7]), int(parts[8])) != (tx.first, tx.last):
            sb.mismatches.append(Mismatch("metadata", "first/last mismatch", tx.tag))
        expected_op = trits_from_word(tx.trit_word, p)[0] * act[0]
        if int(parts[6]) != (expected_op & 0xFFFFFFFF):
            sb.mismatches.append(Mismatch("mac", "lane 0 mismatch", tx.tag))
    sb.observe_response(
        DutResponse(
            tag=int(parts[2]),
            trit_word=trit_word,
            activation=act or (),
            error=bool(int(parts[3])),
            fatal=bool(int(parts[4])),
        )
    )


def run_stall_qualification(
    *,
    exe: Path,
    cell_cwd: Path,
    image: str,
    p: int,
    seed: int = 0xA11CE,
) -> dict:
    ckpt = ROOT / "model" / "checkpoint"
    pw = load_t16_b0_q(ckpt) if image == "t16" else load_pr16_b1_q(ckpt)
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
    rng = random.Random(seed ^ (p << 4) ^ int.from_bytes(image.encode(), "big"))
    # --- L-167 regression: back-to-back req_valid, rsp_ready=1 every beat, no per-rsp poll. ---
    burst_n = min(pipe_depth + 4, len(sample), 12)
    sb_burst = Scoreboard(p=p)
    _cmd(proc, "RESET")
    sb_burst.after_reset(response_seen=False)
    sb_burst.expect_stream(sample[:burst_n])
    _setreq(proc, sample[0], SIGNED_A8_PROBE[0])
    _cmd(proc, "REQVAL 1")
    issued = 0
    guard = 0
    while issued < burst_n and guard < burst_n * 20:
        guard += 1
        accepted, rsp_p = _beat(proc, 1)
        if rsp_p:
            _observe_rsp_parts(sb_burst, rsp_p, p)
        if accepted:
            act = SIGNED_A8_PROBE[issued % len(SIGNED_A8_PROBE)]
            sb_burst.accept_request(sample[issued], (act,))
            issued += 1
            if issued < burst_n:
                _setreq(proc, sample[issued], SIGNED_A8_PROBE[issued % len(SIGNED_A8_PROBE)])
    _cmd(proc, "REQVAL 0")
    guard = 0
    while sb_burst.pending and guard < burst_n * 80:
        guard += 1
        _, rsp_p = _beat(proc, 1)
        if rsp_p:
            _observe_rsp_parts(sb_burst, rsp_p, p)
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
    ii_responses = 0
    max_cycles = len(sample) * 40 + 500
    for _ in range(max_cycles):
        if rng.randint(0, 4095) == 0:
            _cmd(proc, "REQVAL 0")
            req_on = False
            _cmd(proc, "RESET")
            peek = _cmd(proc, "PEEK")
            if int(peek[2]) != 0:
                violations.append("rsp_valid_after_reset")
            # Replay canceled work. Earlier failures must survive reset.
            next_i -= len(sb.accepted)
            sb.after_reset(response_seen=False)
            sb.expect_stream(sample[next_i:])
        if not req_on and next_i < len(sample):
            act = SIGNED_A8_PROBE[next_i % len(SIGNED_A8_PROBE)]
            _setreq(proc, sample[next_i], act)
            _cmd(proc, "REQVAL 1")
            req_on = True
        rr = 1 if rng.randint(0, 3) else 0
        if rr and req_on:
            ii_ready_beats += 1
        accepted, rsp_p = _beat(proc, rr)
        if rsp_p:
            _observe_rsp_parts(sb, rsp_p, p)
            ii_responses += 1
        if accepted:
            sb.accept_request(sample[next_i], (act,))
            ii_accepts += rr
            next_i += 1
            # No edge between here and SETREQ on the next iteration.
            req_on = False
            if next_i == len(sample):
                _cmd(proc, "REQVAL 0")
        if next_i == len(sample) and not sb.pending:
            break
    else:
        violations.append("sim_cycle_limit")

    _cmd(proc, "REQVAL 0")
    for _ in range(pipe_depth + 2):
        _, rsp_p = _beat(proc, 1)
        if rsp_p:
            _observe_rsp_parts(sb, rsp_p, p)
    sb.drain_complete()

    # POLLSTALL needs a live response. Require both a matching beat and HOLD 1.
    probe = sample[0]
    _cmd(proc, "RESET")
    _issue_req(proc, probe, SIGNED_A8_PROBE[0])
    parts, hold_ok = _pollstall(proc, rng.randint(4, 20))
    if hold_ok != 1:
        hold_failures += 1
    elif not sb.pending:
        sb.expect_stream([probe])
        sb.accept_request(probe, (SIGNED_A8_PROBE[0],))
        # POLLSTALL inserts the cycle count before first/last.
        _observe_rsp_parts(sb, parts[:7] + parts[8:], p)

    # Preserve the response throughput gate and check request II as well.
    ii_ratio = min(ii_accepts, ii_responses) / max(1, ii_ready_beats)
    if ii_ready_beats > pipe_depth + 8 and ii_ratio < 0.7:
        violations.append(f"ii1_low:{ii_ratio:.2f}")

    proc.stdin.write("QUIT\n")
    proc.stdin.flush()
    proc.wait(timeout=180)

    ok = not violations and hold_failures == 0 and sb.ok and sb_burst.ok
    return {
        "ok": ok,
        "violations": violations,
        "hold_failures": hold_failures,
        "scoreboard_mismatches": [{"kind": m.kind, "detail": m.detail} for m in sb.mismatches],
        "pending": len(sb.pending),
        "directed_pipeline_depth": pipe_depth,
        "sample_txns": len(sample),
        "ii_accepts": ii_accepts,
        "ii_responses": ii_responses,
        "ii_ready_beats": ii_ready_beats,
        "burst_mismatch_count": burst_mismatch_count,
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
        if parts[0] != "LAT" or int(parts[1]) < 1:
            raise RuntimeError(f"latency probe failed for {w}: {parts}")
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
    ap.add_argument("--image", choices=("t16", "pr16"), required=True)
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
