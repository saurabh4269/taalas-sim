#!/usr/bin/env python3
"""Task A: simulate patched LUTRAM/BRAM implementation vs logical golden (simulated).

Netlist reconstruction applies independent B2Q coefficient FASM to the parent
nextpnr ``routed.json`` (fasm2bels not required). Verilator exercises the synth
``matched_weight_unit`` pipeline with storage loaded from patched post-route decode.
"""

from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.oracle.scoreboard import DutResponse, Scoreboard  # noqa: E402
from eval.matched_v2.oracle.transactions import iter_op_transactions  # noqa: E402
from eval.matched_v2.oracle.checkpoint import load_b2_q  # noqa: E402
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed  # noqa: E402
from fpga.matched_v2.reuse.patched_implementation_reconstruct import (  # noqa: E402
    ensure_parent_route,
    independent_b2q_patch,
    logical_oracle_words,
    parent_template_words,
)
from fpga.matched_v2.sim import oracle_cosim  # noqa: E402

COMMITTED = ROOT / "results" / "matched_v2" / "reuse" / "committed"
RUNS_SIM = ROOT / "runs" / "matched_v2_patched_impl_sim"


def _write_words_hex(path: Path, words: list[int], *, p: int) -> None:
    wword = 2 * p
    mask = (1 << wword) - 1 if wword < 128 else (1 << 128) - 1
    width = max(8, (wword + 3) // 4)
    path.write_text("\n".join(f"{w & mask:0{width}x}" for w in words) + "\n")


def _prepare_sim_dir(
    *,
    oracle_gen: Path,
    storage_words: list[int],
    sim_dir: Path,
    p: int,
) -> Path:
    sim_dir.mkdir(parents=True, exist_ok=True)
    for name in ("cell_meta.json", "weight_words.hex"):
        src = oracle_gen / name
        if src.is_file():
            shutil.copy2(src, sim_dir / name)
    _write_words_hex(sim_dir / "weight_words.hex", storage_words, p=p)
    wh = sim_dir / "word_hex.svh"
    wh.write_text(f'`define MATCHED_V2_WORD_HEX "{(sim_dir / "weight_words.hex").resolve()}"\n')
    return sim_dir


def _build_cosim_exe(*, sim_dir: Path, family: str, p: int) -> Path:
    from fpga.matched_v2.sim.cosim_build import build as build_cosim  # noqa: WPS433

    tag = f"P{p}_{family}"
    mdir = ROOT / "runs" / "matched_v2_cosim" / f"{tag}_patched_impl"
    if mdir.is_dir():
        shutil.rmtree(mdir)
    # cosim_build uses OBJ / tag; temporarily build then move if needed — call build directly.
    return build_cosim(cell_dir=sim_dir.resolve(), family=family, p=p)


def _scoreboard_only(
    *,
    p: int,
    words: list[int],
    n_txn: int | None,
    image: str = "b2q",
) -> dict[str, Any]:
    ckpt = ROOT / "model" / "checkpoint"
    pw = load_b2_q(ckpt)
    txs = list(iter_op_transactions(pw, p))
    if n_txn is not None:
        txs = txs[:n_txn]
    sb = Scoreboard(p=p)
    sb.expect_stream(txs)
    for tx in txs:
        act = 1 if (tx.word_addr % 7) else -1
        sb.accept_request(tx, (act,))
        sb.observe_response(
            DutResponse(
                tag=tx.tag,
                trit_word=words[tx.word_addr],
                activation=(act,),
            )
        )
    ok = sb.ok and sb.drain_complete()
    return {
        "label": "simulated",
        "method": "WP01 oracle scoreboard on supplied coefficient words (no DUT)",
        "ok": ok,
        "n_transactions": len(txs),
        "mismatch_count": len(sb.mismatches),
    }


def _run_dut_cosim(
    *,
    exe: Path,
    sim_dir: Path,
    family: str,
    p: int,
    exhaustive: bool,
    stall_suite: bool,
) -> dict[str, Any]:
    checks: dict[str, Any] = {}
    if exhaustive:
        t0 = time.perf_counter()
        rep = oracle_cosim.run_scoreboard_suite(
            exe=exe,
            cell_cwd=sim_dir,
            image="b2q",
            p=p,
            exhaustive=True,
        )
        checks["exhaustive_mac_scoreboard"] = {
            "label": "simulated",
            "wall_s": round(time.perf_counter() - t0, 3),
            "pass": not rep["mismatches"] and rep["pending"] == 0 and rep["mac_mismatches"] == 0,
            "n_vectors": "all legal op transactions",
            "mismatch_count": len(rep["mismatches"]),
            "mac_mismatches": rep["mac_mismatches"],
            "pending": rep["pending"],
        }
    else:
        t0 = time.perf_counter()
        proc = subprocess.run(
            [
                sys.executable,
                "-m",
                "fpga.matched_v2.sim.run_verilator",
                "--cell-dir",
                str(sim_dir),
                "--family",
                family,
                "--p",
                str(p),
                "--smoke",
            ],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
        )
        checks["smoke_32_vectors"] = {
            "label": "simulated",
            "wall_s": round(time.perf_counter() - t0, 3),
            "pass": proc.returncode == 0,
            "exit_code": proc.returncode,
            "note": "MATCHED_V2_UNIT_SMOKE fixed vectors",
        }

    if stall_suite:
        t0 = time.perf_counter()
        stall = oracle_cosim.run_stall_qualification(
            exe=exe,
            cell_cwd=sim_dir,
            image="b2q",
            p=p,
        )
        checks["stall_backpressure_reset"] = {
            "label": "simulated",
            "wall_s": round(time.perf_counter() - t0, 3),
            "pass": bool(stall.get("ok")),
            "violations": stall.get("violations"),
            "burst_mismatch_count": stall.get("burst_mismatch_count"),
            "sample_txns": stall.get("sample_txns"),
            "note": "back-to-back reqs, randomized rsp_ready, reset mid-stream, output hold under stall",
        }
    return checks


def run_width_case(
    *,
    family: str,
    p: int,
    seed: int,
    bootstrap: bool,
    work: Path,
    fast: bool,
) -> dict[str, Any]:
    case: dict[str, Any] = {"family": family, "p": p, "seed": seed, "target_image": "B2Q"}
    coverage = {
        "netlist_reconstruction": "parent nextpnr routed.json + independent prjxray FASM INIT patch",
        "interconnect_timing": "not simulated (synth matched_weight_unit RTL control path)",
        "storage_image": "patched post-route primitive decode loaded via word_hex",
        "golden_model": "B2Q logical checkpoint OP layout + Scoreboard MAC/trit contract",
    }
    case["coverage"] = coverage

    parent = ensure_parent_route(family, p=p, seed=seed, bootstrap=bootstrap, root=ROOT)
    target_words, oracle_gen = logical_oracle_words(family=family, p=p, work=work, root=ROOT)
    depth = len(target_words)

    patch = independent_b2q_patch(
        family=family,
        p=p,
        seed=seed,
        parent_run=parent,
        target_words=target_words,
        work=work,
    )
    case["reconstruction"] = patch

    sim_positive = work / "sim_positive"
    patched_words = read_op_words_from_patched_routed(
        Path(patch["patched_routed_json"]),
        family=family,
        p=p,
        depth_words=depth,
    )["words"] or []

    _prepare_sim_dir(
        oracle_gen=oracle_gen,
        storage_words=patched_words,
        sim_dir=sim_positive,
        p=p,
    )

    neg_rows: dict[str, Any] = {}
    # (1) flipped coefficient bit
    flip_words = list(patched_words)
    if flip_words:
        flip_words[0] ^= 1
    neg_flip_dir = work / "sim_neg_flip"
    _prepare_sim_dir(
        oracle_gen=oracle_gen, storage_words=flip_words, sim_dir=neg_flip_dir, p=p
    )
    neg_rows["neg_flip_coeff_bit"] = _scoreboard_only(p=p, words=flip_words, n_txn=512)

    # (2) swapped site assignments in patch map
    patch_swap = independent_b2q_patch(
        family=family,
        p=p,
        seed=seed,
        parent_run=parent,
        target_words=target_words,
        work=work / "swap_lhs_map",
        swap_apply_cell_targets_for_first_two_lhs=True,
    )
    swap_fail = not patch_swap["decode_ok"] or patch_swap["decode_trit_mismatch_16384"] > 0
    neg_rows["neg_swapped_patch_sites"] = {
        "label": "measured_eda",
        "decode_ok": patch_swap["decode_ok"],
        "decode_trit_mismatch_16384": patch_swap["decode_trit_mismatch_16384"],
        "pass": swap_fail,
        "note": "swap two coefficient template LHS bindings before encode; patched decode must diverge",
    }

    # (3) unpatched parent template weights
    t16_words = parent_template_words(family=family, p=p, parent_run=parent, depth_words=depth)
    neg_unpatched_dir = work / "sim_neg_unpatched"
    _prepare_sim_dir(
        oracle_gen=oracle_gen, storage_words=t16_words, sim_dir=neg_unpatched_dir, p=p
    )
    neg_rows["neg_unpatched_template"] = _scoreboard_only(p=p, words=t16_words, n_txn=512)

    for key, row in neg_rows.items():
        if key == "neg_swapped_patch_sites":
            row["negative_control_pass"] = row.get("pass") is True
        else:
            row["negative_control_pass"] = row.get("ok") is False
        row.setdefault("label", "simulated")

    case["negative_controls"] = neg_rows

    tag = f"patched_{family}_P{p}_s{seed}"
    exe = _build_cosim_exe(sim_dir=sim_positive, family=family, p=p)
    case["positive_simulation"] = _run_dut_cosim(
        exe=exe,
        sim_dir=sim_positive,
        family=family,
        p=p,
        exhaustive=not fast,
        stall_suite=True,
    )

    pos_ok = all(v.get("pass") for v in case["positive_simulation"].values())
    neg_ok = all(v.get("negative_control_pass") for v in neg_rows.values())
    decode_ok = patch.get("decode_ok")
    stall_ok = case["positive_simulation"].get("stall_backpressure_reset", {}).get(
        "pass", True
    )
    case["overall_pass"] = bool(pos_ok and neg_ok and decode_ok and stall_ok)
    case["labels_summary"] = {
        "reconstruction": "measured_eda",
        "positive_simulation": "simulated",
        "negative_controls_decode": "measured_eda",
        "negative_controls_scoreboard": "simulated",
    }
    return case


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--families", default="lutram")
    ap.add_argument("--ps", default="8,64")
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--bootstrap-parent", action="store_true")
    ap.add_argument("--fast", action="store_true", help="Smoke vectors only (skip exhaustive walk)")
    ap.add_argument("--parallel", type=int, default=2, help="Concurrent P widths")
    ap.add_argument(
        "--out",
        type=Path,
        default=COMMITTED / "patched_implementation_sim.json",
    )
    args = ap.parse_args()

    if shutil.which("verilator") is None:
        print("verilator not found", file=sys.stderr)
        return 77

    families = [x.strip() for x in args.families.split(",") if x.strip()]
    ps = [int(x) for x in args.ps.split(",") if x.strip()]
    work_root = RUNS_SIM
    work_root.mkdir(parents=True, exist_ok=True)

    tasks = [(fam, p) for p in ps for fam in families]
    rows: list[dict[str, Any]] = []

    def _one(item: tuple[str, int]) -> dict[str, Any]:
        fam, p = item
        wdir = work_root / f"P{p}_s{args.seed}" / fam
        wdir.mkdir(parents=True, exist_ok=True)
        return run_width_case(
            family=fam,
            p=p,
            seed=args.seed,
            bootstrap=args.bootstrap_parent,
            work=wdir,
            fast=args.fast,
        )

    if args.parallel > 1 and len(tasks) > 1:
        with ThreadPoolExecutor(max_workers=args.parallel) as pool:
            futs = {pool.submit(_one, t): t for t in tasks}
            for fut in as_completed(futs):
                rows.append(fut.result())
    else:
        for t in tasks:
            rows.append(_one(t))

    rows.sort(key=lambda r: (r["p"], r["family"]))
    doc = {
        "schema": "matched_v2_patched_implementation_sim_v1",
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "task": "A_patched_implementation_simulation",
        "rows": rows,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(args.out), "rows": len(rows)}, indent=2))
    return 0 if all(r["overall_pass"] for r in rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())