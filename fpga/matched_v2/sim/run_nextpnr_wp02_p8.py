#!/usr/bin/env python3
"""Route T16 P8 matched_v2 OOC cells (nextpnr_timed), dynamic-ready tops, seed 7."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.generator.emit_cell import emit_one_cell  # noqa: E402
from fpga.matched_v2.sim.run_synth_matrix import (  # noqa: E402
    FAMILIES,
    GEN,
    _write_ys,
    _yosys_bin,
)

OUT_ROOT = ROOT / "results" / "matched_v2" / "nextpnr"
IMAGE = "t16"
P = 8
SEED = 7
CLK_NS = 10.0
FREQ_MHZ = 1000.0 / CLK_NS
XDC_TEMPLATE = ROOT / "fpga" / "constraints" / "p_storage_ooc.xdc"


def _chipdb() -> str | None:
    for var in ("CHIPDB", "NEXTPNR_CHIPDB"):
        v = os.environ.get(var)
        if v and Path(v).is_file():
            return v
    cand = Path("/home/ubuntu/taalas-ws/chipdb-xc7a200t/xc7a200tsbg484-1.bin")
    if cand.is_file():
        return str(cand)
    return shutil.which("nextpnr-xilinx") and None


def _route_one(*, family: str, yosys: str, chipdb: str) -> dict:
    tag = f"{IMAGE}_P{P}_{family}"
    cell = ROOT / "runs" / "matched_v2" / "nextpnr" / tag
    emit_one_cell(image=IMAGE, p=P, family=family, out_dir=cell, source_commit="wp02_nextpnr")
    manifest = json.loads((cell / "synthesis_manifest.json").read_text())
    dyn_top = manifest.get("ooc_dynready_top_module", f"matched_v2_{family}_P{P}_dynready")
    ys = cell / "synth.ys"
    _write_ys(cell / "synthesis_manifest.json", ys, top_module=dyn_top)
    subprocess.run(
        [yosys, "-l", str(cell / "yosys.log"), "-q", "-s", "synth.ys"],
        cwd=cell,
        check=True,
        env={**os.environ, "PYTHONPATH": str(ROOT)},
    )
    xdc = cell / "ooc.xdc"
    xdc.write_text(XDC_TEMPLATE.read_text())
    log = cell / "nextpnr.log"
    cmd = [
        "nextpnr-xilinx",
        "--xdc",
        str(xdc),
        "--freq",
        str(FREQ_MHZ),
        "--timing-allow-fail",
        "--placer",
        "static",
        "--router",
        "router2",
        "--seed",
        str(SEED),
        "--chipdb",
        chipdb,
        "--json",
        str(cell / "netlist.json"),
        "--write",
        str(cell / "routed.json"),
        "--fasm",
        str(cell / "routed.fasm"),
    ]
    proc = subprocess.run(cmd, cwd=cell, capture_output=True, text=True)
    log.write_text(proc.stdout + proc.stderr)
    over = None
    if (cell / "routed.json").is_file():
        routed = json.loads((cell / "routed.json").read_text())
        over = routed.get("overutilized")
    timing_met = "timing met" in (proc.stdout + proc.stderr).lower()
    fmax = None
    for line in (proc.stdout + proc.stderr).splitlines():
        if "Max frequency" in line or "max frequency" in line:
            parts = line.split(":")
            if len(parts) > 1:
                try:
                    fmax = float(parts[-1].strip().split()[0].replace("MHz", ""))
                except ValueError:
                    pass
    return {
        "image": IMAGE,
        "p": P,
        "family": family,
        "seed": SEED,
        "top": dyn_top,
        "nextpnr_exit": proc.returncode,
        "wire_overuse": over,
        "timing_met": timing_met,
        "fmax_mhz": fmax,
        "cell_dir": str(cell.relative_to(ROOT)),
        "label": "nextpnr_timed",
    }


def main() -> int:
    yosys = _yosys_bin()
    chipdb = _chipdb()
    if not chipdb:
        raise SystemExit("nextpnr: set CHIPDB to xc7a200tsbg484-1.bin (source openxc7-cloud.sh)")
    if not shutil.which("nextpnr-xilinx"):
        raise SystemExit("nextpnr-xilinx not on PATH")
    OUT_ROOT.mkdir(parents=True, exist_ok=True)
    rows = []
    for family in FAMILIES:
        print(f"nextpnr {IMAGE} P{P} {family} seed={SEED}", flush=True)
        rows.append(_route_one(family=family, yosys=yosys, chipdb=chipdb))
    out = OUT_ROOT / f"wp02_t16_P{P}_seed{SEED}.json"
    out.write_text(json.dumps(rows, indent=2) + "\n")
    bad = [r for r in rows if r["nextpnr_exit"] != 0 or r.get("wire_overuse")]
    print(json.dumps({"out": str(out), "families": len(rows), "failures": len(bad)}))
    return 1 if bad else 0


if __name__ == "__main__":
    raise SystemExit(main())