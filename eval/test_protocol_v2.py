#!/usr/bin/env python3
"""Protocol v2 host validation (simulated)."""

from __future__ import annotations

import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from fpga.host.protocol_v2 import (
    Mode,
    bench_logit_crc,
    crc32_iso_hdlc,
    encode_request,
    exclusive_counter_sum,
    parse_request,
    validate_lengths,
)


def test_crc_known() -> None:
    assert crc32_iso_hdlc(b"123456789") == 0xCBF43926


def test_legal_159_plus_1() -> None:
    ids = [1] * 159
    pkt = encode_request(Mode.VERIFY, 7, ids, 1)
    req = parse_request(pkt)
    assert req.n_prompt == 159 and req.n_new == 1


def test_legal_160_plus_0() -> None:
    ids = [2] * 160
    pkt = encode_request(Mode.BENCHMARK, 9, ids, 0)
    req = parse_request(pkt)
    assert req.n_prompt == 160 and req.n_new == 0


def test_reject_cases() -> None:
    bad = [
        (0, 0),
        (0, 1),
        (160, 1),
        (161, 0),
        (255, 255),
    ]
    for np, nn in bad:
        try:
            validate_lengths(np, nn, inference=True)
            raise AssertionError(f"expected reject {np}+{nn}")
        except ValueError:
            pass


def test_bad_crc_and_token() -> None:
    pkt = bytearray(encode_request(Mode.STATUS, 1, [], 0))
    pkt[-1] ^= 0xFF
    try:
        parse_request(bytes(pkt))
        raise AssertionError("crc")
    except ValueError as e:
        assert "crc" in str(e)
    pkt = encode_request(Mode.VERIFY, 3, [31], 0)
    bad_tok = bytearray(pkt)
    bad_tok[9] = 32
    try:
        parse_request(bytes(bad_tok))
        raise AssertionError("token")
    except ValueError:
        pass


def test_truncated() -> None:
    pkt = encode_request(Mode.VERIFY, 1, [1, 2], 0)
    try:
        parse_request(pkt[:-3])
        raise AssertionError("trunc")
    except ValueError:
        pass


def test_bench_logit_crc_order() -> None:
    logits = [1, -2, 3]
    assert bench_logit_crc(logits) == crc32_iso_hdlc(b"".join(struct.pack("<i", x) for x in logits))


def test_counter_sum() -> None:
    c = {"input_cycles": 10, "other_cycles": 5}
    assert exclusive_counter_sum(c) == 15


def _argmax_vec_last(vec: list[int], last_i: int, last_v: int) -> int:
    """RTL `argmax_vec_last` semantics (simulated reference)."""
    best_i = 0
    best_v = last_v if last_i == 0 else vec[0]
    for j in range(1, 32):
        v = last_v if j == last_i else vec[j]
        if v > best_v:
            best_v = v
            best_i = j
    return best_i


def test_argmax_last_lane_wins_when_buffered_stale() -> None:
    """Lane-31 winner must be visible on the same cycle as AXI `tlast` (simulated)."""
    stale = [10] * 32
    stale[31] = 5
    assert _argmax_vec_last(stale, 31, 50) == 31
    assert max(range(32), key=lambda j: stale[j]) != 31


def main() -> None:
    test_crc_known()
    test_legal_159_plus_1()
    test_legal_160_plus_0()
    test_reject_cases()
    test_bad_crc_and_token()
    test_truncated()
    test_bench_logit_crc_order()
    test_counter_sum()
    test_argmax_last_lane_wins_when_buffered_stale()
    print("protocol_v2 ok")


if __name__ == "__main__":
    main()