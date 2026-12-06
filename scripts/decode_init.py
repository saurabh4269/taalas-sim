#!/usr/bin/env python3
"""Decode LUT INIT from a netlist JSON or weight_rom_lut.sv and print the weight digest.

Box use (see docs/status.md):
  python3 scripts/decode_init.py --json runs/fpga/full/chip.json
  python3 scripts/decode_init.py --lut fpga/gen/weight_rom_lut.sv --check

Exit 0 when decoded digest matches fpga/test_vectors/manifest.json weights_hex_sha256.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from fpga.init_decode import (  # noqa: E402
    assert_decoded_matches_intended,
    decode_digest_from_json,
    decode_digest_from_lut_sv,
    intended_weights_digest,
)


def main() -> None:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--json", type=Path, help="nextpnr / Yosys write_json netlist")
    p.add_argument("--lut", type=Path, help="fpga/gen/weight_rom_lut.sv")
    p.add_argument("--intended", type=str, default=None, help="override weights_hex_sha256")
    p.add_argument("--check", action="store_true", help="exit 1 on mismatch")
    args = p.parse_args()
    intended = args.intended or intended_weights_digest()
    if args.json:
        got, n = decode_digest_from_json(args.json)
        source = str(args.json)
    elif args.lut:
        got, n = decode_digest_from_lut_sv(args.lut)
        source = str(args.lut)
    else:
        p.error("need --json or --lut")

    doc = {
        "source": source,
        "lut_cells": n,
        "decoded_weights_hex_sha256": got,
        "intended_weights_hex_sha256": intended,
        "match": got == intended,
    }
    print(json.dumps(doc, indent=2))
    if args.check and not doc["match"]:
        raise SystemExit(1)
    if not args.check:
        assert_decoded_matches_intended(
            lut_sv=args.lut,
            netlist_json=args.json,
            intended=intended,
        )


if __name__ == "__main__":
    main()