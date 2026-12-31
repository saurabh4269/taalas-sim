#!/usr/bin/env python3
"""Synthesize matched_v2 OOC cells (measured_eda): 5 families x P8/P64 x T16/PR16."""

from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.generator.emit_cell import emit_one_cell  # noqa: E402
from fpga.parse_xilinx_stat import load_cells  # noqa: E402
from fpga.matched_v2.sim.analyze_synth_netlist import (  # noqa: E402
    analyze_cell_dir,
    compare_init_s_topology,
)

GEN = ROOT / "fpga" / "matched_v2" / "generator"
OUT_ROOT = ROOT / "results" / "matched_v2" / "synth"
RESULTS = OUT_ROOT / "synth_matrix_results.json"

FAMILIES = ("lutram", "bram", "init_p", "init_s", "logic")
P_VALUES = (8, 64)
IMAGES = ("t16", "pr16")

DIST_RAM = re.compile(r"^RAM(32|64|128|256|512)X1[DS]|^RAM32M|^RAM64M")


def _yosys_bin() -> str:
    env = os.environ.get("YOSYS_NIX")
    if env and Path(env).joinpath("bin/yosys").is_file():
        return str(Path(env) / "bin/yosys")
    w = shutil.which("yosys")
    if not w:
        raise SystemExit("yosys not found; source openxc7-cloud.sh")
    return w


def _write_ys(manifest: Path, ys: Path, *, top_module: str | None = None) -> None:
    cmd = [
        sys.executable,
        str(GEN / "write_synth_ys.py"),
        "--manifest",
        str(manifest),
        "--out",
        str(ys),
    ]
    if top_module:
        cmd.extend(["--top-module", top_module])
    subprocess.run(cmd, cwd=ROOT, check=True)


def _summarize(cell_dir: Path) -> dict[str, int]:
    cells, _src = load_cells(cell_dir)
    return dict(cells)


def _roll(cells: dict[str, int]) -> dict[str, int]:
    ramb = sum(cells.get(k, 0) for k in cells if k.startswith("RAMB"))
    dist = sum(v for k, v in cells.items() if DIST_RAM.match(k))
    lut6_2 = cells.get("LUT6_2", 0)
    lut6 = cells.get("LUT6", 0)
    logic_only = sum(
        v
        for k, v in cells.items()
        if k.startswith("LUT") or k in ("MUXF7", "MUXF8", "CARRY4")
    )
    return {
        "RAMB18E1": cells.get("RAMB18E1", 0),
        "RAMB36E1": cells.get("RAMB36E1", 0),
        "ramb_total": ramb,
        "distributed_ram": dist,
        "LUT6_2": lut6_2,
        "LUT6": lut6,
        "lut_related": logic_only,
    }


def _synth_dynready(*, cell: Path, family: str, p: int, yosys: str) -> dict[str, int]:
    manifest = cell / "synthesis_manifest.json"
    man = json.loads(manifest.read_text())
    dyn_top = man.get("ooc_dynready_top_module", f"matched_v2_{family}_P{p}_dynready")
    ys = cell / "synth_dynready.ys"
    _write_ys(manifest, ys, top_module=dyn_top)
    log = cell / "yosys_dynready.log"
    subprocess.run(
        [yosys, "-l", str(log), "-q", "-s", "synth_dynready.ys"],
        cwd=cell,
        check=True,
        env={**os.environ, "PYTHONPATH": str(ROOT)},
    )
    return _roll(_summarize(cell))


def run_one(*, image: str, p: int, family: str, yosys: str) -> dict:
    cell = OUT_ROOT / "cells" / f"{image}_P{p}_{family}"
    emit_one_cell(image=image, p=p, family=family, out_dir=cell, source_commit="synth_matrix")
    manifest = cell / "synthesis_manifest.json"
    ys = cell / "synth.ys"
    _write_ys(manifest, ys)
    log = cell / "yosys.log"
    subprocess.run(
        [yosys, "-l", "yosys.log", "-q", "-s", "synth.ys"],
        cwd=cell,
        check=True,
        env={**os.environ, "PYTHONPATH": str(ROOT)},
    )
    cells = _summarize(cell)
    meta = json.loads((cell / "cell_meta.json").read_text())
    lut_breakdown = analyze_cell_dir(
        cell, family=family, p=p, n_trits=int(meta["n_trits"])
    )
    dyn_rollup = _synth_dynready(cell=cell, family=family, p=p, yosys=yosys)
    return {
        "image": image,
        "p": p,
        "family": family,
        "cell_dir": str(cell.relative_to(ROOT)),
        "cells": cells,
        "rollup": _roll(cells),
        "dynamic_ready_rollup": dyn_rollup,
        "lut_breakdown": lut_breakdown,
        "label": "measured_eda",
    }


def main() -> int:
    yosys = _yosys_bin()
    OUT_ROOT.mkdir(parents=True, exist_ok=True)
    rows: list[dict] = []
    if RESULTS.is_file():
        rows = json.loads(RESULTS.read_text())
    done = {
        (r["image"], r["p"], r["family"])
        for r in rows
        if "lut_breakdown" in r
        and "rollup" in r
        and "dynamic_ready_rollup" in r
        and "error" not in r
    }
    # Backfill lut_breakdown on existing synth rows without re-synthesizing.
    for r in rows:
        if "lut_breakdown" in r or "error" in r or "cell_dir" not in r:
            continue
        cell = ROOT / r["cell_dir"]
        if not (cell / "cell_meta.json").is_file():
            continue
        meta = json.loads((cell / "cell_meta.json").read_text())
        try:
            r["lut_breakdown"] = analyze_cell_dir(
                cell, family=r["family"], p=int(r["p"]), n_trits=int(meta["n_trits"])
            )
        except FileNotFoundError:
            continue
    for image in IMAGES:
        for p in P_VALUES:
            for family in FAMILIES:
                key = (image, p, family)
                if key in done:
                    continue
                print(f"synth {key}", flush=True)
                try:
                    rows.append(run_one(image=image, p=p, family=family, yosys=yosys))
                except subprocess.CalledProcessError as exc:
                    rows.append(
                        {
                            "image": image,
                            "p": p,
                            "family": family,
                            "error": str(exc),
                            "label": "measured_eda",
                        }
                    )
                RESULTS.write_text(json.dumps(rows, indent=2) + "\n")
    # Topology check: same primitive rollups per (p, family) across images.
    for p in P_VALUES:
        for family in FAMILIES:
            a = next(r for r in rows if r["image"] == "t16" and r["p"] == p and r["family"] == family)
            b = next(r for r in rows if r["image"] == "pr16" and r["p"] == p and r["family"] == family)
            for metric in ("ramb_total", "distributed_ram", "LUT6_2", "LUT6"):
                if a["rollup"].get(metric) != b["rollup"].get(metric):
                    print(
                        f"WARN topology {family} P{p} {metric}: "
                        f"t16={a['rollup'].get(metric)} pr16={b['rollup'].get(metric)}",
                        file=sys.stderr,
                    )
    topo = {}
    for p in P_VALUES:
        topo.update(compare_init_s_topology(rows, p=p))
    summary_path = OUT_ROOT / "synth_topology_summary.json"
    summary_path.write_text(json.dumps(topo, indent=2) + "\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())