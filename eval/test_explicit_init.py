#!/usr/bin/env python3
"""Simulated regressions for S0 INIT-P, INIT-S and LOGIC emitters (Brief D / W05)."""

from __future__ import annotations

import random
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.lut_trit import decode_lut  # noqa: E402
from fpga.p_storage.explicit_init import (  # noqa: E402
    expected_init_p_leaves,
    expected_init_s_leaves,
    init_p_leaf_init,
    init_s_plane_init,
    word_depth,
)
from fpga.p_storage.layout import (  # noqa: E402
    PRIMARY_P_VALUES,
    build_bank_layout,
    coeffs_from_packed_words,
    pack_words,
    trit_at_word,
)
from fpga.p_storage import emit  # noqa: E402


def _random_trits(n: int, seed: int) -> list[int]:
    rng = random.Random(seed)
    return [rng.randint(0, 2) for _ in range(n)]


def test_init_p_leaf_from_packed_words_roundtrip():
    """Encoder must expand OP packed words before init_p_leaf_init (L-184)."""
    p = 8
    n = 2048
    flat = _random_trits(n, 0x1A2)
    words = pack_words(flat, p)
    coeffs = coeffs_from_packed_words(words, p, n)
    assert coeffs[:n] == flat[:n]
    lane, group = 3, 5
    assert init_p_leaf_init(coeffs, p, n, lane, group) == init_p_leaf_init(flat, p, n, lane, group)


def test_leaf_counts_n2048_table():
    """Projected leaf populations for N=2048 (S0 Table §5.3)."""
    n = 2048
    for p in PRIMARY_P_VALUES:
        dw = word_depth(n, p)
        lp = expected_init_p_leaves(p, dw)
        ls = expected_init_s_leaves(p, dw)
        # Table values are pre-padding; macro image length is divisible by all P.
        if p == 1:
            assert lp == 64 and ls == 64
        elif p == 64:
            assert lp == 64 and ls == 128
        elif p == 128:
            assert lp == 128 and ls == 256
        else:
            assert lp == 64 and ls == 64, f"P={p} lp={lp} ls={ls}"


def test_exhaustive_32k_legal_words():
    """Exhaustive legal aligned word reads through 32,768 coefficients (simulated)."""
    n = 32768
    p_list = (1, 2, 4, 8, 16, 32, 64, 128)
    coeffs = _random_trits(n, 0xD05)
    for p in p_list:
        dw = word_depth(n, p)
        for w in range(dw):
            for lane in range(p):
                idx = w * p + lane
                exp = coeffs[idx] if idx < n else 0
                for g in range((dw + 31) // 32):
                    if (g * 32) <= w < (g + 1) * 32:
                        init = init_p_leaf_init(coeffs, p, n, lane, g)
                        local = w - g * 32
                        got = decode_lut(init)[local]
                        assert got == exp, f"P={p} w={w} lane={lane}"


def test_init_s_planes_match_packed_bits():
    n = 2048
    p = 8
    coeffs = _random_trits(n, 91)
    dw = word_depth(n, p)
    for w in range(dw):
        for lane in range(p):
            code = trit_at_word(coeffs, p, w, lane)
            g = w // 64
            local = w % 64
            init0 = init_s_plane_init(coeffs, p, n, lane, g, 0)
            init1 = init_s_plane_init(coeffs, p, n, lane, g, 1)
            b0 = (init0 >> local) & 1
            b1 = (init1 >> local) & 1
            assert b0 | (b1 << 1) == code


def test_emitter_manifest_and_hierarchy(tmp_gen: Path | None = None):
    trits = _random_trits(emit.TRITS_PER_MACRO, 0x51CE)
    gen_dir = tmp_gen or (ROOT / "fpga" / "gen" / "p_storage")
    bank8_info = emit.emit_explicit_family(trits, 8, gen_dir)
    assert bank8_info["init_p_leaves_projected"] == 64
    path = gen_dir / "weight_init_p_P8.sv"
    text = path.read_text()
    assert "weight_init_p_read_p" in text
    assert text.count("lut6_trit_cell") == 64
    assert "weight_lut_macro_0" not in text
    layout = build_bank_layout(trits, 8)
    assert layout.logical_digest == bank8_info["logical_digest"]


def test_mutations_detect_wrong_bit_planes():
    coeffs = _random_trits(512, 3)
    p = 4
    good = init_p_leaf_init(coeffs, p, len(coeffs), lane=1, group=0)
    swapped = ((good & 0xFFFFFFFF) << 32) | (good >> 32)
    assert decode_lut(good) != decode_lut(swapped)


def main() -> None:
    test_leaf_counts_n2048_table()
    test_exhaustive_32k_legal_words()
    test_init_s_planes_match_packed_bits()
    test_emitter_manifest_and_hierarchy()
    print("test_explicit_init: simulated checks ok")


if __name__ == "__main__":
    main()