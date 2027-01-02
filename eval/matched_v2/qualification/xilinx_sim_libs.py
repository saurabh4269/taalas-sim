"""Xilinx primitive simulation libraries for mapped-netlist Verilator cosim."""

from __future__ import annotations

import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]

# Documented models (Yosys / Project Xray distribution).
BRAM_SIM_MODEL_DOC = (
    "Post-synth BRAM cosim: `cells_sim.v` RAMB36E1 is a timing shell only (no read "
    "behavior in Verilator). INIT is audited vs golden `weight_words.hex` "
    "(`bram_init_audit.json`); storage `matched_storage_bram_p` is replaced in "
    "`synth_cosim.v` with registered `$readmemh(bram_sim_words.hex)` where that "
    "hex comes from mapped INIT via fabric-layout decode (DUT), oracle TB still "
    "uses golden `weight_words.hex`. Other families: dist-RAM models from "
    "`xilinx/cells_sim.v`."
)


def resolve_xilinx_cells() -> tuple[Path, Path | None]:
    """Return (cells_sim.v, cells_xtra.v or None)."""
    script = ROOT / "fpga" / "yosys" / "xilinx_libs.sh"
    proc = subprocess.run(
        [
            "bash",
            "-lc",
            f"set -eu; . {script}; printf '%s\\n' \"$CELLS_SIM\"; printf '%s\\n' \"${{CELLS_XTRA:-}}\"",
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    lines = [ln.strip() for ln in proc.stdout.splitlines() if ln.strip()]
    if lines and Path(lines[0]).is_file():
        cells_sim = Path(lines[0])
        xtra = Path(lines[1]) if len(lines) > 1 and lines[1] and Path(lines[1]).is_file() else None
        return cells_sim, xtra
    fallback = Path("/usr/share/yosys/xilinx/cells_sim.v")
    xtra_fb = Path("/usr/share/yosys/xilinx/cells_xtra.v")
    if not fallback.is_file():
        raise FileNotFoundError("xilinx cells_sim.v not found (install yosys)")
    return fallback, xtra_fb if xtra_fb.is_file() else None