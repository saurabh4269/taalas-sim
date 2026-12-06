"""The ROM abutment is arithmetic on measured files, not a placed chip."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from physical.hier_report import build


def main() -> None:
    report = build(ROOT)
    assert report["full_model_place_and_route"] == "not run"
    assert report["do_not_add_proj3r_die_to_rom"] is True
    assert report["weights"] == 655_360
    assert report["macros"] == 320
    assert report["macros_per_layer"] == 80
    foot = report["macro"]
    assert foot["label"] == "abstract"
    assert foot["weights"] == 2048
    assert abs(foot["width_um"] - 54.6) < 1e-6
    assert abs(foot["height_um"] - 97.9) < 1e-6
    assert abs(foot["area_um2"] - 54.6 * 97.9) < 1e-6
    full = report["rom_abutment"]["full_model"]
    assert full["label"] == "extrapolated"
    assert full["macros"] == 320
    assert full["weights"] == 655_360
    assert abs(full["area_um2"] - 320 * foot["area_um2"]) < 1e-3
    assert full["channel_um"] == 0
    gate = report["rom_abutment"]["one_gate_projection_16"]
    assert gate["macros"] == 16
    assert gate["weights"] == 32_768
    layer = report["rom_abutment"]["one_layer"]
    assert layer["macros"] == 80
    tile = report["tile"]
    assert tile["label"] == "measured"
    assert tile["weights_on_die"] == 2048
    assert abs(tile["die_um2"] - 36347.4) < 1e-6
    assert tile["weights_per_mm2"] > report["rom_abutment"]["one_macro"]["weights_per_mm2"] * 0
    # The tile is the MAC plus the frame, so it is less dense than the LEF rectangle.
    assert tile["weights_per_mm2"] < report["rom_abutment"]["one_macro"]["weights_per_mm2"]
    proj = report["proj3r"]
    assert proj["label"] == "measured"
    assert proj["weights_on_die"] == 0
    assert proj["macro_area_um2"] == 0
    assert abs(proj["die_um2"] - 1_690_000) < 1e-6
    print("hier report checks passed")


if __name__ == "__main__":
    main()
