#!/usr/bin/env python3
"""INIT decode digest matches manifest and weight_rom_lut.sv."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from fpga.init_decode import assert_decoded_matches_intended, intended_weights_digest  # noqa: E402


def main() -> None:
    lut = ROOT / "fpga" / "gen" / "weight_rom_lut.sv"
    if not lut.is_file():
        print("skip init_decode (no weight_rom_lut.sv)")
        return
    intended = intended_weights_digest()
    assert_decoded_matches_intended(lut_sv=lut, intended=intended)
    print("init_decode lut sv ok", intended[:16])


if __name__ == "__main__":
    main()