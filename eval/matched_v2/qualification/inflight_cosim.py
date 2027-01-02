"""In-flight stalls, reset-with-pipeline, and backpressure stability (simulated, WP02 cosim)."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
from eval.matched_v2.qualification.wp02_worktree import ensure_wp02_worktree, wp02_env  # noqa: E402
from eval.matched_v2.oracle.checkpoint import load_wp01_projection  # noqa: E402
from eval.matched_v2.oracle.codec import trits_from_word  # noqa: E402
from eval.matched_v2.oracle.transactions import iter_op_transactions  # noqa: E402

FAMILY_IX = {"lutram": 0, "bram": 1, "init_p": 2, "init_s": 3, "logic": 4}


@dataclass
class CosimResult:
    name: str
    passed: bool
    label: str
    detail: str
    counterexample: dict | None = None


def _build_cosim(*, cell_dir: Path, family: str, p: int, wp02_sha: str) -> Path:
    wt = ensure_wp02_worktree(wp02_sha)
    sim = wt / "fpga/matched_v2/sim"
    rtl = wt / "fpga/matched_v2/rtl"
    shared = wt / "fpga/rtl"
    meta = json.loads((cell_dir / "cell_meta.json").read_text())
    image = str(meta.get("image", "t16")).lower()
    digest8 = str(meta.get("word_digest", ""))[:8] or "na"
    mdir = ROOT / "runs/matched_v2/qualification_cosim" / f"{image}_P{p}_{family}_{digest8}"
    exe = mdir / "Vmatched_cosim_top"
    if exe.is_file():
        return exe
    mdir.parent.mkdir(parents=True, exist_ok=True)
    if mdir.is_dir():
        shutil.rmtree(mdir)
    defs = ["-DMATCHED_V2_SIM", "-DMATCHED_V2_USE_LOGIC_ROM"]
    if family in ("bram", "lutram"):
        defs.append("-DMATCHED_V2_USE_WORD_HEX")
    sv = [
        sim / "matched_cosim_top.sv",
        rtl / "matched_weight_unit.sv",
        rtl / "matched_weight_storage.sv",
        shared / "ternary_mac_p.sv",
    ]
    if family in ("init_p", "init_s"):
        sv.append(shared / "lut6_trit_cell.sv")
    if family == "init_p":
        sv.append(cell_dir / f"weight_init_p_P{p}.sv")
    elif family == "init_s":
        sv.append(cell_dir / f"weight_init_s_P{p}.sv")
    elif family == "logic":
        sv.append(cell_dir / f"weight_logic_inferred_P{p}.sv")
    cmd = [
        "verilator",
        "--cc",
        "--exe",
        "--build",
        "--timing",
        "-Wno-fatal",
        *defs,
        f"-GP={p}",
        f"-GFAMILY={FAMILY_IX[family]}",
        f"-GDEPTH_WORDS={meta['depth_words']}",
        f"-GADDR_W={meta['addr_w']}",
        f"-GN_TRITS={meta['n_trits']}",
        "-CFLAGS",
        f"-std=c++17 -DMATCHED_COSIM_P={p}",
        "-Mdir",
        str(mdir),
        "--top-module",
        "matched_cosim_top",
        *[str(x.resolve()) for x in sv],
        str((sim / "cosim_cli.cpp").resolve()),
    ]
    env = wp02_env(wt)
    env["PYTHONPATH"] = str(ROOT) + os.pathsep + env.get("PYTHONPATH", "")
    proc = subprocess.run(cmd, cwd=ROOT, env=env, capture_output=True, text=True)
    if proc.returncode != 0:
        raise RuntimeError((proc.stderr or proc.stdout)[-1500:])
    if not exe.is_file():
        raise RuntimeError(f"missing {exe}")
    return exe


def _io(exe: Path, cwd: Path):
    p = subprocess.Popen(
        [str(exe)],
        cwd=cwd,
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        bufsize=1,
    )

    def send(line: str) -> list[str]:
        assert p.stdin and p.stdout
        p.stdin.write(line + "\n")
        p.stdin.flush()
        return p.stdout.readline().strip().split()

    return p, send


def run_inflight_suite(
    *,
    cell_dir: Path,
    family: str,
    p: int,
    wp02_sha: str,
    image: str = "t16",
) -> list[CosimResult]:
    label = "simulated"
    if shutil.which("verilator") is None:
        return [
            CosimResult("inflight_cosim", False, label, "verilator missing"),
        ]
    ckpt = ROOT / "model/checkpoint"
    pw = load_wp01_projection(image, ckpt)
    txs = list(iter_op_transactions(pw, p))[:48]
    try:
        exe = _build_cosim(cell_dir=cell_dir, family=family, p=p, wp02_sha=wp02_sha)
    except RuntimeError as exc:
        return [
            CosimResult("inflight_cosim_build", False, label, str(exc)),
        ]
    results: list[CosimResult] = []

    # (a) In-flight output stall: accept request, hold rsp_ready=0, verify stable PEEK, then drain
    proc, send = _io(exe, cell_dir)
    send("RESET")
    stable_ok = True
    for tx in txs[:12]:
        act = -7
        send(f"REQ {tx.word_addr} {tx.tag} {act} {int(tx.first)} {int(tx.last)}")
        # Hold response path low while response may be in flight
        for _ in range(8):
            send("TICK 0")
        parts = send("PEEK")
        if parts[0] == "STATE" and int(parts[2]) == 1:
            snap = (parts[3], parts[4])
            send("TICK 0")
            send("TICK 0")
            parts2 = send("PEEK")
            if parts2[0] == "STATE" and int(parts2[2]) == 1:
                if (parts2[3], parts2[4]) != snap:
                    stable_ok = False
        pol = send("POLL 48")
        if pol[0] == "RSP" and pol[1] == "1":
            mask = (1 << (2 * p)) - 1
            trw = int(pol[5], 16) & mask
            if (tx.trit_word & mask) != trw:
                stable_ok = False
    send("QUIT")
    proc.wait(timeout=30)
    results.append(
        CosimResult(
            "inflight_output_stall_stable",
            stable_ok,
            label,
            "rsp_valid held with TICK 0; PEEK state stable; drained with POLL",
        )
    )

    # Reset with requests in flight (burst REQ without drain, then RESET)
    proc, send = _io(exe, cell_dir)
    send("RESET")
    for tx in txs[12:28]:
        send(f"REQ {tx.word_addr} {tx.tag} 3 {0} {0}")
    send("RESET")
    parts = send("PEEK")
    reset_ok = parts[0] == "STATE" and int(parts[2]) == 0
    send("QUIT")
    proc.wait(timeout=30)
    results.append(
        CosimResult(
            "reset_clears_inflight_rsp",
            reset_ok,
            label,
            "no rsp_valid immediately after reset following burst REQ",
        )
    )

    # Backpressure sustained: random TICK rsp_ready while streaming accepts
    proc, send = _io(exe, cell_dir)
    send("RESET")
    import random

    rng = random.Random(107)
    drained = 0
    for tx in txs[28:44]:
        send(f"REQ {tx.word_addr} {tx.tag} {rng.randint(-127, 127)} {0} {0}")
        for _ in range(rng.randint(0, 4)):
            send(f"TICK {rng.randint(0, 1)}")
        pol = send("POLL 64")
        if pol[0] == "RSP" and pol[1] == "1":
            drained += 1
            mask = (1 << (2 * p)) - 1
            trw = int(pol[5], 16) & mask
            if (tx.trit_word & mask) != trw:
                drained = -1
                break
    send("QUIT")
    proc.wait(timeout=60)
    results.append(
        CosimResult(
            "inflight_random_backpressure_stream",
            drained == len(txs[28:44]),
            label,
            f"drained {drained}/{len(txs[28:44])} under random rsp_ready",
        )
    )
    return results