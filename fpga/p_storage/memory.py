"""Packed weight memory images and BRAM geometry for S0 aligned / unaligned arms."""

from __future__ import annotations

import json
import math
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

# Legal Xilinx 7-series block modes (payload-oriented); see S0 §5.6.
RAMB18_MODES: tuple[tuple[int, int], ...] = (
    (16384, 1),
    (8192, 2),
    (4096, 4),
    (2048, 9),
    (1024, 18),
    (512, 36),
)
RAMB36_MODES: tuple[tuple[int, int], ...] = (
    (32768, 1),
    (16384, 2),
    (8192, 4),
    (4096, 9),
    (2048, 18),
    (1024, 36),
    (512, 72),
)

PILOT7_N = 2048
PILOT7_P = 8
PRIMARY_WIDTHS = (1, 2, 4, 8, 16, 32, 64, 128)
EXPANSION_WIDTHS = (8, 32, 64, 128)


def aw(x: int) -> int:
    return max(1, math.ceil(math.log2(x))) if x > 1 else 1


def pack_trits_to_words(trits: list[int], p: int) -> list[int]:
    if p < 1:
        raise ValueError("P must be positive")
    if len(trits) % p != 0:
        raise SystemExit(f"image length {len(trits)} is not divisible by P={p}")
    nwords = len(trits) // p
    width = 2 * p
    words: list[int] = []
    for i in range(nwords):
        bits = 0
        for k in range(p):
            code = int(trits[i * p + k]) & 3
            if code > 2:
                raise SystemExit(f"illegal trit code {code} at {i * p + k}")
            bits |= code << (2 * k)
        if bits.bit_length() > width:
            raise SystemExit(f"packed word exceeds {width} bits at word {i}")
        words.append(bits)
    return words


def words_to_even_odd_banks(words: list[int]) -> tuple[list[int], list[int]]:
    even: list[int] = []
    odd: list[int] = []
    for wi, w in enumerate(words):
        if wi % 2 == 0:
            even.append(w)
        else:
            odd.append(w)
    return even, odd


def hex_width(bits: int) -> int:
    return (bits + 3) // 4


def write_hex_words(words: Iterable[int], width_bits: int, path: Path) -> None:
    hw = hex_width(width_bits)
    path.parent.mkdir(parents=True, exist_ok=True)
    lines = [f"{int(w) & ((1 << width_bits) - 1):0{hw}X}" for w in words]
    path.write_text("\n".join(lines) + "\n")


def emit_aligned_word_hex(trits: list[int], p: int, path: Path) -> dict:
    """Exactly N/P words; no aligned padding word when N divisible by P (S0 §5.6)."""
    words = pack_trits_to_words(trits, p)
    width = 2 * p
    write_hex_words(words, width, path)
    even, odd = words_to_even_odd_banks(words)
    meta = {
        "p": p,
        "n_trits": len(trits),
        "n_words": len(words),
        "word_width_bits": width,
        "word_addr_width": aw(len(words)),
        "divisible_image": len(trits) % p == 0,
        "even_bank_words": len(even),
        "odd_bank_words": len(odd),
    }
    return meta


def emit_bank_hex(trits: list[int], p: int, even_path: Path, odd_path: Path) -> dict:
    words = pack_trits_to_words(trits, p)
    width = 2 * p
    even, odd = words_to_even_odd_banks(words)
    write_hex_words(even, width, even_path)
    write_hex_words(odd, width, odd_path)
    return {
        "p": p,
        "n_words": len(words),
        "word_width_bits": width,
        "even_bank_words": len(even),
        "odd_bank_words": len(odd),
    }


@dataclass(frozen=True)
class BramCandidate:
    primitive: str
    depth: int
    phys_width: int
    instances: int

    @property
    def payload_width(self) -> int:
        return self.phys_width


def enumerate_bram_cover(word_width: int, n_words: int) -> list[BramCandidate]:
    """Projected geometry choices covering n_words x word_width payload."""
    out: list[BramCandidate] = []
    for depth, pw in RAMB36_MODES:
        if pw < word_width:
            continue
        inst = math.ceil(n_words / depth)
        if inst * depth >= n_words:
            out.append(BramCandidate("RAMB36E1", depth, pw, inst))
    for depth, pw in RAMB18_MODES:
        if pw < word_width:
            continue
        inst = math.ceil(n_words / depth)
        if inst * depth >= n_words:
            out.append(BramCandidate("RAMB18E1", depth, pw, inst))
    out.sort(key=lambda c: (c.instances, -c.depth, c.phys_width))
    return out


def pilot7_plan() -> dict:
    """PILOT7: N=2048, P=8 → 256 words × 16-bit (projected planning)."""
    n_words = PILOT7_N // PILOT7_P
    word_w = 2 * PILOT7_P
    cands = enumerate_bram_cover(word_w, n_words)
    return {
        "pilot_id": "PILOT7",
        "n_trits": PILOT7_N,
        "p": PILOT7_P,
        "n_words": n_words,
        "word_width_bits": word_w,
        "evidence": "projected",
        "bram_candidates": [
            {
                "primitive": c.primitive,
                "depth": c.depth,
                "phys_width": c.phys_width,
                "instances": c.instances,
            }
            for c in cands[:6]
        ],
        "preflight_checks": [
            "one useful synchronous read after memory_dff",
            "no useful write port",
            "no third read port",
            "exact 256-word INIT image",
            "Lr=1 registered response",
        ],
        "expansion_sequence": list(EXPANSION_WIDTHS),
    }


def write_pilot7_manifest(path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(pilot7_plan(), indent=2) + "\n")


def oracle_pack(trits: list[int], base: int, p: int) -> int:
    """Independent software oracle: P trits from arbitrary base (unaligned semantics)."""
    if base < 0 or base + p > len(trits):
        raise ValueError("illegal base")
    bits = 0
    for k in range(p):
        bits |= (int(trits[base + k]) & 3) << (2 * k)
    return bits


def oracle_shift_pack(trits: list[int], base: int, p: int) -> int:
    """Rotated word concat per S0 §3.3 (same as consecutive trit read for legal codes)."""
    return oracle_pack(trits, base, p)


def iter_legal_bases(n_trits: int, p: int) -> range:
    return range(0, n_trits - p + 1)