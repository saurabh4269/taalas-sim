#!/usr/bin/env python3
"""Post-synthesis gate: explicit INIT leaves decode to the macro weights.hex slice."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from fpga.init_decode import assert_p_storage_netlist_matches_weights  # noqa: E402
from fpga.p_storage.emit import STYLE_INIT_P, STYLE_INIT_S, STYLE_LUT  # noqa: E402

MACRO_TRITS = 2048


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--style", required=True, choices=(STYLE_INIT_P, STYLE_INIT_S, STYLE_LUT))
    ap.add_argument("--netlist", type=Path, required=True)
    pilot7_hex = ROOT / "fpga" / "gen" / "p_storage" / "pilot7_trits.hex"
    default_hex = pilot7_hex if pilot7_hex.is_file() else ROOT / "fpga" / "gen" / "weights.hex"
    ap.add_argument("--weights-hex", type=Path, default=default_hex)
    ap.add_argument("--n-trits", type=int, default=MACRO_TRITS)
    ap.add_argument("--p", type=int, default=8)
    args = ap.parse_args()
    style = STYLE_INIT_P if args.style in (STYLE_INIT_P, STYLE_LUT) else STYLE_INIT_S
    result = assert_p_storage_netlist_matches_weights(
        netlist_json=args.netlist,
        weights_hex=args.weights_hex,
        n_trits=args.n_trits,
        storage_style=style,
        read_parallelism_p=args.p,
    )
    print(
        f"INIT gate ok: {result['lut_cells']} leaves, "
        f"digest {result['decoded_digest'][:16]}… ({args.netlist})"
    )


if __name__ == "__main__":
    main()