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
    lut = ROOT / "fpga" / "gen" / "weight_rom_lut.sv"
    if not lut.is_file():
        print("skip init_decode (no weight_rom_lut.sv)")
        return
    intended = intended_weights_digest()
    assert_decoded_matches_intended(lut_sv=lut, intended=intended)
    print("init_decode lut sv ok", intended[:16])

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


if __name__ == "__main__":
    main()