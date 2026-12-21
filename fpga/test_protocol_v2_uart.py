#!/usr/bin/env python3
"""Verilator UART protocol v2 + chip_core (simulated, physical uart_tx decode)."""

from __future__ import annotations

import struct
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.fixed import FixedModel
from fpga.host.protocol_v2 import (
    REC_ACCEPT,
    REC_DONE,
    REC_GENID,
    REC_LOGITS,
    Mode,
    bench_logit_crc,
    crc32_iso_hdlc,
    decode_done_payload,
    decode_logits_payload,
    encode_request,
    exclusive_counter_sum,
    parse_response_stream,
)
from model.reference import TinyModel

HERE = ROOT / "fpga"
OBJ = ROOT / "runs" / "fpga" / "protocol_v2_obj"
BIN = OBJ / "protocol_v2_sim"


def build() -> None:
    OBJ.mkdir(parents=True, exist_ok=True)
    weights_init = HERE / "gen" / "weights_init.svh"
    if not weights_init.is_file():
        raise SystemExit("missing weights_init.svh; run: python3 compile/compile_tiny.py")
    srcs = [
        HERE / "rtl" / "q16_div.sv",
        HERE / "rtl" / "q16_sqrt.sv",
        HERE / "rtl" / "uart_phy.sv",
        HERE / "rtl" / "taalas_counters.sv",
        HERE / "rtl" / "taalas_protocol_v2.sv",
        HERE / "rtl" / "weight_rom_mem.sv",
        HERE / "rtl" / "chip_core.sv",
        HERE / "sim" / "protocol_v2_chip_tb.sv",
        HERE / "sim" / "protocol_v2_harness.cpp",
    ]
    if BIN.is_file() and all(BIN.stat().st_mtime >= s.stat().st_mtime for s in srcs):
        return
    cmd = [
        "verilator",
        "--cc",
        "--exe",
        "--build",
        "-O3",
        "--x-assign",
        "fast",
        "--x-initial",
        "fast",
        "--public-flat-rw",
        "-Wno-fatal",
        "-Wno-WIDTHEXPAND",
        "-Wno-WIDTHTRUNC",
        "-Wno-UNOPTFLAT",
        "-Wno-BLKANDNBLK",
        "-Wno-INITIALDLY",
        "--build-jobs",
        "4",
        "--top-module",
        "protocol_v2_chip_tb",
        "-GCLKS_PER_BIT=4",
        "-o",
        "protocol_v2_sim",
        "--Mdir",
        str(OBJ),
        "+incdir+" + str(HERE / "rtl"),
        "+incdir+" + str(HERE / "gen"),
    ] + [str(s) for s in srcs if s.suffix == ".sv"] + [str(HERE / "sim" / "protocol_v2_harness.cpp")]
    subprocess.check_call(cmd)


def _parse_v2_stdout(stdout: str) -> list[bytes]:
    lines = stdout.splitlines()
    out: list[bytes] = []
    i = 0
    while i < len(lines):
        ln = lines[i]
        if not ln.startswith("RSP "):
            i += 1
            continue
        n = int(ln.split()[1])
        i += 1
        buf = bytearray()
        while i < len(lines) and not lines[i].startswith("RSP ") and lines[i] != "BYE":
            for tok in lines[i].split():
                buf.append(int(tok, 16))
            i += 1
        if len(buf) != n:
            raise SystemExit(f"short rsp {len(buf)} != {n}\n{stdout}")
        out.append(bytes(buf))
    if not out:
        raise SystemExit("missing RSP line\n" + stdout)
    return out


def run_v2_session(hex_pkts: list[str]) -> list[bytes]:
    inp = "".join(f"V2 {h}\n" for h in hex_pkts) + "QUIT\n"
    proc = subprocess.run([str(BIN)], input=inp, text=True, capture_output=True)
    if proc.returncode != 0:
        sys.stderr.write(proc.stdout)
        sys.stderr.write(proc.stderr)
        raise SystemExit(proc.returncode)
    return _parse_v2_stdout(proc.stdout)


def distinct_prompt_ids(length: int) -> list[int]:
    if length < 1 or length > 32:
        raise ValueError(length)
    return list(range(length))


def assert_counters_sane(meta: dict, *, n_prompt: int, n_new: int) -> None:
    ctr = meta["counters"]
    assert ctr["total_core_cycles"] > 0
    assert ctr["uart_rx_bytes"] > 0
    assert ctr["uart_tx_bytes"] > 0
    assert ctr["accepted_prompt_positions"] == n_prompt
    assert ctr["processed_positions"] == n_prompt + n_new
    assert ctr["digested_logits"] == 32 * (n_prompt + n_new)
    assert ctr["embedding_cycles"] > 0 or ctr["input_cycles"] > 0
    assert exclusive_counter_sum(ctr) == ctr["total_core_cycles"]


def test_prompt_lengths(model: TinyModel, fixed: FixedModel) -> None:
    for n_prompt in (1, 2, 8, 32):
        ids = distinct_prompt_ids(n_prompt)
        assert len(set(ids)) == n_prompt
        _, exp_logits = fixed.run(model.decode(ids), 0)
        req = encode_request(Mode.VERIFY, 100 + n_prompt, ids, 0)
        rsp = run_v2_session([req.hex()])[0]
        recs = parse_response_stream(rsp)
        assert recs[0].record_type == REC_ACCEPT
        logits_recs = [r for r in recs if r.record_type == REC_LOGITS]
        for k, logits_rec in enumerate(logits_recs):
            pos, got = decode_logits_payload(logits_rec.payload)
            assert pos == k and got == exp_logits[k]
            assert got[31] == exp_logits[k][31]
        meta = decode_done_payload([r for r in recs if r.record_type == REC_DONE][0].payload)
        assert_counters_sane(meta, n_prompt=n_prompt, n_new=0)


def test_generation_and_argmax_last_lane(model: TinyModel, fixed: FixedModel) -> None:
    """Generation + logit lane 31 on UART (simulated). Argmax-last edge in eval/test_protocol_v2.py."""
    prompt = "a"
    ids = model.encode(prompt)
    _, exp_logits = fixed.run(prompt, 1)
    expect_gen = max(range(32), key=lambda j: exp_logits[1][j])

    req = encode_request(Mode.VERIFY, 200, ids, 1)
    rsp = run_v2_session([req.hex()])[0]
    recs = parse_response_stream(rsp)
    logits_rec = [r for r in recs if r.record_type == REC_LOGITS][0]
    _, got = decode_logits_payload(logits_rec.payload)
    assert got[31] == exp_logits[0][31]
    gen_recs = [r for r in recs if r.record_type == REC_GENID]
    assert len(gen_recs) == 1
    assert gen_recs[0].payload[0] == 1
    assert gen_recs[0].payload[1] == expect_gen
    meta = decode_done_payload([r for r in recs if r.record_type == REC_DONE][0].payload)
    assert meta["counters"]["generated_characters"] == 1
    assert_counters_sane(meta, n_prompt=1, n_new=1)


def test_one_prompt_verify_and_rearm() -> None:
    model = TinyModel.from_checkpoint(ROOT / "model" / "checkpoint")
    fixed = FixedModel(model)
    test_prompt_lengths(model, fixed)
    test_generation_and_argmax_last_lane(model, fixed)

    prompt = "a"
    ids = model.encode(prompt)
    assert len(ids) == 1
    _, exp_logits = fixed.run(prompt, 0)
    exp_vec = exp_logits[0]

    req = encode_request(Mode.VERIFY, 42, ids, 0)
    req2 = encode_request(Mode.BENCHMARK, 43, ids, 0)
    rsp1, rsp2 = run_v2_session([req.hex(), req2.hex()])
    recs1 = parse_response_stream(rsp1)
    types1 = [r.record_type for r in recs1]
    assert types1[0] == REC_ACCEPT
    assert REC_LOGITS in types1 and REC_DONE in types1
    logits_rec = [r for r in recs1 if r.record_type == REC_LOGITS][0]
    pos, got = decode_logits_payload(logits_rec.payload)
    assert pos == 0 and got == exp_vec
    done = [r for r in recs1 if r.record_type == REC_DONE][0]
    meta = decode_done_payload(done.payload)
    assert_counters_sane(meta, n_prompt=1, n_new=0)

    recs2 = parse_response_stream(rsp2)
    assert recs2[0].record_type == REC_ACCEPT
    done2 = [r for r in recs2 if r.record_type == REC_DONE][0]
    meta2 = decode_done_payload(done2.payload)
    blob = b"".join(struct.pack("<i", x) for x in exp_vec)
    expect_crc = crc32_iso_hdlc(blob)
    assert meta2["logit_crc"] == expect_crc
    assert meta2["logit_crc"] == bench_logit_crc(exp_vec)


def main() -> None:
    build()
    test_one_prompt_verify_and_rearm()
    print("protocol_v2_uart ok (simulated)")


if __name__ == "__main__":
    main()