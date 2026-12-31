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
from eval.matched_v2.oracle.scoreboard import DutResponse, Scoreboard  # noqa: E402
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


def _rsp_valid(proc: subprocess.Popen[str]) -> bool:
    peek = _cmd(proc, "PEEK")
    return len(peek) > 2 and int(peek[2]) != 0


def _req_ready(proc: subprocess.Popen[str]) -> bool:
    peek = _cmd(proc, "PEEK")
    return len(peek) > 1 and int(peek[1]) != 0


def _accept_and_issue(
    proc: subprocess.Popen[str], sb: Scoreboard, tx, act: int
) -> None:
    if _rsp_valid(proc):
        raise RuntimeError("issue while rsp_valid would drop a response")
    sb.accept_request(tx, (act,))
    _issue_req(proc, tx, act)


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
    act_i = 0
    rng = random.Random(seed ^ (p << 4) ^ hash(image))

    def drain_one(*, hold: int) -> bool:
        nonlocal hold_failures
        parts, hold_ok = _pollstall(proc, hold)
        if hold_ok != 1:
            hold_failures += 1
        if len(parts) < 7 or parts[0] != "RSP" or parts[1] != "1":
            violations.append(f"no_rsp:{parts}")
            return False
        trit_word = int(parts[5], 16) & ((1 << (2 * p)) - 1)
        act = sb.expected_activation or (SIGNED_A8_PROBE[0],)
        sb.observe_response(
            DutResponse(
                tag=int(parts[2]),
                trit_word=trit_word,
                activation=act,
                error=bool(int(parts[3])),
                fatal=bool(int(parts[4])),
                stalled_hold_violation=hold_ok != 1,
            )
        )
        return True

    # --- Directed: in-flight at each stage depth; output hold; async reset. ---
    for stage_wait in range(pipe_depth + 1):
        _cmd(proc, "RESET")
        burst_n = min(pipe_depth + 2, len(sample))
        for k in range(burst_n):
            tx = sample[k]
            act = SIGNED_A8_PROBE[k % len(SIGNED_A8_PROBE)]
            _issue_req(proc, tx, act)
        for _ in range(stage_wait):
            _cmd(proc, "TICK 1")
        for _ in range(rng.randint(3, 12)):
            _cmd(proc, "TICK 0")
        snap_a = _cmd(proc, "SNAP")
        _cmd(proc, "TICK 0")
        snap_b = _cmd(proc, "SNAP")
        if len(snap_a) > 1 and int(snap_a[1]) == 1 and snap_a != snap_b:
            violations.append(f"output_moved_under_stall@stage{stage_wait}")
        _cmd(proc, "RESET")
        peek = _cmd(proc, "PEEK")
        if len(peek) > 2 and int(peek[2]) != 0:
            violations.append("rsp_valid_after_reset_in_flight")

    # --- Scoreboard-driven stall + burst qualification. ---
    sb = Scoreboard(p=p)
    _cmd(proc, "RESET")
    sb.after_reset(response_seen=False)
    sb.expect_stream(sample)

    for tx in sample:
        act = SIGNED_A8_PROBE[act_i % len(SIGNED_A8_PROBE)]
        act_i += 1
        if _rsp_valid(proc):
            violations.append("rsp_valid_before_issue")
            if not drain_one(hold=rng.randint(2, 16)):
                break
        tries = 0
        while not _req_ready(proc) and tries < pipe_depth * 4:
            _cmd(proc, "TICK 0" if rng.randint(0, 1) else "TICK 1")
            tries += 1
        _accept_and_issue(proc, sb, tx, act)
        for _ in range(rng.randint(0, min(3, pipe_depth))):
            if _rsp_valid(proc):
                _cmd(proc, "TICK 0")
        if not drain_one(hold=rng.randint(2, 24)):
            violations.append("drain_stuck")
            break

    # In-flight reset (no scoreboard — responses before reset are discarded).
    inflight = min(pipe_depth, len(sample))
    for k in range(inflight):
        tx = sample[k]
        act = SIGNED_A8_PROBE[k % len(SIGNED_A8_PROBE)]
        if _rsp_valid(proc) or not _req_ready(proc):
            break
        _issue_req(proc, tx, act)
    for _ in range(rng.randint(1, pipe_depth + 2)):
        _cmd(proc, "TICK 0")
    _cmd(proc, "RESET")
    peek = _cmd(proc, "PEEK")
    if len(peek) > 2 and int(peek[2]) != 0:
        violations.append("rsp_valid_after_reset_tracked")

    proc.stdin.write("QUIT\n")
    proc.stdin.flush()
    proc.wait(timeout=120)

    ok = not violations and hold_failures == 0 and not sb.mismatches and sb.drain_complete()
    return {
        "ok": ok,
        "violations": violations,
        "hold_failures": hold_failures,
        "scoreboard_mismatches": [{"kind": m.kind, "detail": m.detail} for m in sb.mismatches],
        "pending": len(sb.pending),
        "directed_pipeline_depth": pipe_depth,
        "sample_txns": len(sample),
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