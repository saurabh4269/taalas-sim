#!/usr/bin/env python3
"""Continuous req_valid stress with randomized rsp_ready (WP05 gate, independent of WP02 suite)."""

from __future__ import annotations

import json
import shutil
import subprocess
import sys
import time
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.qualification.pins import (  # noqa: E402
    FAMILIES,
    IMAGES,
    STRESS_SEEDS,
    WIDTHS,
    WP02_RTL_SHA,
    WP03_RUNNER_SHA,
)
from eval.matched_v2.qualification.wp02_worktree import ensure_wp02_worktree, wp02_env  # noqa: E402
from eval.matched_v2.qualification.wp03_synth import emit_cell_wp03_closure  # noqa: E402

QUAL = Path(__file__).resolve().parent
OBJ = ROOT / "runs/matched_v2/qualification_continuous_stress"
RESULTS = ROOT / "results/matched_v2/qualification"

FAMILY_IX = {"lutram": 0, "bram": 1, "init_p": 2, "init_s": 3, "logic": 4}

_build_cache: dict[str, Path] = {}


@dataclass
class StressResult:
    image: str
    p: int
    family: str
    seed: int
    passed: bool
    errors: int
    accepted: int
    drained: int
    lost_rsp_pulse: bool
    label: str
    cex_line: str | None


def _cell(image: str, p: int, family: str, wp02_sha: str) -> Path:
    out = ROOT / "runs/matched_v2/qualification_cells" / f"{image}_P{p}_{family}"
    meta_path = out / "cell_meta.json"
    needs = not meta_path.is_file()
    if meta_path.is_file():
        from fpga.matched_v2.generator.emit_ooc import synth_defines

        meta = json.loads(meta_path.read_text())
        if not str(meta.get("source_commit", "")).startswith(wp02_sha[:8]):
            needs = True
        man_path = out / "synthesis_manifest.json"
        if man_path.is_file():
            raw = json.loads(man_path.read_text()).get("synthesis_defines", [])
            got = [f"-D{d}" if not str(d).startswith("-D") else str(d) for d in raw]
            if set(got) != set(synth_defines(family)):
                needs = True
    svh = out / "word_hex.svh"
    if svh.is_file() and '"/' not in svh.read_text():
        needs = True
    if needs:
        if out.exists():
            shutil.rmtree(out)
        emit_cell_wp03_closure(
            worktree_sha=WP03_RUNNER_SHA,
            wp02_sha=wp02_sha,
            image=image,
            p=p,
            family=family,
            out_dir=out,
        )
    return out


def _ensure_build(*, image: str, p: int, family: str, wp02_sha: str, cell: Path) -> Path | None:
    key = f"{wp02_sha[:8]}_{image}_P{p}_{family}"
    if key in _build_cache and _build_cache[key].is_file():
        return _build_cache[key]
    if shutil.which("verilator") is None:
        return None
    wt = ensure_wp02_worktree(wp02_sha)
    rtl = wt / "fpga/matched_v2/rtl"
    shared = wt / "fpga/rtl"
    meta = json.loads((cell / "cell_meta.json").read_text())
    mdir = OBJ / key
    if not (mdir / "Vcontinuous_req_stress_tb").is_file():
        if mdir.is_dir():
            shutil.rmtree(mdir)
        mdir.mkdir(parents=True, exist_ok=True)
        defs = ["-DMATCHED_V2_SIM", "-DMATCHED_V2_USE_LOGIC_ROM"]
        if family in ("bram", "lutram"):
            defs.append("-DMATCHED_V2_USE_WORD_HEX")
        sv = [
            QUAL / "continuous_req_stress_tb.sv",
            rtl / "matched_weight_unit.sv",
            rtl / "matched_weight_storage.sv",
            shared / "ternary_mac_p.sv",
        ]
        if family in ("init_p", "init_s", "logic"):
            sv.append(shared / "lut6_trit_cell.sv")
        if family == "init_p":
            sv.append(cell / f"weight_init_p_P{p}.sv")
        elif family == "init_s":
            sv.append(cell / f"weight_init_s_P{p}.sv")
        elif family == "logic":
            sv.append(cell / f"weight_logic_inferred_P{p}.sv")
        env = wp02_env(wt)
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
            "-GTAG_W=16",
            "-CFLAGS",
            "-std=c++17",
            "-Mdir",
            str(mdir),
            "--top-module",
            "continuous_req_stress_tb",
            *[str(x.resolve()) for x in sv],
            str((QUAL / "continuous_stress_harness.cpp").resolve()),
        ]
        proc = subprocess.run(cmd, cwd=ROOT, env=env, capture_output=True, text=True)
        if proc.returncode != 0:
            raise RuntimeError((proc.stderr or proc.stdout)[-1500:])
    exe = mdir / "Vcontinuous_req_stress_tb"
    _build_cache[key] = exe
    return exe


def run_one(
    *, image: str, p: int, family: str, seed: int, wp02_sha: str = WP02_RTL_SHA
) -> StressResult:
    label = "simulated"
    cell = _cell(image, p, family, wp02_sha)
    try:
        exe = _ensure_build(image=image, p=p, family=family, wp02_sha=wp02_sha, cell=cell)
    except RuntimeError as exc:
        return StressResult(image, p, family, seed, False, -1, 0, 0, False, label, str(exc)[:500])
    if exe is None:
        return StressResult(image, p, family, seed, False, -1, 0, 0, False, label, "no verilator")

    sim = subprocess.run(
        [str(exe), f"+SEED={seed}"],
        cwd=cell,
        capture_output=True,
        text=True,
    )
    out = sim.stdout + sim.stderr
    errors = accepted = drained = -1
    lost = False
    cex: str | None = None
    for line in out.splitlines():
        if line.startswith("CEX "):
            cex = line.strip()
        if line.startswith("continuous_stress:"):
            parts = dict(
                p.split("=", 1) for p in line.replace("continuous_stress:", "").strip().split()
            )
            errors = int(parts.get("errors", -1))
            accepted = int(parts.get("accepted", 0))
            drained = int(parts.get("drained", 0))
            lost = int(parts.get("lost_pulse", 0)) != 0
    passed = sim.returncode == 0 and errors == 0
    return StressResult(image, p, family, seed, passed, errors, accepted, drained, lost, label, cex)


def run_full_matrix(
    *,
    wp02_sha: str = WP02_RTL_SHA,
    images: tuple[str, ...] = IMAGES,
    widths: tuple[int, ...] = WIDTHS,
    families: tuple[str, ...] = FAMILIES,
    seeds: tuple[int, ...] = STRESS_SEEDS,
) -> dict:
    t0 = time.monotonic()
    rows: list[dict] = []
    failed: list[str] = []
    for image in images:
        for p in widths:
            for family in families:
                for seed in seeds:
                    r = run_one(image=image, p=p, family=family, seed=seed, wp02_sha=wp02_sha)
                    key = f"{image}_P{p}_{family}_s{seed}"
                    row = {
                        "key": key,
                        "image": r.image,
                        "p": r.p,
                        "family": r.family,
                        "seed": r.seed,
                        "passed": r.passed,
                        "errors": r.errors,
                        "accepted": r.accepted,
                        "drained": r.drained,
                        "lost_rsp_pulse": r.lost_rsp_pulse,
                        "cex_line": r.cex_line,
                        "label": r.label,
                    }
                    rows.append(row)
                    if not r.passed:
                        failed.append(key)
    report = {
        "label": "simulated",
        "wp02_sha": wp02_sha,
        "hypothesis": "continuous_req_valid_random_rsp_ready",
        "independent_of_wp02_stall_suite": True,
        "seeds": list(seeds),
        "total_runs": len(rows),
        "passed_runs": sum(1 for r in rows if r["passed"]),
        "failed_runs": len(failed),
        "failed": failed,
        "verdict": "pass" if not failed else "fail",
        "wall_s": round(time.monotonic() - t0, 2),
        "rows": rows,
    }
    return report


def main() -> int:
    import argparse

    ap = argparse.ArgumentParser()
    ap.add_argument("--image", default="t16")
    ap.add_argument("--p", type=int, default=8)
    ap.add_argument("--family", action="append")
    ap.add_argument("--seed", type=int, action="append")
    ap.add_argument("--wp02-sha", default=WP02_RTL_SHA)
    ap.add_argument(
        "--full-matrix",
        action="store_true",
        help="40 configs (t16+pr16 x P8-64 x 5 families) x seeds (41,7,99)",
    )
    args = ap.parse_args()

    RESULTS.mkdir(parents=True, exist_ok=True)
    if args.full_matrix:
        report = run_full_matrix(wp02_sha=args.wp02_sha)
        out_path = RESULTS / f"continuous_req_stress_matrix_{args.wp02_sha[:8]}.json"
        out_path.write_text(json.dumps(report, indent=2) + "\n")
        print(
            json.dumps(
                {
                    "verdict": report["verdict"],
                    "passed": report["passed_runs"],
                    "total": report["total_runs"],
                    "out": str(out_path),
                },
                indent=2,
            )
        )
        return 0 if report["verdict"] == "pass" else 1

    families = args.family or list(FAMILY_IX)
    seeds = tuple(args.seed) if args.seed else (41,)
    report = {
        "label": "simulated",
        "wp02_sha": args.wp02_sha,
        "image": args.image,
        "p": args.p,
        "families": [],
        "verdict": "pass",
    }
    any_fail = False
    for fam in families:
        for seed in seeds:
            r = run_one(image=args.image, p=args.p, family=fam, seed=seed, wp02_sha=args.wp02_sha)
            report["families"].append(
                {
                    "family": r.family,
                    "seed": r.seed,
                    "passed": r.passed,
                    "errors": r.errors,
                    "cex_line": r.cex_line,
                }
            )
            if not r.passed:
                any_fail = True
    report["verdict"] = "fail" if any_fail else "pass"
    out_path = RESULTS / f"continuous_req_stress_{args.wp02_sha[:8]}.json"
    out_path.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({"verdict": report["verdict"], "out": str(out_path)}, indent=2))
    return 1 if any_fail else 0


if __name__ == "__main__":
    raise SystemExit(main())