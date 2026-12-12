#!/usr/bin/env python3
"""S0 UART protocol v2 framing, validation and CRC (§11.6). Evidence: simulated (host software)."""

from __future__ import annotations

import struct
from dataclasses import dataclass
from enum import IntEnum
from typing import Iterable

REQ_MAGIC = 0xA6
RSP_MAGIC = 0x5A
PROTO_VERSION = 2


class Mode(IntEnum):
    VERIFY = 0
    BENCHMARK = 1
    STATUS = 2


def crc32_iso_hdlc(data: bytes) -> int:
    """CRC-32/ISO-HDLC: poly 0xEDB88320, init/final 0xFFFFFFFF."""
    crc = 0xFFFFFFFF
    for b in data:
        crc ^= b
        for _ in range(8):
            if crc & 1:
                crc = (crc >> 1) ^ 0xEDB88320
            else:
                crc >>= 1
    return crc ^ 0xFFFFFFFF


def encode_request(
    mode: Mode,
    request_id: int,
    prompt_ids: list[int],
    n_new: int,
) -> bytes:
    if mode == Mode.STATUS:
        if prompt_ids or n_new:
            raise ValueError("STATUS requires zero prompt and generation lengths")
        body = struct.pack("<BBIBB", PROTO_VERSION, int(mode), request_id & 0xFFFFFFFF, 0, 0)
    else:
        if not prompt_ids:
            raise ValueError("inference requires n_prompt >= 1")
        n_prompt = len(prompt_ids)
        total = n_prompt + n_new
        if total < 1 or total > 160:
            raise ValueError("illegal prompt+generation length")
        for t in prompt_ids:
            if not (0 <= t < 32):
                raise ValueError("token id out of range")
        body = struct.pack(
            "<BBIBB",
            PROTO_VERSION,
            int(mode),
            request_id & 0xFFFFFFFF,
            n_prompt & 0xFF,
            n_new & 0xFF,
        )
        body += bytes(int(t) & 0xFF for t in prompt_ids)
    crc = crc32_iso_hdlc(body)
    return bytes([REQ_MAGIC]) + body + struct.pack("<I", crc)


@dataclass(frozen=True)
class Request:
    mode: Mode
    request_id: int
    n_prompt: int
    n_new: int
    prompt_ids: tuple[int, ...]


def validate_lengths(n_prompt: int, n_new: int, *, inference: bool) -> None:
    if inference:
        if n_prompt == 0 and n_new == 0:
            raise ValueError("0+0 inference")
        if n_prompt == 0 and n_new == 1:
            raise ValueError("0+1 inference")
        if n_prompt == 160 and n_new == 1:
            raise ValueError("160+1")
        if n_prompt == 161 and n_new == 0:
            raise ValueError("161+0")
        if n_prompt == 255 and n_new == 255:
            raise ValueError("255+255")
        if n_prompt + n_new > 160:
            raise ValueError("sum > 160")


def parse_request(buf: bytes) -> Request:
    if len(buf) < 1 + 8 + 4:
        raise ValueError("truncated")
    if buf[0] != REQ_MAGIC:
        raise ValueError("bad magic")
    ver = buf[1]
    if ver != PROTO_VERSION:
        raise ValueError("unsupported version")
    mode = Mode(buf[2])
    req_id = struct.unpack_from("<I", buf, 3)[0]
    n_prompt = buf[7]
    n_new = buf[8]
    off = 9
    if mode == Mode.STATUS:
        if n_prompt or n_new:
            raise ValueError("STATUS lengths")
        payload = buf[1:off]
    else:
        validate_lengths(n_prompt, n_new, inference=True)
        if off + n_prompt + 4 > len(buf):
            raise ValueError("truncated payload")
        prompt = tuple(buf[off : off + n_prompt])
        off += n_prompt
        for t in prompt:
            if t >= 32:
                raise ValueError("token id")
        payload = buf[1:off]
    if off + 4 > len(buf):
        raise ValueError("truncated crc")
    expect = struct.unpack_from("<I", buf, off)[0]
    if crc32_iso_hdlc(payload) != expect:
        raise ValueError("bad crc")
    prompt_ids = () if mode == Mode.STATUS else tuple(buf[9 : 9 + n_prompt])
    return Request(mode, req_id, n_prompt, n_new, prompt_ids)


def bench_logit_crc(logits: Iterable[int]) -> int:
    """CRC over little-endian int32 logit stream in processing order."""
    blob = b"".join(struct.pack("<i", int(v)) for v in logits)
    return crc32_iso_hdlc(blob)


def exclusive_counter_sum(counters: dict[str, int]) -> int:
    keys = [
        "input_cycles",
        "embedding_cycles",
        "norm_cycles",
        "quant_cycles",
        "projection_issue_cycles",
        "projection_other_cycles",
        "writeback_cycles",
        "attention_kv_cycles",
        "division_cycles",
        "mlp_residual_cycles",
        "head_cycles",
        "output_service_cycles",
        "output_stall_cycles",
        "other_cycles",
    ]
    return sum(int(counters.get(k, 0)) for k in keys)