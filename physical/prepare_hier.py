"""Write a LibreLane config that puts mask-ROM macros on the die.

``slice`` is one 64x32 macro beside slice_ctrl (2,048 weights).
``proj`` is b0_gate: the 128x256 controller with its 16 macros
(32,768 weights), the same contract as proj_ctrl / proj3r.

The GDS paths are where gen_macro will write them. This script does not
run Magic, and it does not claim a layout.
"""

from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from ankhdjet.backend.abstracts import blackbox_lines, emit_macro_abstracts
from ankhdjet.backend.bundle import rtl_data_root
from ankhdjet.backend.grid_rtl import emit_grid

from model.arch import MACRO_COLS, MACRO_ROWS

RUNS = ROOT / "runs" / "hier"
BUNDLE = ROOT / "runs" / "tiny" / "bundle"


def _wmat_to_matrix(path: Path):
    import numpy as np

    rows = []
    for line in path.read_text().splitlines():
        line = line.strip()
        if not line:
            continue
        rows.append([{"+": 1, "-": -1, "0": 0}[c] for c in line])
    arr = np.asarray(rows, dtype=np.int8)
    if arr.shape != (MACRO_ROWS, MACRO_COLS):
        raise SystemExit(f"{path} is {arr.shape}, expected {(MACRO_ROWS, MACRO_COLS)}")
    return arr


def _stitch(layer: str):
    import numpy as np

    layer_dir = BUNDLE / layer
    if not layer_dir.is_dir():
        raise SystemExit(f"missing {layer_dir}; run make compile first")
    rows = sorted({int(p.name.split("_")[0][1:]) for p in layer_dir.glob("r*_c*.wmat")})
    cols = sorted({int(p.name.split("_")[1][1:].split(".")[0]) for p in layer_dir.glob("r*_c*.wmat")})
    blocks = [[_wmat_to_matrix(layer_dir / f"r{r}_c{c}.wmat") for c in cols] for r in rows]
    return np.block(blocks)


def _copy_controller(dst: Path) -> None:
    src = rtl_data_root() / "grid" / "cirom_grid_ctrl.sv"
    if not src.is_file():
        raise SystemExit(f"missing {src}")
    shutil.copyfile(src, dst / "cirom_grid_ctrl.sv")


def _lef_for(name: str, dst: Path) -> Path:
    emit_macro_abstracts(MACRO_ROWS, MACRO_COLS, dst, name=name, pdk="sky130")
    return dst / f"{name}.lef"


def _config(design: str, verilog: list[str], macros: dict, die: list[int]) -> dict:
    x1, y1 = die[2], die[3]
    return {
        "DESIGN_NAME": design,
        "VERILOG_FILES": verilog,
        "CLOCK_PORT": "clk",
        "CLOCK_PERIOD": 40.0,
        "PDK": "sky130A",
        "STD_CELL_LIBRARY": "sky130_fd_sc_hd",
        "VDD_NETS": ["VPWR"],
        "GND_NETS": ["VGND"],
        "VERILOG_POWER_DEFINE": "USE_POWER_PINS",
        "FP_SIZING": "absolute",
        "DIE_AREA": die,
        "CORE_AREA": [20, 20, x1 - 20, y1 - 20],
        "PL_TARGET_DENSITY_PCT": 20,
        "RT_MAX_LAYER": "met4",
        "PDN_MULTILAYER": True,
        "PDN_CORE_RING": True,
        "SYNTH_HIERARCHY_MODE": "flatten",
        "RUN_IRDROP_REPORT": False,
        "RUN_HEURISTIC_DIODE_INSERTION": True,
        "GRT_ALLOW_CONGESTION": True,
        "MAX_FANOUT_CONSTRAINT": 10,
        "DESIGN_REPAIR_MAX_SLEW_PCT": 20,
        "DESIGN_REPAIR_MAX_CAP_PCT": 20,
        "GRT_DESIGN_REPAIR_MAX_SLEW_PCT": 30,
        "GRT_DESIGN_REPAIR_MAX_CAP_PCT": 30,
        "RSZ_CORNERS": ["nom_tt_025C_1v80", "max_ss_100C_1v60"],
        "ERROR_ON_MAGIC_DRC": False,
        "ERROR_ON_KLAYOUT_DRC": False,
        "ERROR_ON_LVS_ERROR": False,
        "ERROR_ON_PDN_VIOLATIONS": False,
        "MACROS": macros,
    }


def prepare_slice() -> Path:
    design = RUNS / "slice"
    if design.exists():
        shutil.rmtree(design)
    design.mkdir(parents=True)
    _copy_controller(design)
    shutil.copyfile(ROOT / "physical" / "rtl" / "slice_ctrl.sv", design / "slice_ctrl.sv")
    name = "macro_array_pc_64x32_b0_down_r0_c0"
    macros_dir = design / "macros"
    macros_dir.mkdir()
    _lef_for(name, macros_dir)
    (design / "blackbox.sv").write_text("\n".join(blackbox_lines(name, MACRO_ROWS, MACRO_COLS)) + "\n")
    wl = ",\n".join(f"        .WL_{i}(wl[{i}])" for i in range(MACRO_ROWS))
    bl = ",\n".join(
        f"        .BLP_{i}(blp[{i}]), .BLN_{i}(bln[{i}])" for i in range(MACRO_COLS)
    )
    (design / "slice_hard.sv").write_text(f"""// One signed-off-size macro beside slice_ctrl. Generated.
`default_nettype none
module slice_hard (
    input  logic       clk,
    input  logic       rst_n,
    input  logic [7:0] ui,
    input  logic       act_wr,
    input  logic       start,
`ifdef USE_POWER_PINS
    inout  wire        VPWR,
    inout  wire        VGND,
`endif
    output logic [7:0] result,
    output logic       result_valid,
    output logic       busy,
    output logic       done
);
    wire [63:0] wl;
    wire        pre_n;
    wire [31:0] blp, bln;
    slice_ctrl u_ctrl (
        .clk(clk), .rst_n(rst_n), .ui(ui), .act_wr(act_wr), .start(start),
        .wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln),
        .result(result), .result_valid(result_valid), .busy(busy), .done(done)
    );
    {name} u_rom (
`ifdef USE_POWER_PINS
        .VPWR(VPWR), .VGND(VGND),
`endif
        .PRE_N(pre_n),
{wl},
{bl}
    );
endmodule
`default_nettype wire
""")
    wmat = BUNDLE / "b0_down" / "r0_c0.wmat"
    cfg = _config(
        "slice_hard",
        ["dir::slice_hard.sv", "dir::slice_ctrl.sv", "dir::cirom_grid_ctrl.sv", "dir::blackbox.sv"],
        {name: {
            "gds": [f"dir::macros/{name}.gds"],
            "lef": [f"dir::macros/{name}.lef"],
            "nl": ["dir::blackbox.sv"],
        }},
        [0, 0, 700, 700],
    )
    (design / "config.json").write_text(json.dumps(cfg, indent=2) + "\n")
    (design / "chunks.json").write_text(json.dumps({
        "target": "slice",
        "weights": MACRO_ROWS * MACRO_COLS,
        "chunks": [{"module": name, "wmat": str(wmat)}],
        "die_is": "starting floorplan, not a measured die",
    }, indent=2) + "\n")
    return design


def prepare_proj() -> Path:
    """b0_gate: 2x8 macros, the proj_ctrl shape, with the ROM instantiated."""
    design = RUNS / "proj"
    if design.exists():
        shutil.rmtree(design)
    design.mkdir(parents=True)
    _copy_controller(design)
    weights = _stitch("b0_gate")
    emitted = emit_grid(
        weights,
        design,
        layer_name="b0_gate",
        top_name="hier_gate",
        macro_rows=MACRO_ROWS,
        macro_cols=MACRO_COLS,
        act_w=8,
        acc_w=16,
        hardened_dir=design / "hard",
        afe_name="cirom_grid_afe",
    )
    # The generated top does not connect macro power pins. Use a power-aware top.
    chunks = list(emitted["chunk_modules"])
    macros_dir = design / "macros"
    macros_dir.mkdir()
    macros = {}
    for name in chunks:
        _lef_for(name, macros_dir)
        macros[name] = {
            "gds": [f"dir::macros/{name}.gds"],
            "lef": [f"dir::macros/{name}.lef"],
            "nl": ["dir::hard/blackboxes.sv"],
        }
    bb = ["// Per-chunk blackboxes for b0_gate.", ""]
    for name in chunks:
        bb += blackbox_lines(name, MACRO_ROWS, MACRO_COLS) + [""]
    (design / "hard" / "blackboxes.sv").write_text("\n".join(bb))
    (design / "hier_gate_pwr.sv").write_text("""// Power-aware top. The generated hier_gate.sv leaves VPWR unconnected.
`default_nettype none
module hier_gate_pwr (
    input  logic       clk,
    input  logic       rst_n,
    input  logic [7:0] ui,
    input  logic       act_wr,
    input  logic       start,
`ifdef USE_POWER_PINS
    inout  wire        VPWR,
    inout  wire        VGND,
`endif
    output logic [7:0] result,
    output logic       result_valid,
    output logic       busy,
    output logic       done
);
    localparam int GRID_R = 2, GRID_C = 8, MR = 64, MC = 32;
    wire [GRID_R*MR-1:0] wl;
    wire pre_n;
    wire [GRID_R*(GRID_C*MC)-1:0] blp, bln;
    cirom_grid_ctrl #(
        .GRID_R(GRID_R), .GRID_C(GRID_C), .MR(MR), .MC(MC),
        .ACT_W(8), .ACC_W(16)
    ) u_ctrl (
        .clk(clk), .rst_n(rst_n), .ui(ui), .act_wr(act_wr), .start(start),
        .wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln),
        .result(result), .result_valid(result_valid), .busy(busy), .done(done)
    );
    cirom_grid_afe #(
        .GRID_R(GRID_R), .GRID_C(GRID_C), .MR(MR), .MC(MC)
    ) u_afe (
`ifdef USE_POWER_PINS
        .VPWR(VPWR), .VGND(VGND),
`endif
        .wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln)
    );
endmodule
`default_nettype wire
""")
    verilog = [
        "dir::hier_gate_pwr.sv",
        "dir::cirom_grid_ctrl.sv",
        "dir::hard/cirom_grid_afe.sv",
        "dir::hard/blackboxes.sv",
    ]
    cfg = _config("hier_gate_pwr", verilog, macros, [0, 0, 1800, 1500])
    (design / "config.json").write_text(json.dumps(cfg, indent=2) + "\n")
    (design / "chunks.json").write_text(json.dumps({
        "target": "proj",
        "layer": "b0_gate",
        "weights": int(weights.size),
        "chunks": [
            {"module": name, "wmat": str(BUNDLE / "b0_gate" / f"r{i // 8}_c{i % 8}.wmat")}
            for i, name in enumerate(chunks)
        ],
        "die_is": "starting floorplan, not a measured die",
        "same_controller_contract_as": "physical/rtl/proj_ctrl.sv (GRID_R=2, GRID_C=8, ACT_W=8, ACC_W=16)",
    }, indent=2) + "\n")
    return design


def main() -> None:
    target = sys.argv[1] if len(sys.argv) > 1 else "slice"
    if target == "slice":
        path = prepare_slice()
    elif target == "proj":
        path = prepare_proj()
    else:
        raise SystemExit("target must be slice or proj (layer and full are not prepared; see hier_report.py)")
    print(f"wrote {path / 'config.json'}")


if __name__ == "__main__":
    main()
