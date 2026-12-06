#!/usr/bin/env python3
from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from fpga.lut_trit import decode_lut, lut6_pair  # noqa: E402  # lint helper


def test_roundtrip() -> None:
    for group in ([0] * 32, ([1, 2, 0] * 10) + [0, 0]):
        init = lut6_pair(group)
        assert decode_lut(init) == group


def test_known_plus_one() -> None:
    group = [1] + [0] * 31
    assert decode_lut(lut6_pair(group)) == group


def main() -> None:
    test_roundtrip()
    test_known_plus_one()
    print("test_lut_trit ok")


if __name__ == "__main__":
    main()