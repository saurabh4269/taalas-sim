"""Stage LibreLane configs under runs/physical.

The slice is a stdcell place-and-route of ``slice_ctrl`` (the 8-bit
grid controller, ROM excluded). The tile is Ankhdjet's tt_digital
floorplan with the macro name rewritten to the chunk this repo programs.
Unknown LibreLane keys are dropped when the package can be imported.
``USE_POWER_PINS`` is never a config key; the RTL ifdef is the default
of ``VERILOG_POWER_DEFINE``.
"""

from __future__ import annotations

import json
import os
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SLICE_SRC = ROOT / "physical" / "rtl" / "slice_ctrl.sv"
PROJ_SRC = ROOT / "physical" / "rtl" / "proj_ctrl.sv"
RUNS = ROOT / "runs" / "physical"


def _known_keys() -> set[str] | None:
    try:
        import librelane  # noqa: F401
        from librelane.config.variable import Variable
        from librelane.flows.classic import Classic  # noqa: F401
    except Exception as exc:
        print(f"librelane is not importable ({exc}); keeping the written keys", flush=True)
        return None
    names = set(Variable.known_variable_names)
    if not names:
        print("librelane imported but registered no variables", flush=True)
        return None
    return names


def _filter(cfg: dict, known: set[str] | None) -> dict:
    cfg = dict(cfg)
    cfg.pop("USE_POWER_PINS", None)
    if known is None:
        return cfg
    dropped = sorted(k for k in cfg if k not in known)
    for key in dropped:
        cfg.pop(key)
    if dropped:
        print("dropped unknown config keys:", ", ".join(dropped), flush=True)
    return cfg


def _copy_controller(dst_dir: Path, ankhdjet: Path | None) -> None:
    dst_dir.mkdir(parents=True, exist_ok=True)
    candidates = []
    if ankhdjet is not None:
        candidates.append(ankhdjet / "rtl" / "grid" / "cirom_grid_ctrl.sv")
        candidates.append(ankhdjet / "rtl" / "tt_digital" / "cirom_dig_ctrl.sv")
    grid = next((p for p in candidates if p.name == "cirom_grid_ctrl.sv" and p.is_file()), None)
    if grid is None:
        from ankhdjet.backend.bundle import rtl_data_root
        grid = rtl_data_root() / "grid" / "cirom_grid_ctrl.sv"
    shutil.copyfile(grid, dst_dir / "cirom_grid_ctrl.sv")


def prepare_slice(known: set[str] | None, ankhdjet: Path | None) -> Path:
    design = RUNS / "slice"
    if design.exists():
        shutil.rmtree(design)
    design.mkdir(parents=True)
    _copy_controller(design, ankhdjet)
    shutil.copyfile(SLICE_SRC, design / "slice_ctrl.sv")
    cfg = {
        "DESIGN_NAME": "slice_ctrl",
        "VERILOG_FILES": ["dir::slice_ctrl.sv", "dir::cirom_grid_ctrl.sv"],
        "CLOCK_PORT": "clk",
        "CLOCK_PERIOD": 25.0,
        "PDK": "sky130A",
        "STD_CELL_LIBRARY": "sky130_fd_sc_hd",
        "VDD_NETS": ["VPWR"],
        "GND_NETS": ["VGND"],
        "VERILOG_POWER_DEFINE": "USE_POWER_PINS",
        "FP_SIZING": "absolute",
        "DIE_AREA": [0, 0, 500, 500],
        "CORE_AREA": [20, 20, 480, 480],
        "PL_TARGET_DENSITY_PCT": 20,
        "RT_MAX_LAYER": "met4",
        "PDN_MULTILAYER": True,
        "PDN_CORE_RING": True,
        "SYNTH_HIERARCHY_MODE": "flatten",
        "RUN_IRDROP_REPORT": False,
        "RUN_HEURISTIC_DIODE_INSERTION": True,
        "STA_THREADS": 4,
        "DRT_THREADS": 4,
        "KLAYOUT_DRC_THREADS": 4,
        "GRT_ALLOW_CONGESTION": False,
        "ERROR_ON_MAGIC_DRC": False,
        "ERROR_ON_KLAYOUT_DRC": False,
        "ERROR_ON_LVS_ERROR": False,
        "ERROR_ON_PDN_VIOLATIONS": False,
    }
    (design / "config.json").write_text(json.dumps(_filter(cfg, known), indent=2) + "\n")
    return design


def prepare_proj(known: set[str] | None, ankhdjet: Path | None) -> Path:
    design = RUNS / "proj"
    if design.exists():
        shutil.rmtree(design)
    design.mkdir(parents=True)
    _copy_controller(design, ankhdjet)
    shutil.copyfile(PROJ_SRC, design / "proj_ctrl.sv")
    cfg = json.loads((RUNS / "slice" / "config.json").read_text())
    cfg["DESIGN_NAME"] = "proj_ctrl"
    cfg["VERILOG_FILES"] = ["dir::proj_ctrl.sv", "dir::cirom_grid_ctrl.sv"]
    cfg["CLOCK_PERIOD"] = 40.0
    cfg["DIE_AREA"] = [0, 0, 1300, 1300]
    cfg["CORE_AREA"] = [20, 20, 1280, 1280]
    cfg["PL_TARGET_DENSITY_PCT"] = 14
    cfg["GRT_ALLOW_CONGESTION"] = True
    cfg["MAX_FANOUT_CONSTRAINT"] = 10
    cfg["DESIGN_REPAIR_MAX_SLEW_PCT"] = 20
    cfg["DESIGN_REPAIR_MAX_CAP_PCT"] = 20
    cfg["GRT_DESIGN_REPAIR_MAX_SLEW_PCT"] = 30
    cfg["GRT_DESIGN_REPAIR_MAX_CAP_PCT"] = 30
    cfg["RSZ_CORNERS"] = [
        "nom_tt_025C_1v80",
        "max_ss_100C_1v60",
        "nom_ss_100C_1v60",
        "min_ss_100C_1v60",
    ]
    cfg["RUN_POST_GPL_DESIGN_REPAIR"] = True
    cfg["RUN_POST_CTS_RESIZER_TIMING"] = True
    cfg["RUN_POST_GRT_DESIGN_REPAIR"] = True
    cfg["RUN_POST_GRT_RESIZER_TIMING"] = True
    cfg["PL_RESIZER_SETUP_SLACK_MARGIN"] = 0.2
    cfg["GRT_RESIZER_SETUP_SLACK_MARGIN"] = 0.1
    (design / "config.json").write_text(json.dumps(_filter(cfg, known), indent=2) + "\n")
    return design


def prepare_tile(known: set[str] | None, ankhdjet: Path) -> Path:
    src = ankhdjet / "librelane" / "tt_digital"
    design = RUNS / "tile"
    if design.exists():
        shutil.rmtree(design)
    design.mkdir(parents=True)
    for name in ("pdn_cfg.tcl", "pdn_patch.tcl", "tt_digital_1x2.def",
                 "macro_tile.cfg", "no_synth_keep1.cells"):
        shutil.copyfile(src / name, design / name)
    ctrl = ankhdjet / "rtl" / "tt_digital" / "cirom_dig_ctrl.sv"
    if not ctrl.is_file():
        raise SystemExit(f"missing {ctrl}")
    shutil.copyfile(ctrl, design / "cirom_dig_ctrl.sv")
    macro = "macro_array_pc_64x32_tinychunk"
    abstract = ankhdjet / "macro" / "sky130" / "abstracts"
    gds = ankhdjet / "cell" / "sky130" / "macro" / "build" / f"{macro}.gds"
    cfg = json.loads((src / "config_tile.json").read_text())
    cfg["DESIGN_NAME"] = "tiny_cirom_tile"
    cfg["VERILOG_FILES"] = [
        "dir::src/tiny_cirom_tile.sv",
        "dir::src/cirom_dig_afe_bind.sv",
        "dir::cirom_dig_ctrl.sv",
    ]
    cfg.pop("USE_POWER_PINS", None)
    cfg["VERILOG_POWER_DEFINE"] = "USE_POWER_PINS"
    cfg["IGNORE_DISCONNECTED_MODULES"] = ["tiny_cirom_tile"]
    cfg["ERROR_ON_PDN_VIOLATIONS"] = False
    cfg["MACROS"] = {
        macro: {
            "gds": [f"dir::macros/{macro}.gds"],
            "lef": [f"dir::macros/{macro}.lef"],
            "lib": {"*": [f"dir::macros/{macro}.lib"]},
            "nl": [f"dir::macros/{macro}.bb.v"],
        }
    }
    cfg["EXTRA_SPICE_MODELS"] = [f"dir::macros/{macro}.lvs.spice"]
    (design / "config.json").write_text(json.dumps(_filter(cfg, known), indent=2) + "\n")
    (design / "macro_sources.json").write_text(json.dumps({
        "macro": macro,
        "gds": str(gds),
        "abstract_dir": str(abstract),
        "note": "linked after gen_macro.sh writes them",
    }, indent=2) + "\n")
    return design


def main() -> None:
    ank = os.environ.get("ANKHDJET_ROOT", "")
    ankhdjet = Path(ank).resolve() if ank else None
    if ankhdjet is not None and not ankhdjet.is_dir():
        raise SystemExit(f"ANKHDJET_ROOT is not a directory: {ankhdjet}")
    known = _known_keys()
    slice_dir = prepare_slice(known, ankhdjet)
    proj_dir = prepare_proj(known, ankhdjet)
    print(f"slice config {slice_dir / 'config.json'}")
    print(f"proj config {proj_dir / 'config.json'}")
    if ankhdjet is not None and (ankhdjet / "librelane" / "tt_digital" / "config_tile.json").is_file():
        tile = prepare_tile(known, ankhdjet)
        print(f"tile config {tile / 'config.json'}")
    else:
        print("tile config skipped: Ankhdjet checkout not available")


if __name__ == "__main__":
    main()
