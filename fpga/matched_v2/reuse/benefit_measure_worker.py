#!/usr/bin/env python3
"""Fresh-process workers for fair incremental-benefit timing (stdout: one JSON line)."""

from __future__ import annotations

import argparse
import json
import os
import pickle
import resource
import shutil
import subprocess
import sys
import time
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.bound_wp02_routes import bound_t16_attempt_dir  # noqa: E402
from fpga.matched_v2.reuse.incremental_update_core import run_incremental_core  # noqa: E402
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed  # noqa: E402
from fpga.matched_v2.reuse.decode_words import trit_mismatch_words  # noqa: E402
from fpga.matched_v2.reuse.run_verified_independent_update import (  # noqa: E402
    TARGET_IMAGE,
    _independent_target_oracle,
)
from fpga.matched_v2.reuse.template_for_benefit import (  # noqa: E402
    extract_and_save_template,
)
from fpga.matched_v2.reuse.time_parse import parse_time_verbose  # noqa: E402
from fpga.matched_v2.reuse.wp03_runner import (  # noqa: E402
    WP02_ACCEPTANCE_SHA,
    attempt_dir_for,
    ensure_runner_worktree,
    run_wp03_single,
    sync_matched_v2_generator_closure,
    toolchain_env,
)


def _emit(doc: dict[str, Any]) -> None:
    print(json.dumps(doc, sort_keys=True), flush=True)


def _peak_rss_kib() -> int:
    return int(resource.getrusage(resource.RUSAGE_SELF).ru_maxrss)


def cmd_prepare_inputs(args: argparse.Namespace) -> int:
    work = Path(args.work)
    work.mkdir(parents=True, exist_ok=True)
    words, gen_dir = _independent_target_oracle(family=args.family, p=args.p, work=work)
    out = work / "shared_inputs.json"
    doc = {
        "family": args.family,
        "p": args.p,
        "target_image": TARGET_IMAGE,
        "words": words,
        "n_words": len(words),
        "oracle_gen_dir": str(gen_dir),
        "source_sha": WP02_ACCEPTANCE_SHA,
        "label": "derived",
        "note": "logical B2Q oracle; identical inputs for both arms",
    }
    out.write_text(json.dumps(doc, indent=2) + "\n")
    _emit({"ok": True, "path": str(out), "n_words": len(words)})
    return 0


def cmd_cold_template(args: argparse.Namespace) -> int:
    """Full T16 parent route + template map in this process (outer wall covers all)."""
    work = Path(args.work)
    work.mkdir(parents=True, exist_ok=True)
    out_root = ROOT / "results/matched_v2/reuse/benefit_cold_template" / args.family
    attempt_id = f"benefit_cold_t16_{args.family}_P{args.p}_s{args.seed}"
    t_outer0 = time.perf_counter()
    t_route0 = time.perf_counter()
    summary = run_wp03_single(
        image_id="T16",
        family=args.family,
        out_root=out_root,
        attempt_id=attempt_id,
        candidate_label=f"benefit cold template T16 {args.family} P{args.p}",
        p=args.p,
        seed=args.seed,
        source_sha=WP02_ACCEPTANCE_SHA,
    )
    route_s = time.perf_counter() - t_route0
    parent_run = Path(summary["attempt_dir"])
    t_map0 = time.perf_counter()
    tpl_path = work / f"template_cold_{args.family}_P{args.p}.json"
    tpl, meta = extract_and_save_template(parent_run, family=args.family, out_path=tpl_path)
    map_s = time.perf_counter() - t_map0
    outer_s = time.perf_counter() - t_outer0
    qualified = summary.get("terminal_status") == "qualified" and meta.get("n_coeff_sites", 0) > 0
    _emit(
        {
            "ok": qualified,
            "label": "measured_wall-clock",
            "parent_run": str(parent_run),
            "template_path": str(tpl_path),
            "template_route_wall_s": round(route_s, 3),
            "template_mapping_wall_s": round(map_s, 3),
            "template_total_wall_s": round(outer_s, 3),
            "outer_wall_s": round(outer_s, 3),
            "bootstrap_parent": True,
            "n_coeff_sites": tpl.get("n_coeff_sites"),
            "wp03": summary,
            "peak_rss_kib": _peak_rss_kib(),
            "peak_rss_label": "measured_eda",
            "template_meta": meta,
        }
    )
    return 0 if qualified else 1


def cmd_incremental_rep(args: argparse.Namespace) -> int:
    work = Path(args.work)
    work.mkdir(parents=True, exist_ok=True)
    inputs = json.loads(Path(args.inputs).read_text())
    words = inputs["words"]
    tpl = json.loads(Path(args.template).read_text())
    parent_run = Path(args.parent_run)
    use_routed_json_decode = args.use_routed_json_decode == "1"
    init_p_cal6 = init_p_cal5 = None
    bram_calibration = None
    if args.bram_calib:
        with Path(args.bram_calib).open("rb") as fh:
            bram_calibration = pickle.load(fh)
    if args.init_p_calib:
        with Path(args.init_p_calib).open("rb") as fh:
            init_p_cal6, init_p_cal5 = pickle.load(fh)
    patched = work / f"patched_r{args.rep}.fasm"
    t_outer0 = time.perf_counter()
    row = run_incremental_core(
        family=args.family,
        p=args.p,
        parent_run=parent_run,
        tpl=tpl,
        target_words=words,
        patched_fasm=patched,
        use_routed_json_decode=use_routed_json_decode,
        init_p_cal6=init_p_cal6,
        init_p_cal5=init_p_cal5,
        bram_calibration=bram_calibration,
    )
    outer_s = time.perf_counter() - t_outer0
    _emit(
        {
            "ok": row.get("decode_pass"),
            "rep": args.rep,
            "label": "measured_wall-clock",
            "outer_wall_s": round(outer_s, 3),
            "encode_s": row["encode_s"],
            "patch_s": row["patch_s"],
            "decode_s": row["decode_s"],
            "verify_s": row["verify_s"],
            "phase_sum_s": row["wall_s"],
            "trit_mismatch_16384": row["trit_mismatch_16384"],
            "decode_pass": row["decode_pass"],
            "peak_rss_kib": _peak_rss_kib(),
            "peak_rss_label": "measured_eda",
        }
    )
    return 0 if row.get("decode_pass") else 1


def _verify_routed_trits(
    *,
    attempt_dir: Path,
    family: str,
    p: int,
    target_words: list[int],
    gen_dir: Path | None = None,
) -> dict[str, Any]:
    t0 = time.perf_counter()
    routed = attempt_dir / "routed.json"
    decoded = read_op_words_from_patched_routed(
        routed,
        family=family,
        p=p,
        depth_words=len(target_words),
        gen_dir=gen_dir,
    )
    decode_s = time.perf_counter() - t0
    words = (decoded.get("words") or [])[: len(target_words)]
    t1 = time.perf_counter()
    trit_mm = trit_mismatch_words(words, target_words, p=p, depth=len(target_words))
    verify_s = time.perf_counter() - t1
    return {
        "decode_s": round(decode_s, 3),
        "verify_s": round(verify_s, 3),
        "trit_mismatch_16384": trit_mm,
        "decode_pass": trit_mm == 0 and bool(words),
        "decoder": decoded.get("method"),
    }


def cmd_full_rebuild_rep(args: argparse.Namespace) -> int:
    pin = WP02_ACCEPTANCE_SHA
    wt = ensure_runner_worktree()
    sync_matched_v2_generator_closure(ROOT, wt)
    out_root = Path(args.out_root).resolve()
    out_root.mkdir(parents=True, exist_ok=True)
    env = toolchain_env(pin)
    env["COORDINATOR_ROOT"] = str(ROOT.resolve())
    attempt_id = f"benefit_full_b2q_r{args.rep}"
    tlog = out_root / args.family / f"P{args.p}_s{args.seed}" / f"{attempt_id}.time"
    tlog.parent.mkdir(parents=True, exist_ok=True)
    cmd = [
        sys.executable,
        "-m",
        "fpga.matched_v2.runner.cli",
        "run-single",
        "--source-sha",
        pin,
        "--image",
        TARGET_IMAGE,
        "--family",
        args.family,
        "--p",
        str(args.p),
        "--seed",
        str(args.seed),
        "--attempt-id",
        attempt_id,
        "--candidate-label",
        "incremental-benefit full B2Q rebuild",
        "--out-root",
        str(out_root),
    ]
    time_bin = shutil.which("/usr/bin/time") or shutil.which("time")
    outer_cmd = [time_bin, "-v", "-o", str(tlog), *cmd] if time_bin else cmd
    t_outer0 = time.perf_counter()
    proc = subprocess.run(outer_cmd, cwd=str(ROOT.resolve()), env=env, capture_output=True, text=True)
    rebuild_wall = time.perf_counter() - t_outer0
    timing = parse_time_verbose(tlog) if time_bin and tlog.is_file() else {"label": "unverified"}
    adir = attempt_dir_for(out_root, TARGET_IMAGE, args.family, attempt_id, p=args.p, seed=args.seed)
    inputs = json.loads(Path(args.inputs).read_text())
    words = inputs["words"]
    gen_dir = Path(inputs["oracle_gen_dir"]) if inputs.get("oracle_gen_dir") else None
    t_ver0 = time.perf_counter()
    verify = _verify_routed_trits(
        attempt_dir=adir,
        family=args.family,
        p=args.p,
        target_words=words,
        gen_dir=gen_dir,
    )
    verify_block_s = time.perf_counter() - t_ver0
    outer_with_verify = rebuild_wall + verify_block_s
    summary: dict[str, Any] = {}
    sp = adir / "status_summary.json"
    if sp.is_file():
        summary = json.loads(sp.read_text())
    stages = {s["name"]: s for s in summary.get("stages", [])}
    peak = timing.get("peak_rss_kib") or _peak_rss_kib()
    _emit(
        {
            "ok": proc.returncode == 0
            and summary.get("terminal_status") == "qualified"
            and verify["decode_pass"],
            "rep": args.rep,
            "label": "measured_eda",
            "outer_wall_s": round(outer_with_verify, 3),
            "rebuild_wall_s": round(rebuild_wall, 3),
            "verified_endpoint_s": round(verify_block_s, 3),
            "time_v_wall_s": timing.get("wall_s"),
            "peak_rss_kib": peak,
            "peak_rss_label": "measured_eda",
            "terminal_status": summary.get("terminal_status"),
            "attempt_dir": str(adir),
            "verified_fasm_endpoint": {**verify, "label": "measured_wall-clock"},
            "yosys_wall_s": stages.get("yosys", {}).get("wall_s"),
            "nextpnr_wall_s": stages.get("nextpnr", {}).get("wall_s"),
        }
    )
    return 0 if verify["decode_pass"] and summary.get("terminal_status") == "qualified" else 1


def main() -> int:
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)

    p_prep = sub.add_parser("prepare-inputs")
    p_prep.add_argument("--family")
    p_prep.add_argument("--p", type=int)
    p_prep.add_argument("--work")
    p_prep.set_defaults(func=cmd_prepare_inputs)

    p_cold = sub.add_parser("cold-template")
    p_cold.add_argument("--family")
    p_cold.add_argument("--p", type=int)
    p_cold.add_argument("--seed", type=int)
    p_cold.add_argument("--work")
    p_cold.set_defaults(func=cmd_cold_template)

    p_inc = sub.add_parser("incremental-rep")
    p_inc.add_argument("--family")
    p_inc.add_argument("--p", type=int)
    p_inc.add_argument("--rep", type=int)
    p_inc.add_argument("--parent-run")
    p_inc.add_argument("--template")
    p_inc.add_argument("--inputs")
    p_inc.add_argument("--work")
    p_inc.add_argument("--use-routed-json-decode", default="0")
    p_inc.add_argument("--init-p-calib", default="")
    p_inc.add_argument("--bram-calib", default="")
    p_inc.set_defaults(func=cmd_incremental_rep)

    p_full = sub.add_parser("full-rebuild-rep")
    p_full.add_argument("--family")
    p_full.add_argument("--p", type=int)
    p_full.add_argument("--seed", type=int)
    p_full.add_argument("--rep", type=int)
    p_full.add_argument("--inputs")
    p_full.add_argument("--out-root")
    p_full.set_defaults(func=cmd_full_rebuild_rep)

    args = ap.parse_args()
    return int(args.func(args))


if __name__ == "__main__":
    raise SystemExit(main())