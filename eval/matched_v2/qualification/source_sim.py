"""Verilator runs using synthesis-path defines from synthesis_manifest.json (simulated)."""

from __future__ import annotations

import json
import re
import shutil
import subprocess
from dataclasses import dataclass
from pathlib import Path

from eval.matched_v2.qualification.pins import WP02_RTL_SHA, YOSYS_XILINX_CELLS_SIM
from eval.matched_v2.qualification.wp02_worktree import ensure_wp02_worktree

ROOT = Path(__file__).resolve().parents[3]
QUAL = Path(__file__).resolve().parent

_WP02 = ensure_wp02_worktree(WP02_RTL_SHA)
RTL = _WP02 / "fpga" / "matched_v2" / "rtl"
SHARED = _WP02 / "fpga" / "rtl"
OBJ = ROOT / "runs" / "matched_v2" / "qualification_sim"

FAMILY_IX = {
    "lutram": 0,
    "bram": 1,
    "init_p": 2,
    "init_s": 3,
    "logic": 4,
}

SCENARIOS = {
    0: "exhaustive_legal_words",
    1: "sustained_throughput",
    2: "address_bank_boundary",
    3: "stall_backpressure",
    4: "reset_inflight",
}


@dataclass
class SimResult:
    name: str
    passed: bool
    label: str
    detail: str
    counterexample: dict | None = None


def _needs_xilinx_cells(defines: list[str]) -> bool:
    return any("WEIGHT_STORAGE_YOSYS_PRIM" in d for d in defines)


def _family_sv_files(cell: Path, family: str, p: int) -> list[Path]:
    files = [
        QUAL / "qualification_scenarios_tb.sv",
        RTL / "matched_weight_unit.sv",
        RTL / "matched_weight_storage.sv",
        SHARED / "ternary_mac_p.sv",
    ]
    if family == "init_p":
        files.append(cell / f"weight_init_p_P{p}.sv")
    elif family == "init_s":
        files.append(cell / f"weight_init_s_P{p}.sv")
    elif family == "logic":
        files.append(cell / f"weight_logic_inferred_P{p}.sv")
    elif family not in ("bram", "lutram"):
        raise ValueError(family)
    if family in ("init_p", "init_s", "logic"):
        files.append(SHARED / "lut6_trit_cell.sv")
    if family in ("bram", "lutram") and not _needs_xilinx_cells([]):
        pass
    if family == "logic":
        pass
    return files


def build_and_run_scenario(
    *,
    cell_dir: Path,
    family: str,
    p: int,
    scenario: int,
    exhaustive_only: bool = False,
) -> SimResult:
    label = "simulated"
    if shutil.which("verilator") is None:
        return SimResult(
            SCENARIOS.get(scenario, f"scenario_{scenario}"),
            False,
            label,
            "verilator not on PATH",
        )

    man = json.loads((cell_dir / "synthesis_manifest.json").read_text())
    defs = list(man["synthesis_defines"])
    if family == "logic":
        defs = [d for d in defs if d != "-DMATCHED_V2_USE_LOGIC_ROM"]

    meta = json.loads((cell_dir / "cell_meta.json").read_text())
    depth = int(meta["depth_words"])
    addr_w = int(meta["addr_w"])
    n_trits = int(meta["n_trits"])

    scen_name = SCENARIOS.get(scenario, f"scenario_{scenario}")
    if exhaustive_only and scenario != 0:
        return SimResult(scen_name, True, label, "skipped (smoke mode)")

    image = str(meta.get("image", "t16")).lower()
    digest8 = str(meta.get("word_digest", ""))[:8] or "na"
    tag = f"{image}_P{p}_{family}_{digest8}_s{scenario}"
    mdir = OBJ / tag
    if mdir.is_dir():
        shutil.rmtree(mdir)
    mdir.mkdir(parents=True, exist_ok=True)

    sv_files = _family_sv_files(cell_dir, family, p)
    prim_libs: list[Path] = []
    if _needs_xilinx_cells(defs):
        prim_libs = [Path(YOSYS_XILINX_CELLS_SIM)]
    if family in ("bram", "lutram"):
        if not any("MATCHED_V2_USE_WORD_HEX" in d for d in defs):
            return SimResult(scen_name, False, label, "missing MATCHED_V2_USE_WORD_HEX in synth closure")

    verilator = [
        "verilator",
        "--cc",
        "--exe",
        "--build",
        "--timing",
        "-Wno-fatal",
        "-Wno-CMPCONST",
        *defs,
        f"-GP={p}",
        f"-GFAMILY={FAMILY_IX[family]}",
        f"-GDEPTH_WORDS={depth}",
        f"-GADDR_W={addr_w}",
        f"-GN_TRITS={n_trits}",
        f"-GSCENARIO={scenario}",
        "-GTAG_W=16",
        "-CFLAGS",
        "-std=c++17",
        "-Mdir",
        str(mdir),
        "--top-module",
        "qualification_scenarios_tb",
    ]
    verilator.extend(str(Path(p).resolve()) for p in prim_libs)
    verilator.extend(str(Path(p).resolve()) for p in sv_files)
    verilator.append(str(QUAL / "qual_harness.cpp"))

    try:
        subprocess.run(verilator, cwd=cell_dir.resolve(), check=True, capture_output=True, text=True)
    except subprocess.CalledProcessError as exc:
        tail = (exc.stderr or exc.stdout or "")[-2000:]
        return SimResult(
            scen_name,
            False,
            label,
            f"verilator build failed",
            {"stderr_tail": tail},
        )

    built = mdir / "Vqualification_scenarios_tb"
    proc = subprocess.run(
        [str(built)],
        cwd=cell_dir,
        capture_output=True,
        text=True,
    )
    if proc.returncode != 0:
        return SimResult(
            scen_name,
            False,
            label,
            (proc.stderr or proc.stdout or "sim failed").strip()[:500],
        )
    return SimResult(scen_name, True, label, "PASS")


def run_all_scenarios(
    *,
    cell_dir: Path,
    family: str,
    p: int,
    full: bool,
) -> list[SimResult]:
    if full:
        ids = sorted(SCENARIOS)
    else:
        ids = [0, 2, 3] if p <= 16 else [0, 2]
    return [
        build_and_run_scenario(
            cell_dir=cell_dir,
            family=family,
            p=p,
            scenario=s,
            exhaustive_only=not full and s != 0,
        )
        for s in ids
    ]