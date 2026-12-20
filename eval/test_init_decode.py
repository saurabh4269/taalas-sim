#!/usr/bin/env python3
"""INIT decode digest matches manifest and weight_rom_lut.sv."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from fpga.init_decode import (  # noqa: E402
    assert_decoded_matches_intended,
    inits_from_nextpnr_json,
    intended_weights_digest,
)


def main() -> None:
    gen_lut = ROOT / "fpga" / "gen" / "weight_rom_lut.sv"
    if gen_lut.is_file():
        intended = intended_weights_digest()
        assert_decoded_matches_intended(lut_sv=gen_lut, intended=intended)
        print("init_decode lut sv ok", intended[:16])
    else:
        print("skip init_decode lut sv (no fpga/gen/weight_rom_lut.sv)")

    # A synthesized chip.json also contains core LUT6 cells. The INIT
    # gate must count only wmacro_* LUT6_2 INIT values.
    import json
    import tempfile
    rom_init = "0000000100100011010001010110011110001001101010111100110111101111"
    core_init = "64'hfedcba9876543210"
    doc = {
        "modules": {
            "chip_core": {
                "cells": {
                    "c0": {"type": "LUT6", "parameters": {"INIT": core_init}},
                }
            },
            "wmacro_000": {
                "cells": {
                    "u00": {"type": "LUT6_2", "parameters": {"INIT": rom_init}},
                }
            },
        }
    }
    with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as f:
        json.dump(doc, f)
        path = Path(f.name)
    try:
        inits = inits_from_nextpnr_json(path)
    finally:
        path.unlink(missing_ok=True)
    assert inits == [0x0123456789ABCDEF], [hex(i) for i in inits]
    print("init_decode json ignores core LUT6")

    flat_doc = {
        "modules": {
            "chip_top_nexys_video": {
                "cells": {
                    "u_core.u_w.u_001.u05": {
                        "type": "LUT6_2",
                        "parameters": {"INIT": "64'h5555555555555555"},
                    },
                    "u_core.u_w.u_000.u03": {
                        "type": "LUT6_2",
                        "parameters": {"INIT": rom_init},
                    },
                    "logic_lut": {
                        "type": "LUT6",
                        "parameters": {"INIT": core_init},
                    },
                }
            }
        }
    }
    with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as f:
        json.dump(flat_doc, f)
        flat_path = Path(f.name)
    try:
        flat_inits = inits_from_nextpnr_json(flat_path)
    finally:
        flat_path.unlink(missing_ok=True)
    assert flat_inits == [0x0123456789ABCDEF, 0x5555555555555555], [hex(i) for i in flat_inits]
    print("init_decode json flattened paths ok")


if __name__ == "__main__":
    main()