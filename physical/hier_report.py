"""ROM abutment arithmetic from files this repository already measured.

This is not a place-and-route of the whole model. Every value is labelled
measured, abstract, or extrapolated. The abstract is Ankhdjet's template
LEF for the signed-off 64x32 macro (the mask is not in the LEF). Adding
the proj3r die to that abutment is refused: proj3r's ROM area is zero.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from model.arch import MACRO_COLS, MACRO_ROWS, N_LAYERS, PROJECTIONS, ternary_weight_count


def _load(path: Path) -> dict:
    return json.loads(path.read_text())


def macro_footprint() -> dict:
    """Width and height of the 64x32 contract, from the pinned Ankhdjet pack.

    Asked in a subprocess so this process can keep the system matplotlib
    and the venv's numpy apart.
    """
    import subprocess

    py = ROOT / ".venv" / "bin" / "python"
    exe = str(py if py.is_file() else sys.executable)
    code = (
        "from ankhdjet.backend.abstracts import _geometry\n"
        "from ankhdjet.pdks import abstract_pack\n"
        "pack, _meta = abstract_pack('sky130')\n"
        f"g = _geometry({MACRO_ROWS}, {MACRO_COLS}, pack)\n"
        "print(g['width'], g['height'])\n"
    )
    out = subprocess.check_output([exe, "-c", code], text=True).split()
    width, height = float(out[0]), float(out[1])
    return {
        "label": "abstract",
        "source": "ankhdjet sky130 abstract pack (template LEF, not a GDS extraction of this checkpoint)",
        "rows": MACRO_ROWS,
        "cols": MACRO_COLS,
        "weights": MACRO_ROWS * MACRO_COLS,
        "width_um": width,
        "height_um": height,
        "area_um2": width * height,
    }


def _measured_block(path: Path, weights_on_die: int) -> dict:
    doc = _load(path)
    area = doc.get("area") or {}
    metrics = doc.get("metrics") or {}
    die = area.get("design__die__area", metrics.get("design__die__area"))
    macros = area.get("design__instance__area__macros", 0)
    power = None
    if "power" in doc and isinstance(doc["power"], dict):
        power = doc["power"].get("power__total")
    if power is None:
        power = metrics.get("power__total")
    timing = doc.get("timing") if isinstance(doc.get("timing"), dict) else {}
    return {
        "label": "measured",
        "source": str(path.relative_to(ROOT)),
        "die_um2": die,
        "die_mm2": None if not isinstance(die, (int, float)) else die / 1e6,
        "macro_area_um2": macros,
        "weights_on_die": weights_on_die,
        "power_w": power,
        "clock_period_ns": doc.get("clock_period_ns"),
        "setup_slack_ns": timing.get("timing__setup__ws__worst", metrics.get("timing__setup__ws")),
        "fmax_mhz_slack_implied": doc.get("fmax_mhz_slack_implied"),
        "drc_lvs": doc.get("manufacturability"),
    }


def build(root: Path | None = None) -> dict:
    root = root or ROOT
    weights = ternary_weight_count()
    per_macro = MACRO_ROWS * MACRO_COLS
    if weights % per_macro != 0:
        raise SystemExit(f"{weights} weights do not divide into {per_macro}-weight macros")
    n_macros = weights // per_macro
    per_layer = sum(n * m for _, _, n, m in PROJECTIONS)
    if per_layer % per_macro != 0:
        raise SystemExit("a layer does not tile into macros")
    macros_per_layer = per_layer // per_macro
    foot = macro_footprint()
    tile = _measured_block(root / "results" / "physical_tile.json", per_macro)
    proj = _measured_block(root / "results" / "physical_proj_proj3r.json", 0)
    if proj["macro_area_um2"] not in (0, 0.0):
        raise SystemExit("proj3r reports macro area; the ROM-off-die assumption is false")

    def abut(n: int) -> dict:
        area = n * foot["area_um2"]
        return {
            "label": "extrapolated",
            "macros": n,
            "weights": n * per_macro,
            "area_um2": area,
            "area_mm2": area / 1e6,
            "channel_um": 0,
            "weights_per_mm2": (n * per_macro) / (area / 1e6),
        }

    one = abut(1)
    # The one-macro abutment is the LEF rectangle itself, so it matches the abstract exactly.
    if abs(one["area_um2"] - foot["area_um2"]) > 1e-6:
        raise SystemExit("one-macro abutment does not match the LEF area")

    tile_mm2 = tile["die_mm2"]
    tile_density = None
    if isinstance(tile_mm2, float) and tile_mm2 > 0:
        tile_density = per_macro / tile_mm2

    return {
        "full_model_place_and_route": "not run",
        "why_not": (
            "proj_ctrl alone is 137,107 standard cells and peaked at 12.3 GB "
            "with the ROM off the die (docs/asic-flow.md, proj1). "
            "A 4-layer chip is 28 of those controllers before the ROM arrays. "
            "That netlist is not placed here. The prepared run is one projection "
            "(b0_gate, 16 macros) on the box, or one macro beside slice_ctrl "
            "where memory is smaller. See physical/run_hier_box.sh."
        ),
        "do_not_add_proj3r_die_to_rom": True,
        "do_not_add_reason": (
            "proj3r design__instance__area__macros is 0. Its 1.69 mm^2 die is the "
            "controller and the whitespace that closed timing. The ROM abutment is "
            "a separate rectangle. Adding the two is not a floorplan."
        ),
        "weights": weights,
        "macros": n_macros,
        "layers": N_LAYERS,
        "macros_per_layer": macros_per_layer,
        "macro": foot,
        "tile": {
            **tile,
            "weights_per_mm2": tile_density,
            "note": "The tile die includes the 4-bit MAC and the TinyTapeout frame. It is not the LEF outline.",
        },
        "proj3r": {
            **proj,
            "note": "ROM bitlines are ports. Power and timing are the controller, not a chip with weights.",
        },
        "rom_abutment": {
            "label": "extrapolated",
            "method": "N times the template LEF area, zero channel, zero halo. Validated at N=1 against the LEF rectangle.",
            "one_macro": one,
            "one_gate_projection_16": abut(16),
            "one_layer": abut(macros_per_layer),
            "full_model": abut(n_macros),
        },
    }


def write_floorplan(report: dict, path: Path) -> None:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from matplotlib.patches import Rectangle

    foot = report["macro"]
    w, h = foot["width_um"], foot["height_um"]
    fig, axes = plt.subplots(1, 2, figsize=(8.2, 3.6))
    panels = (
        (axes[0], 2, 8, "One gate projection, 16 macros"),
        (axes[1], 8, 10, "80 macros, packed 8x10"),
    )
    for ax, rows, cols, title in panels:
        for r in range(rows):
            for c in range(cols):
                ax.add_patch(Rectangle((c * w, r * h), w, h, fill=False, linewidth=0.4))
        ax.set_xlim(0, cols * w)
        ax.set_ylim(0, rows * h)
        ax.set_aspect("equal")
        ax.set_title(title, fontsize=9)
        ax.set_xlabel("um")
        ax.set_ylabel("um")
    fig.suptitle("LEF abutment, zero channel. Not a routed layout.", fontsize=10)
    fig.tight_layout()
    path.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(path)
    plt.close(fig)


def main() -> None:
    report = build()
    out = ROOT / "results" / "hier_extrapolation.json"
    out.write_text(json.dumps(report, indent=2) + "\n")
    pdf = ROOT / "results" / "hier_floorplan.pdf"
    try:
        write_floorplan(report, pdf)
    except ImportError:
        raise SystemExit(
            f"wrote {out}\nmatplotlib is not installed for {sys.executable}. "
            "The floorplan is `python3 physical/hier_report.py` (system python)."
        )
    full = report["rom_abutment"]["full_model"]
    print(
        f"full-model P&R: {report['full_model_place_and_route']}; "
        f"ROM abutment {full['area_mm2']:.4f} mm^2 "
        f"({full['weights_per_mm2']:.0f} weights/mm^2, extrapolated, zero channel)"
    )
    print(f"wrote {out}")
    print(f"wrote {pdf}")


if __name__ == "__main__":
    main()
