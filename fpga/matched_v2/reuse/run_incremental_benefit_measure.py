#!/usr/bin/env python3
"""Measure incremental-update benefit vs full B2Q rebuild (fair outer timers, fresh processes)."""

from __future__ import annotations

import argparse
import json
import math
import os
import pickle
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from statistics import mean, median, quantiles
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.run_verified_independent_update import (  # noqa: E402
    TARGET_IMAGE,
    _ensure_template_parent,
)
from fpga.matched_v2.reuse.template_for_benefit import extract_and_save_template  # noqa: E402
from fpga.matched_v2.reuse.wp03_runner import WP02_ACCEPTANCE_SHA  # noqa: E402

COMMITTED = ROOT / "results" / "matched_v2" / "reuse" / "committed"
BENEFIT_OUT = COMMITTED / "incremental_benefit_measure.json"
WORKER = "fpga.matched_v2.reuse.benefit_measure_worker"


def _rss_gib(kib: int | None) -> float | None:
    if kib is None:
        return None
    return round(kib / 1048576.0, 3)


def _stats(values: list[float], *, label: str = "measured_wall-clock") -> dict[str, Any]:
    if not values:
        return {"label": "unverified", "n": 0}
    qs = quantiles(values, n=4) if len(values) >= 2 else [values[0], values[0], values[0]]
    return {
        "label": label,
        "n": len(values),
        "mean_s": round(mean(values), 3),
        "median_s": round(median(values), 3),
        "iqr_s": round(qs[2] - qs[0], 3),
        "min_s": round(min(values), 3),
        "max_s": round(max(values), 3),
        "samples_s": [round(v, 3) for v in values],
    }


def _rss_stats(kib: list[int | None]) -> dict[str, Any]:
    vals = [int(x) for x in kib if x is not None]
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


def _worker_env() -> dict[str, str]:
    env = os.environ.copy()
    env["COORDINATOR_ROOT"] = str(ROOT.resolve())
    return env


def _run_worker(*args: str) -> tuple[dict[str, Any], int]:
    cmd = [sys.executable, "-m", WORKER, *args]
    proc = subprocess.run(
        cmd,
        cwd=str(ROOT.resolve()),
        env=_worker_env(),
        capture_output=True,
        text=True,
    )
    if proc.stderr:
        sys.stderr.write(proc.stderr)
    if not proc.stdout.strip():
        raise RuntimeError(f"worker produced no stdout: {args!r} rc={proc.returncode}")
    doc = json.loads(proc.stdout.strip().splitlines()[-1])
    return doc, proc.returncode


def _prepare_shared_inputs(*, family: str, p: int, work: Path) -> Path:
    work.mkdir(parents=True, exist_ok=True)
    inputs_path = work / "shared_inputs.json"
    if inputs_path.is_file():
        return inputs_path
    doc, rc = _run_worker(
        "prepare-inputs",
        "--family",
        family,
        "--p",
        str(p),
        "--work",
        str(work),
    )
    if rc != 0 or not doc.get("ok"):
        raise RuntimeError(f"prepare-inputs failed: {doc}")
    return Path(doc["path"])


def _measure_cold_template(*, family: str, p: int, seed: int, work: Path) -> dict[str, Any]:
    doc, rc = _run_worker(
        "cold-template",
        "--family",
        family,
        "--p",
        str(p),
        "--seed",
        str(seed),
        "--work",
        str(work / "cold"),
    )
    if rc != 0:
        raise RuntimeError(f"cold-template failed: {doc}")
    return {
        "label": "measured_wall-clock",
        "bootstrap_parent": True,
        "parent_run": doc["parent_run"],
        "template_path": doc["template_path"],
        "template_route_wall_s": doc["template_route_wall_s"],
        "template_mapping_wall_s": doc["template_mapping_wall_s"],
        "template_total_wall_s": doc["template_total_wall_s"],
        "outer_wall_s": doc["outer_wall_s"],
        "n_coeff_sites": doc.get("n_coeff_sites"),
        "peak_rss_kib": doc.get("peak_rss_kib"),
        "peak_rss_label": doc.get("peak_rss_label", "measured_eda"),
        "note": "fresh process; includes full T16 synth+place+route + template map",
    }


def _ensure_existing_parent(*, family: str, p: int, seed: int) -> Path:
    """Bound WP02 parent for existing-template arm (bootstrap only if missing, not timed here)."""
    return _ensure_template_parent(family, p=p, seed=seed, bootstrap=True)


def measure_incremental_reps(
    *,
    family: str,
    p: int,
    parent_run: Path,
    template_path: Path,
    inputs_path: Path,
    use_routed_json_decode: bool,
    init_p_calib: Path | None,
    bram_calib: Path | None,
    work: Path,
    reps: int,
) -> dict[str, Any]:
    outer: list[float] = []
    enc: list[float] = []
    patch: list[float] = []
    dec: list[float] = []
    ver: list[float] = []
    rss_kib: list[int] = []
    passes: list[bool] = []
    for r in range(reps):
        inc_args = [
            "incremental-rep",
            "--family",
            family,
            "--p",
            str(p),
            "--rep",
            str(r),
            "--parent-run",
            str(parent_run),
            "--template",
            str(template_path),
            "--inputs",
            str(inputs_path),
            "--work",
            str(work / f"inc_r{r}"),
            "--use-routed-json-decode",
            "1" if use_routed_json_decode else "0",
        ]
        if init_p_calib is not None:
            inc_args.extend(["--init-p-calib", str(init_p_calib)])
        if bram_calib is not None:
            inc_args.extend(["--bram-calib", str(bram_calib)])
        doc, rc = _run_worker(*inc_args)
        if rc != 0 and not doc.get("decode_pass"):
            raise RuntimeError(f"incremental rep {r} failed: {doc}")
        outer.append(float(doc["outer_wall_s"]))
        enc.append(float(doc["encode_s"]))
        patch.append(float(doc["patch_s"]))
        dec.append(float(doc["decode_s"]))
        ver.append(float(doc["verify_s"]))
        rss_kib.append(int(doc["peak_rss_kib"]))
        passes.append(bool(doc["decode_pass"]))
    last_mm = doc.get("trit_mismatch_16384")
    return {
        "encode": _stats(enc),
        "patch": _stats(patch),
        "decode": _stats(dec),
        "verify": _stats(ver),
        "phase_sum": _stats([e + p_ + d + v for e, p_, d, v in zip(enc, patch, dec, ver)]),
        "outer_wall": _stats(outer),
        "peak_rss": _rss_stats(rss_kib),
        "decode_pass_all_reps": all(passes),
        "verified_fasm_endpoint_pass_all_reps": all(passes),
        "trit_mismatch_last": last_mm,
    }


def run_full_rebuild_reps(
    *,
    family: str,
    p: int,
    seed: int,
    inputs_path: Path,
    reps: int,
    rebuild_root: Path,
) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for r in range(reps):
        doc, rc = _run_worker(
            "full-rebuild-rep",
            "--family",
            family,
            "--p",
            str(p),
            "--seed",
            str(seed),
            "--rep",
            str(r),
            "--inputs",
            str(inputs_path),
            "--out-root",
            str(rebuild_root),
        )
        rows.append(
            {
                "rep": r,
                "label": "measured_eda",
                "exit_code": 0 if doc.get("ok") else 1,
                "terminal_status": doc.get("terminal_status"),
                "attempt_dir": doc.get("attempt_dir"),
                "outer_wall_s": doc.get("outer_wall_s"),
                "rebuild_wall_s": doc.get("rebuild_wall_s"),
                "verified_endpoint_s": doc.get("verified_endpoint_s"),
                "wall_s": doc.get("outer_wall_s"),
                "peak_rss_kib": doc.get("peak_rss_kib"),
                "yosys_wall_s": doc.get("yosys_wall_s"),
                "nextpnr_wall_s": doc.get("nextpnr_wall_s"),
                "verified_fasm_endpoint": doc.get("verified_fasm_endpoint"),
                "qualified": doc.get("ok"),
            }
        )
        if rc != 0:
            raise RuntimeError(f"full rebuild rep {r} failed: {doc}")
    return rows


def break_even_updates(
    *,
    cold_template_s: float,
    full_outer_mean: float,
    inc_outer_mean: float,
) -> dict[str, Any]:
    delta = full_outer_mean - inc_outer_mean
    if delta <= 0:
        return {
            "label": "derived",
            "cold_template_charged": {
                "label": "derived",
                "break_even_updates": None,
                "note": "incremental outer wall not cheaper than full rebuild outer wall",
            },
            "existing_template": {
                "label": "derived",
                "break_even_updates": None,
                "note": "incremental outer wall not cheaper than full rebuild outer wall",
            },
        }
    cold_n = math.ceil(cold_template_s / delta)
    return {
        "label": "derived",
        "cold_template_charged": {
            "label": "derived",
            "scenario": "cold_template_charged",
            "formula": "ceil(cold_template_outer_s / (full_rebuild_outer_mean_s - incremental_outer_mean_s))",
            "cold_template_outer_s": round(cold_template_s, 3),
            "full_rebuild_outer_mean_s": round(full_outer_mean, 3),
            "incremental_outer_mean_s": round(inc_outer_mean, 3),
            "delta_s": round(delta, 3),
            "break_even_updates": cold_n,
            "cold_first_update_wall_s": round(cold_template_s + inc_outer_mean, 3),
            "cold_first_update_beats_single_rebuild": (cold_template_s + inc_outer_mean)
            < full_outer_mean,
        },
        "existing_template": {
            "label": "derived",
            "scenario": "existing_template",
            "formula": "per-update savings = full_rebuild_outer_mean_s - incremental_outer_mean_s",
            "full_rebuild_outer_mean_s": round(full_outer_mean, 3),
            "incremental_outer_mean_s": round(inc_outer_mean, 3),
            "delta_s": round(delta, 3),
            "break_even_updates": 1,
        },
    }


def run_family_case(
    *,
    family: str,
    p: int,
    seed: int,
    reps: int,
    work: Path,
    rebuild_root: Path,
    measure_cold: bool,
) -> dict[str, Any]:
    inputs_path = _prepare_shared_inputs(family=family, p=p, work=work)
    cold_info: dict[str, Any] = {"label": "unverified", "note": "cold template not measured"}
    if measure_cold:
        cold_info = _measure_cold_template(family=family, p=p, seed=seed, work=work)

    parent_run = _ensure_existing_parent(family=family, p=p, seed=seed)
    tpl_path = work / f"template_existing_{family}_P{p}_s{seed}.json"
    tpl, meta = extract_and_save_template(parent_run, family=family, out_path=tpl_path)
    use_routed_json_decode = bool(meta.get("use_routed_json_decode"))
    init_p_calib: Path | None = None
    bram_calib: Path | None = None
    if family == "init_p" and not use_routed_json_decode:
        from fpga.matched_v2.reuse.init_p_prjxray_calib import calibrate_from_parent

        cal6, cal5, _ = calibrate_from_parent(parent_run)
        init_p_calib = work / "init_p_calib.pkl"
        with init_p_calib.open("wb") as fh:
            pickle.dump((cal6, cal5), fh)
    if family == "bram":
        from fpga.matched_v2.reuse.bram_fasm_decode import calibrate_bram_yosys_perms

        cal = calibrate_bram_yosys_perms(parent_run, tpl["entries"])
        bram_calib = work / "bram_calib.pkl"
        with bram_calib.open("wb") as fh:
            pickle.dump(cal, fh)

    incremental = measure_incremental_reps(
        family=family,
        p=p,
        parent_run=parent_run,
        template_path=tpl_path,
        inputs_path=inputs_path,
        use_routed_json_decode=use_routed_json_decode,
        init_p_calib=init_p_calib,
        bram_calib=bram_calib,
        work=work,
        reps=reps,
    )
    full_rows = run_full_rebuild_reps(
        family=family,
        p=p,
        seed=seed,
        inputs_path=inputs_path,
        reps=reps,
        rebuild_root=rebuild_root,
    )
    full_outer = [float(x["outer_wall_s"]) for x in full_rows if x.get("outer_wall_s") is not None]
    full_rss = [x.get("peak_rss_kib") for x in full_rows]
    inc_outer_mean = float(incremental["outer_wall"]["mean_s"])
    full_mean = mean(full_outer) if full_outer else 0.0
    cold_s = float(cold_info.get("outer_wall_s") or cold_info.get("template_total_wall_s") or 0.0)
    be = break_even_updates(
        cold_template_s=cold_s,
        full_outer_mean=full_mean,
        inc_outer_mean=inc_outer_mean,
    )
    rebuild_verify = all(
        (x.get("verified_fasm_endpoint") or {}).get("decode_pass") for x in full_rows
    )
    return {
        "family": family,
        "p": p,
        "seed": seed,
        "target_image": TARGET_IMAGE,
        "template_parent_sha": WP02_ACCEPTANCE_SHA[:12],
        "shared_inputs": str(inputs_path),
        "existing_template_parent": str(parent_run),
        "use_routed_json_decode": use_routed_json_decode,
        "cold_template_creation": cold_info,
        "template_existing": {
            "label": "derived",
            "template_path": str(tpl_path),
            "n_coeff_sites": tpl.get("n_coeff_sites"),
            "parent_run": str(parent_run),
        },
        "incremental_update": incremental,
        "full_target_rebuild": {
            "label": "measured_eda",
            "reps": reps,
            "runs": full_rows,
            "outer_wall": _stats(full_outer, label="measured_eda"),
            "peak_rss": _rss_stats(full_rss),
            "verified_fasm_endpoint_pass_all_reps": rebuild_verify,
        },
        "break_even": be,
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--families", default="lutram,bram,init_s,init_p")
    ap.add_argument("--ps", default="8,64")
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--reps", type=int, default=5)
    ap.add_argument("--skip-cold-template", action="store_true")
    ap.add_argument("--out", type=Path, default=BENEFIT_OUT)
    args = ap.parse_args()

    if not (ROOT / "env" / "openxc7.sh").is_file() and not os.environ.get("OPENXC7_ENV"):
        print(
            "warning: env/openxc7.sh missing; full rebuild requires toolchain",
            file=sys.stderr,
        )

    work = ROOT / "results/matched_v2/reuse/benefit_measure_work"
    rebuild_root = ROOT / "results/matched_v2/reuse/benefit_full_rebuilds"
    work.mkdir(parents=True, exist_ok=True)
    families = [x.strip() for x in args.families.split(",") if x.strip()]
    ps = [int(x) for x in args.ps.split(",") if x.strip()]

    rows: list[dict[str, Any]] = []
    for p in ps:
        for family in families:
            try:
                rows.append(
                    run_family_case(
                        family=family,
                        p=p,
                        seed=args.seed,
                        reps=args.reps,
                        work=work / f"P{p}_s{args.seed}" / family,
                        rebuild_root=rebuild_root,
                        measure_cold=not args.skip_cold_template,
                    )
                )
            except Exception as exc:
                rows.append(
                    {
                        "family": family,
                        "p": p,
                        "seed": args.seed,
                        "status": "failed",
                        "label": "measured_eda",
                        "error": str(exc),
                    }
                )
                print(f"case {family} P{p} failed: {exc}", file=sys.stderr)

    doc = {
        "schema": "matched_v2_incremental_benefit_v3",
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "methodology": {
            "fresh_process_per_rep": True,
            "shared_logical_oracle": True,
            "incremental_timer": "outer_wall-clock includes encode+patch+decode+verify; oracle via shared_inputs",
            "full_rebuild_timer": "outer_wall-clock includes WP03 rebuild + verified decoded-trit endpoint",
            "incremental_peak_rss": "process ru_maxrss per incremental subprocess",
            "cold_template": "separate fresh process; full T16 route + map",
            "break_even_uses": "incremental outer_wall mean vs full rebuild outer_wall mean",
        },
        "openxc7_pin": "68a64b2137d6229599ae149f43c8dfa43235cd26",
        "device": "xc7a200tsbg484",
        "target_image": TARGET_IMAGE,
        "template_parent": f"bound_wp02_0a5d430 @ {WP02_ACCEPTANCE_SHA}",
        "repetitions": args.reps,
        "bitstream_production": {
            "label": "derived",
            "included": False,
            "note": "Both arms stop at routed.json + routed.fasm; bitstream excluded",
        },
        "rows": rows,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    failed = [r for r in rows if r.get("status") == "failed"]
    print(json.dumps({"wrote": str(args.out), "cases": len(rows), "failed": len(failed)}, indent=2))
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())