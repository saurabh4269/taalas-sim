"""Trit codec (S0 §2.4). Independent of FPGA emitters."""

from __future__ import annotations

CODE_ZERO = 0
CODE_POS = 1
CODE_NEG = 2
CODE_ILLEGAL = 3

TRIT_FROM_CODE = {CODE_ZERO: 0, CODE_POS: 1, CODE_NEG: -1}


class IllegalCoefficientError(ValueError):
    pass


def trit_to_code(t: int) -> int:
    if t == 0:
        return CODE_ZERO
    if t == 1:
        return CODE_POS
    if t == -1:
        return CODE_NEG
    raise ValueError(f"not a trit: {t}")


def decode_lane(word: int, lane: int) -> int:
    code = (int(word) >> (2 * lane)) & 3
    if code == CODE_ILLEGAL:
        raise IllegalCoefficientError(f"illegal code 11 at lane {lane}")
    return TRIT_FROM_CODE[code]


def pack_lanes(codes: list[int]) -> int:
    w = 0
    for k, c in enumerate(codes):
        if c not in (0, 1, 2):
            raise ValueError(f"illegal coefficient code {c}")
        w |= (c & 3) << (2 * k)
    return w


def trits_from_word(word: int, p: int) -> list[int]:
    return [decode_lane(word, k) for k in range(p)]