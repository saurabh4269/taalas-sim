#!/usr/bin/env python3
"""Continuous req_valid stress with randomized rsp_ready (suspected RTL defect probe)."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
from dataclasses import dataclass
from pathlib import Path

from eval.matched_v2.qualification.pins import YOSYS_XILINX_CELLS_SIM
from eval.matched_v2.qualification.wp02_worktree import ensure_wp02_worktree, wp02_env
from fpga.matched_v2.generator.emit_cell import emit_one_cell

ROOT = Path(__file__).resolve().parents[3]
QUAL = Path(__file__).resolve().parent
OBJ = ROOT / "runs/matched_v2/qualification_continuous_stress"
RESULTS = ROOT / "results/matched_v2/qualification"

FAMILY_IX = {"lutram": 0, "bram": 1, "init_p": 2, "init_s": 3, "logic": 4}

# Default: HEAD RTL on WP02 branch; pass --wp02-sha ef77d4d for regression.
WP02_STRESS_SHA = "HEAD"
WP03_RUNNER_SHA = "fda3e11eb86a0b6cc8ac6129f098693903f9b9a9"


@dataclass
class StressResult:
    family: str
    p: int
    passed: bool
    errors: int
    accepted: int
    drained: int
    lost_rsp_pulse: bool
    label: str
    trace: dict | None


def _cell(image: str, p: int, family: str) -> Path:
    out = ROOT / "runs/matched_v2/matrix" / f"{image}_P{p}_{family}"
    if not (out / "cell_meta.json").is_file():
        emit_one_cell(image=image, p=p, family=family, out_dir=out, source_commit="stress")
    return out


def _rtl_bundle(wp02_sha: str) -> tuple[Path, Path, dict[str, str]]:
    head = subprocess.check_output(["git", "-C", str(ROOT), "rev-parse", "HEAD"], text=True).strip()
    if wp02_sha in ("HEAD", "head") or head.startswith(wp02_sha[:8]) or wp02_sha.startswith(head[:8]):
        return ROOT / "fpga/matched_v2/rtl", ROOT / "fpga/rtl", dict(os.environ)
    wt = ensure_wp02_worktree(wp02_sha)
    return wt / "fpga/matched_v2/rtl", wt / "fpga/rtl", wp02_env(wt)


def run_one(
    *,
    image: str,
    p: int,
    family: str,
    wp02_sha: str = WP02_STRESS_SHA,
    seed: int = 41,
) -> StressResult:
    label = "simulated"
    if shutil.which("verilator") is None:
        return StressResult(family, p, False, -1, 0, 0, False, label, {"reason": "no verilator"})

    cell = _cell(image, p, family)
    rtl, shared, env = _rtl_bundle(wp02_sha)
    meta = json.loads((cell / "cell_meta.json").read_text())

    tag = f"{image}_P{p}_{family}"
    mdir = OBJ / tag
    if mdir.is_dir():
        shutil.rmtree(mdir)
    mdir.mkdir(parents=True)

    defs = ["-DMATCHED_V2_SIM", "-DMATCHED_V2_USE_LOGIC_ROM"]
    inc_dirs: list[str] = []
    if family in ("bram", "lutram"):
        defs.append("-DMATCHED_V2_USE_WORD_HEX")
        inc_dirs.append(f"-I{cell.resolve()}")
    prim = False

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

    cmd = [
        "verilator",
        "--cc",
        "--exe",
        "--build",
        "--timing",
        "-Wno-fatal",
        *inc_dirs,
        *defs,
        f"-GP={p}",
        f"-GFAMILY={FAMILY_IX[family]}",
        f"-GDEPTH_WORDS={meta['depth_words']}",
        f"-GADDR_W={meta['addr_w']}",
        f"-GN_TRITS={meta['n_trits']}",
        "-GTAG_W=16",
        f"-GSEED={seed}",
        "-CFLAGS",
        "-std=c++17",
        "-Mdir",
        str(mdir),
        "--top-module",
        "continuous_req_stress_tb",
        *[str(x.resolve()) for x in sv],
        str((QUAL / "continuous_stress_harness.cpp").resolve()),
    ]
    if prim:
        idx = cmd.index(str((QUAL / "continuous_req_stress_tb.sv").resolve()))
        cmd.insert(idx, str(Path(YOSYS_XILINX_CELLS_SIM).resolve()))
    proc = subprocess.run(cmd, cwd=ROOT, env=env, capture_output=True, text=True)
    if proc.returncode != 0:
        return StressResult(
            family,
            p,
            False,
            -1,
            0,
            0,
            False,
            label,
            {"build": (proc.stderr or proc.stdout)[-2000:]},
        )

    sim = subprocess.run(
        [str(mdir / "Vcontinuous_req_stress_tb")],
        cwd=cell,
        capture_output=True,
        text=True,
    )
    out = sim.stdout + sim.stderr
    errors = accepted = drained = -1
    lost = False
    for line in out.splitlines():
        if line.startswith("continuous_stress:"):
            tail = line.replace("continuous_stress:", "").strip().split()
            parts = dict(
                p.split("=", 1) for p in tail if "=" in p and len(p.split("=", 1)) == 2
            )
            errors = int(parts.get("errors", -1))
            accepted = int(parts.get("accepted", 0))
            drained = int(parts.get("drained", 0))
            lost = int(parts.get("lost_pulse", 0)) != 0
    passed = sim.returncode == 0 and errors == 0
    trace = {
        "wp02_sha": wp02_sha,
        "hypothesis": "continuous_req_valid_without_rsp_valid_gate",
        "lesson": "L-167",
        "stdout_tail": out[-4000:],
        "counterexample": None
        if passed
        else {
            "errors": errors,
            "accepted": accepted,
            "drained": drained,
            "lost_rsp_pulse": lost,
            "note": "rsp_valid deasserted while rsp_ready=0 before handshake — completed response dropped",
        },
    }
    return StressResult(family, p, passed, errors, accepted, drained, lost, label, trace)


def main() -> int:
    import argparse

    ap = argparse.ArgumentParser()
    ap.add_argument("--image", default="t16")
    ap.add_argument("--p", type=int, default=8)
    ap.add_argument("--family", action="append")
    ap.add_argument("--wp02-sha", default=WP02_STRESS_SHA)
    ap.add_argument("--seed", type=int, default=41)
    args = ap.parse_args()
    families = args.family or list(FAMILY_IX)
    report = {
        "wp02_sha": args.wp02_sha,
        "image": args.image,
        "p": args.p,
        "families": [],
        "verdict": "pass",
    }
    any_fail = False
    for fam in families:
        r = run_one(
            image=args.image,
            p=args.p,
            family=fam,
            wp02_sha=args.wp02_sha,
            seed=args.seed,
        )
        row = {
            "family": r.family,
            "passed": r.passed,
            "errors": r.errors,
            "accepted": r.accepted,
            "drained": r.drained,
            "lost_rsp_pulse": r.lost_rsp_pulse,
            "trace": r.trace,
        }
        report["families"].append(row)
        if not r.passed:
            any_fail = True
    report["verdict"] = "fail_defect_confirmed" if any_fail else "refuted_on_stress"
    RESULTS.mkdir(parents=True, exist_ok=True)
    out_path = RESULTS / f"continuous_req_stress_{args.wp02_sha[:8]}.json"
    out_path.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({"verdict": report["verdict"], "out": str(out_path)}, indent=2))
    return 1 if any_fail else 0


if __name__ == "__main__":
    raise SystemExit(main())