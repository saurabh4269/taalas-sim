#!/usr/bin/env python3
"""Measure incremental-update benefit vs full B2Q rebuild (LUTRAM P8/P64; optional BRAM/INIT-S)."""

from __future__ import annotations

import argparse
import json
import math
import os
import resource
import shutil
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from statistics import mean
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.incremental_update_core import run_incremental_core  # noqa: E402
from fpga.matched_v2.reuse.run_verified_independent_update import (  # noqa: E402
    TARGET_IMAGE,
    _ensure_template_parent,
    _independent_target_oracle,
)
from fpga.matched_v2.reuse.time_parse import parse_time_verbose  # noqa: E402
from fpga.matched_v2.reuse.verified_update_template import (  # noqa: E402
    extract_template,
    extract_template_cells_only,
    save_template,
)
from fpga.matched_v2.reuse.wp03_runner import (  # noqa: E402
    WP02_ACCEPTANCE_SHA,
    attempt_dir_for,
    ensure_runner_worktree,
    sync_matched_v2_generator_closure,
    toolchain_env,
)

COMMITTED = ROOT / "results" / "matched_v2" / "reuse" / "committed"
BENEFIT_OUT = COMMITTED / "incremental_benefit_measure.json"


def _rss_gib(kib: int | None) -> float | None:
    if kib is None:
        return None
    return round(kib / 1048576.0, 3)


def _stats(values: list[float]) -> dict[str, Any]:
    if not values:
        return {"label": "unverified", "n": 0}
    return {
        "label": "measured_wall-clock",
        "n": len(values),
        "mean_s": round(mean(values), 3),
        "min_s": round(min(values), 3),
        "max_s": round(max(values), 3),
        "samples_s": [round(v, 3) for v in values],
    }


def _rss_stats(kib: list[int | None]) -> dict[str, Any]:
    vals = [x for x in kib if x is not None]
    if not vals:
        return {"label": "unverified", "n": 0}
    mean_kib = int(mean(vals))
    return {
        "label": "measured_eda",
        "n": len(vals),
        "mean_peak_rss_kib": mean_kib,
        "mean_peak_rss_gib": _rss_gib(mean_kib),
        "max_peak_rss_kib": max(vals),
        "max_peak_rss_gib": _rss_gib(max(vals)),
        "samples_kib": vals,
        "samples_gib": [_rss_gib(x) for x in vals],
    }


def measure_template_creation(
    *,
    family: str,
    p: int,
    seed: int,
    bootstrap_parent: bool,
    work: Path,
) -> dict[str, Any]:
    t_route0 = time.perf_counter()
    parent_run = _ensure_template_parent(family, p=p, seed=seed, bootstrap=bootstrap_parent)
    route_s = time.perf_counter() - t_route0
    tpl_path = work / f"template_{family}_P{p}_s{seed}.json"
    t_map0 = time.perf_counter()
    try:
        tpl = extract_template(parent_run, family=family)
        lhs_deferred = False
    except ValueError as exc:
        if family != "init_p":
            raise
        tpl = extract_template_cells_only(parent_run, family=family)
        lhs_deferred = True
        defer_note = str(exc)
    else:
        defer_note = None
    map_s = time.perf_counter() - t_map0
    save_template(tpl, tpl_path)
    out: dict[str, Any] = {
        "label": "measured_wall-clock",
        "parent_run": str(parent_run),
        "template_route_wall_s": round(route_s, 3),
        "template_mapping_wall_s": round(map_s, 3),
        "template_total_wall_s": round(route_s + map_s, 3),
        "template_path": str(tpl_path),
        "n_coeff_sites": tpl.get("n_coeff_sites"),
        "bootstrap_parent": bootstrap_parent,
    }
    if lhs_deferred:
        out["lhs_map_deferred"] = True
        out["note"] = defer_note
    return out, tpl, parent_run


def run_full_rebuild_timed(
    *,
    family: str,
    p: int,
    seed: int,
    rep: int,
    out_root: Path,
) -> dict[str, Any]:
    """Full B2Q synth+place+route+fasm via WP03 CLI, wrapped in /usr/bin/time -v."""
    pin = WP02_ACCEPTANCE_SHA
    wt = ensure_runner_worktree()
    sync_matched_v2_generator_closure(ROOT, wt)
    out_abs = out_root.resolve()
    out_abs.mkdir(parents=True, exist_ok=True)
    env = toolchain_env(pin)
    attempt_id = f"benefit_full_b2q_r{rep}"
    tlog = out_abs / family / f"P{p}_s{seed}" / f"{attempt_id}.time"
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
        family,
        "--p",
        str(p),
        "--seed",
        str(seed),
        "--attempt-id",
        attempt_id,
        "--candidate-label",
        "incremental-benefit full B2Q rebuild",
        "--out-root",
        str(out_abs),
    ]
    env["COORDINATOR_ROOT"] = str(ROOT.resolve())
    time_bin = shutil.which("/usr/bin/time") or shutil.which("time")
    if time_bin:
        outer = [time_bin, "-v", "-o", str(tlog), *cmd]
    else:
        outer = cmd
    proc = subprocess.run(outer, cwd=wt, env=env, capture_output=True, text=True)
    adir = attempt_dir_for(out_abs, TARGET_IMAGE, family, attempt_id, p=p, seed=seed)
    timing = parse_time_verbose(tlog) if time_bin else {"label": "unverified"}
    summary: dict[str, Any] = {}
    sp = adir / "status_summary.json"
    if sp.is_file():
        summary = json.loads(sp.read_text())
    stages = {s["name"]: s for s in summary.get("stages", [])}
    y = stages.get("yosys", {})
    n = stages.get("nextpnr", {})
    return {
        "rep": rep,
        "label": "measured_eda",
        "attempt_dir": str(adir),
        "exit_code": proc.returncode,
        "terminal_status": summary.get("terminal_status"),
        "wall_s": timing.get("wall_s"),
        "peak_rss_kib": timing.get("peak_rss_kib"),
        "time_log": str(tlog) if time_bin else None,
        "yosys_wall_s": y.get("wall_s"),
        "yosys_peak_rss_kib": y.get("peak_rss_kib"),
        "nextpnr_wall_s": n.get("wall_s"),
        "nextpnr_peak_rss_kib": n.get("peak_rss_kib"),
        "qualified": summary.get("terminal_status") == "qualified",
        "routed_json": (adir / "routed.json").is_file(),
        "routed_fasm": (adir / "routed.fasm").is_file(),
    }


def measure_incremental_reps(
    *,
    family: str,
    p: int,
    seed: int,
    parent_run: Path,
    tpl: dict[str, Any],
    use_routed_json_decode: bool,
    work: Path,
    reps: int,
) -> dict[str, Any]:
    target_words, _ = _independent_target_oracle(family=family, p=p, work=work / "oracle_cache")
    enc: list[float] = []
    patch: list[float] = []
    dec: list[float] = []
    ver: list[float] = []
    tot: list[float] = []
    outer: list[float] = []
    rss_kib: list[int] = []
    passes: list[bool] = []
    for r in range(reps):
        patched = work / f"patched_r{r}_{family}_P{p}.fasm"
        t_outer0 = time.perf_counter()
        row = run_incremental_core(
            family=family,
            p=p,
            parent_run=parent_run,
            tpl=tpl,
            target_words=target_words,
            patched_fasm=patched,
            use_routed_json_decode=use_routed_json_decode,
        )
        outer.append(round(time.perf_counter() - t_outer0, 3))
        rss_kib.append(int(resource.getrusage(resource.RUSAGE_SELF).ru_maxrss))
        enc.append(row["encode_s"])
        patch.append(row["patch_s"])
        dec.append(row["decode_s"])
        ver.append(row["verify_s"])
        tot.append(row["wall_s"])
        passes.append(row["decode_pass"])
    return {
        "encode": _stats(enc),
        "patch": _stats(patch),
        "decode": _stats(dec),
        "verify": _stats(ver),
        "total": _stats(tot),
        "outer_wall": _stats(outer),
        "peak_rss": _rss_stats(rss_kib),
        "decode_pass_all_reps": all(passes),
        "trit_mismatch_last": row.get("trit_mismatch_16384"),
    }


def break_even_updates(*, template_s: float, full_mean_s: float, inc_mean_s: float) -> dict[str, Any]:
    delta = full_mean_s - inc_mean_s
    if delta <= 0:
        return {
            "label": "derived",
            "cold_template_charged": {
                "label": "derived",
                "break_even_updates": None,
                "note": "incremental not cheaper than full rebuild on measured means",
            },
            "existing_template": {
                "label": "derived",
                "break_even_updates": None,
                "note": "incremental not cheaper than full rebuild on measured means",
            },
        }
    cold_n = math.ceil(template_s / delta)
    cold = {
        "label": "derived",
        "scenario": "cold_template_charged",
        "formula": "ceil(template_total_wall_s / (full_rebuild_mean_s - incremental_total_mean_s))",
        "template_total_wall_s": round(template_s, 3),
        "full_rebuild_mean_s": round(full_mean_s, 3),
        "incremental_total_mean_s": round(inc_mean_s, 3),
        "delta_s": round(delta, 3),
        "break_even_updates": cold_n,
        "cold_first_update_wall_s": round(template_s + inc_mean_s, 3),
        "cold_first_update_beats_single_rebuild": (template_s + inc_mean_s) < full_mean_s,
    }
    existing = {
        "label": "derived",
        "scenario": "existing_template",
        "formula": "per-update savings = full_rebuild_mean_s - incremental_total_mean_s",
        "full_rebuild_mean_s": round(full_mean_s, 3),
        "incremental_total_mean_s": round(inc_mean_s, 3),
        "delta_s": round(delta, 3),
        "break_even_updates": 1,
    }
    return {
        "label": "derived",
        "cold_template_charged": cold,
        "existing_template": existing,
    }


def run_family_case(
    *,
    family: str,
    p: int,
    seed: int,
    reps: int,
    bootstrap_parent: bool,
    run_full_rebuild: bool,
    work: Path,
    rebuild_root: Path,
) -> dict[str, Any]:
    use_routed_json_decode = family == "init_p"
    tpl_info, tpl, parent_run = measure_template_creation(
        family=family,
        p=p,
        seed=seed,
        bootstrap_parent=bootstrap_parent,
        work=work,
    )
    incremental = measure_incremental_reps(
        family=family,
        p=p,
        seed=seed,
        parent_run=parent_run,
        tpl=tpl,
        use_routed_json_decode=use_routed_json_decode,
        work=work,
        reps=reps,
    )
    full_rows: list[dict[str, Any]] = []
    if run_full_rebuild:
        for r in range(reps):
            full_rows.append(
                run_full_rebuild_timed(
                    family=family,
                    p=p,
                    seed=seed,
                    rep=r,
                    out_root=rebuild_root,
                )
            )
    full_walls = [float(x["wall_s"]) for x in full_rows if x.get("wall_s") is not None]
    full_rss = [x.get("peak_rss_kib") for x in full_rows]
    be = break_even_updates(
        template_s=float(tpl_info["template_total_wall_s"]),
        full_mean_s=mean(full_walls) if full_walls else 0.0,
        inc_mean_s=float(incremental["total"]["mean_s"])
        if incremental["total"].get("mean_s") is not None
        else 0.0,
    )
    if not full_walls:
        be = {
            "label": "unverified",
            "cold_template_charged": {"label": "unverified", "break_even_updates": None},
            "existing_template": {"label": "unverified", "break_even_updates": None},
            "note": "full rebuild not measured",
        }
    return {
        "family": family,
        "p": p,
        "seed": seed,
        "target_image": TARGET_IMAGE,
        "template_parent_sha": WP02_ACCEPTANCE_SHA[:12],
        "template_creation": tpl_info,
        "incremental_update": incremental,
        "full_target_rebuild": {
            "label": "measured_eda",
            "reps": reps,
            "runs": full_rows,
            "wall": _stats(full_walls),
            "peak_rss": _rss_stats(full_rss),
        },
        "break_even": be,
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--families", default="lutram")
    ap.add_argument("--ps", default="8,64")
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--reps", type=int, default=3)
    ap.add_argument("--bootstrap-parent", action="store_true")
    ap.add_argument("--skip-full-rebuild", action="store_true")
    ap.add_argument("--out", type=Path, default=BENEFIT_OUT)
    args = ap.parse_args()

    if not (ROOT / "env" / "openxc7.sh").is_file() and not os.environ.get("OPENXC7_ENV"):
        print(
            "warning: env/openxc7.sh missing; full rebuild and bootstrap require toolchain",
            file=sys.stderr,
        )

    work = ROOT / "results" / "matched_v2" / "reuse" / "benefit_measure_work"
    rebuild_root = ROOT / "results" / "matched_v2" / "reuse" / "benefit_full_rebuilds"
    work.mkdir(parents=True, exist_ok=True)
    families = [x.strip() for x in args.families.split(",") if x.strip()]
    ps = [int(x) for x in args.ps.split(",") if x.strip()]

    rows: list[dict[str, Any]] = []
    for p in ps:
        for family in families:
            rows.append(
                run_family_case(
                    family=family,
                    p=p,
                    seed=args.seed,
                    reps=args.reps,
                    bootstrap_parent=args.bootstrap_parent,
                    run_full_rebuild=not args.skip_full_rebuild,
                    work=work / f"P{p}_s{args.seed}" / family,
                    rebuild_root=rebuild_root,
                )
            )

    doc = {
        "schema": "matched_v2_incremental_benefit_v2",
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "openxc7_pin": "68a64b2137d6229599ae149f43c8dfa43235cd26",
        "device": "xc7a200tsbg484",
        "target_image": TARGET_IMAGE,
        "template_parent": f"bound_wp02_0a5d430 @ {WP02_ACCEPTANCE_SHA}",
        "repetitions": args.reps,
        "bitstream_production": {
            "label": "derived",
            "included": False,
            "note": "Both arms stop at routed.json + routed.fasm (WP03 qualified); bitstream excluded for both",
        },
        "rows": rows,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(args.out), "cases": len(rows)}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())