#!/usr/bin/env python3
"""Drive matched RTL cosim with WP01 oracle scoreboard (simulated)."""

from __future__ import annotations

import json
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