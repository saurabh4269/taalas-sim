#!/usr/bin/env python3
"""Host-side UART protocol for taalas-sim chip tops.

All pass/fail checks use exact signed int32 Q16 logits from frozen JSON goldens.
This code is original (ZyboGPT had no SPDX license; we only borrowed timing ideas).

Subcommands:
  identify     Print checkpoint manifest hashes from golden JSON.
  probe        Strict length read with deadline (mock or serial).
  mock-test    Run golden regression against Verilator harness (no hardware).
  test         Golden compare on a live serial port.
  benchmark    Report prefill, decode, and UART transfer intervals.
  watchdog     Run *test* with a wall-clock cap.
  program      openFPGALoader or skip when tools missing.
"""

from __future__ import annotations

import argparse
import json
import struct
import subprocess
import sys
import time
from dataclasses import dataclass
from pathlib import Path
from typing import BinaryIO, Iterator, Protocol

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))
DEFAULT_GOLDEN = ROOT / "fpga" / "test_vectors" / "primary_once_upon.json"
HARNESS = ROOT / "runs" / "fpga" / "chip_obj" / "chip_sim"
FRAME_MAGIC = 0xA5
VOCAB = 32


class ByteSink(Protocol):
    def write(self, data: bytes) -> int: ...

    def flush(self) -> None: ...


class ByteSource(Protocol):
    def read(self, n: int) -> bytes: ...


@dataclass
class TimingReport:
    useful_prefill_positions: int
    processed_positions: int
    new_tokens: int
    prefill_s: float
    decode_s: float
    transfer_s: float
    total_s: float


def load_golden(path: Path) -> dict:
    from model.golden_bind import assert_checkpoint_match, assert_weights_binding

    payload = json.loads(path.read_text())
    ckpt = ROOT / "model" / "checkpoint"
    assert_checkpoint_match(payload, ckpt, label=str(path.name))
    assert_weights_binding(payload, ROOT / "fpga" / "gen" / "weights.hex")
    return payload


def frame_bytes(n_new: int, tokens: list[int]) -> bytes:
    if not (0 <= n_new <= 255 and 0 < len(tokens) <= 255):
        raise ValueError("bad frame sizes")
    return bytes([FRAME_MAGIC, n_new & 0xFF, len(tokens) & 0xFF, *tokens])


def read_exact(src: ByteSource, n: int, deadline: float) -> bytes:
    buf = bytearray()
    while len(buf) < n:
        if time.monotonic() > deadline:
            raise TimeoutError(f"short read {len(buf)}/{n}")
        chunk = src.read(n - len(buf))
        if chunk:
            buf.extend(chunk)
        else:
            time.sleep(0.001)
    return bytes(buf)


def parse_logit_bytes(raw: bytes) -> list[list[int]]:
    if len(raw) % (VOCAB * 4) != 0:
        raise ValueError(len(raw))
    nvec = len(raw) // (VOCAB * 4)
    out: list[list[int]] = []
    for v in range(nvec):
        row: list[int] = []
        for j in range(VOCAB):
            o = (v * VOCAB + j) * 4
            bits = (
                raw[o]
                | (raw[o + 1] << 8)
                | (raw[o + 2] << 16)
                | (raw[o + 3] << 24)
            )
            if bits & 0x80000000:
                bits -= 0x100000000
            row.append(bits)
        out.append(row)
    return out


def compare_logits(got: list[list[int]], golden: list[list[int]], label: str) -> None:
    if len(got) != len(golden):
        raise SystemExit(f"{label}: vector count {len(got)} != {len(golden)}")
    for i, (g, e) in enumerate(zip(got, golden)):
        if g != e:
            for j, (a, b) in enumerate(zip(g, e)):
                if a != b:
                    raise SystemExit(f"{label}: mismatch vec {i} lane {j}: {a} != {b}")
            raise SystemExit(f"{label}: length mismatch vec {i}")


class MockHarness:
    """Drives chip_harness over stdin; one UART session without harness reset."""

    def __init__(self, binary: Path = HARNESS) -> None:
        if not binary.is_file():
            from fpga.test_chip import build as _build_chip

            _build_chip()
        if not binary.is_file():
            raise SystemExit(f"missing harness {binary}")
        self._proc = subprocess.Popen(
            [str(binary)],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
        )
        assert self._proc.stdin and self._proc.stdout
        self._in = self._proc.stdin
        self._out = self._proc.stdout

    def close(self) -> None:
        if self._proc.stdin:
            self._proc.stdin.write("QUIT\n")
            self._proc.stdin.flush()
        self._proc.wait(timeout=120)

    def uart_hex(self, n_new: int, tokens: list[int]) -> list[list[int]]:
        hx = "".join(f"{t:02x}" for t in tokens)
        self._in.write(f"UART {n_new} {hx}\n")
        self._in.flush()
        lines: list[str] = []
        while True:
            line = self._out.readline()
            if not line:
                raise SystemExit("harness eof")
            line = line.rstrip("\n")
            if line.startswith("OK "):
                lines.append(line)
                nvec = int(line.split()[2])
                for _ in range(nvec):
                    lines.append(self._out.readline().rstrip("\n"))
                break
            if line.startswith("ERR"):
                raise SystemExit(line)
        nvec = int(lines[0].split()[2])
        return [[int(x) for x in ln.split()] for ln in lines[1 : 1 + nvec]]


class SerialLink:
    def __init__(self, port: str, baud: int) -> None:
        import serial  # type: ignore

        self._ser = serial.Serial(port, baud, timeout=0.05)

    def write(self, data: bytes) -> int:
        return self._ser.write(data)

    def flush(self) -> None:
        self._ser.flush()

    def read(self, n: int) -> bytes:
        return self._ser.read(n)

    def close(self) -> None:
        self._ser.close()


def transaction_uart(
    link: ByteSink,
    src: ByteSource,
    n_new: int,
    tokens: list[int],
    deadline_s: float,
) -> tuple[list[list[int]], TimingReport]:
    n_prompt = len(tokens)
    processed = n_prompt + n_new
    useful = n_prompt
    t0 = time.monotonic()
    link.write(frame_bytes(n_new, tokens))
    if hasattr(link, "flush"):
        link.flush()
    t_tx_start = time.monotonic()
    raw_prefill = read_exact(src, useful * VOCAB * 4, t0 + deadline_s)
    t_prefill_end = time.monotonic()
    if n_new:
        raw_decode = read_exact(src, n_new * VOCAB * 4, t0 + deadline_s)
    else:
        raw_decode = b""
    t_done = time.monotonic()
    vecs = parse_logit_bytes(raw_prefill + raw_decode)
    return vecs, TimingReport(
        useful_prefill_positions=useful,
        processed_positions=processed,
        new_tokens=n_new,
        prefill_s=t_prefill_end - t_tx_start,
        decode_s=t_done - t_prefill_end,
        transfer_s=t_done - t_tx_start,
        total_s=t_done - t0,
    )


def cmd_identify(args: argparse.Namespace) -> None:
    g = load_golden(Path(args.golden))
    ck = g.get("checkpoint", {})
    print(json.dumps({"golden": str(args.golden), "checkpoint": ck}, indent=2))


def cmd_probe(args: argparse.Namespace) -> None:
    if args.mock:
        mock = MockHarness()
        try:
            toks = [0]
            vecs = mock.uart_hex(0, toks)
            print(f"mock ok vectors={len(vecs)}")
        finally:
            mock.close()
        return
    link = SerialLink(args.port, args.baud)
    try:
        link.write(frame_bytes(0, [ord("e") % 256]))
        link.flush()
        read_exact(link, VOCAB * 4, time.monotonic() + args.deadline)
        print("serial probe ok")
    finally:
        link.close()


def cmd_mock_test(args: argparse.Namespace) -> None:
    from fpga.stage_receipt import StageTimer, new_receipt

    receipt = new_receipt("host_mock_test")
    timer = StageTimer(receipt)
    g = load_golden(Path(args.golden))
    from model.reference import TinyModel

    model = TinyModel.from_checkpoint(ROOT / "model" / "checkpoint")
    tokens = model.encode(g["prompt"])
    golden = g["logits_q16"]
    mock = MockHarness()
    try:
        for rep in range(args.repeats):
            got = mock.uart_hex(g.get("n_new", 0), tokens)
            compare_logits(got, golden, f"mock rep {rep}")
        n_new = args.n_new
        if n_new:
            from fpga.fixed import FixedModel

            got2 = mock.uart_hex(n_new, tokens)
            _, exp = FixedModel(model).run(g["prompt"], n_new)
            compare_logits(got2, exp, "mock decode")
    finally:
        mock.close()
    timer.finish(ROOT / "results" / "stage_receipts" / "host_mock_test.json", outcome="ok")
    print("mock-test ok")


def cmd_test(args: argparse.Namespace) -> None:
    from fpga.stage_receipt import StageTimer, new_receipt

    receipt = new_receipt("host_board_test")
    timer = StageTimer(receipt)
    g = load_golden(Path(args.golden))
    from model.reference import TinyModel

    model = TinyModel.from_checkpoint(ROOT / "model" / "checkpoint")
    tokens = model.encode(g["prompt"])
    golden = g["logits_q16"]
    link = SerialLink(args.port, args.baud)
    log: dict = {"times": []}
    try:
        for rep in range(args.repeats):
            vecs, timing = transaction_uart(
                link, link, g.get("n_new", 0), tokens, args.deadline
            )
            compare_logits(vecs, golden, f"board rep {rep}")
            log["times"].append(timing.__dict__)
    finally:
        link.close()
    out = Path(args.log)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(log, indent=2) + "\n")
    timer.finish(
        ROOT / "results" / "stage_receipts" / "host_board_test.json",
        outcome="ok",
        uart_log=str(out),
    )
    print("test ok", out)


def cmd_benchmark(args: argparse.Namespace) -> None:
    g = load_golden(Path(args.golden))
    from model.reference import TinyModel

    model = TinyModel.from_checkpoint(ROOT / "model" / "checkpoint")
    tokens = model.encode(g["prompt"])
    if args.mock:
        mock = MockHarness()
        try:
            t0 = time.perf_counter()
            mock.uart_hex(0, tokens)
            mock.uart_hex(args.n_new, tokens)
            wall = time.perf_counter() - t0
            print(
                json.dumps(
                    {
                        "mode": "mock",
                        "useful_prefill": len(tokens),
                        "processed": len(tokens) + args.n_new,
                        "wall_s": wall,
                        "note": "mock uses harness cycles not wall-accurate prefill/decode split",
                    },
                    indent=2,
                )
            )
        finally:
            mock.close()
        return
    link = SerialLink(args.port, args.baud)
    try:
        _, t0 = transaction_uart(link, link, 0, tokens, args.deadline)
        _, t1 = transaction_uart(link, link, args.n_new, tokens, args.deadline)
        print(
            json.dumps(
                {
                    "prefill": t0.__dict__,
                    "decode_run": t1.__dict__,
                    "useful_positions": len(tokens),
                    "processed_positions": len(tokens) + args.n_new,
                },
                indent=2,
            )
        )
    finally:
        link.close()


def cmd_watchdog(args: argparse.Namespace) -> None:
    args.deadline = min(args.deadline, args.watchdog)
    cmd_test(args)


def cmd_program(args: argparse.Namespace) -> None:
    bit = Path(args.bit)
    if not bit.is_file():
        print(f"skip program: missing {bit}", file=sys.stderr)
        return
    if not getattr(args, "skip_init_check", False):
        netlist = Path(args.init_netlist) if args.init_netlist else bit.with_name("chip_routed.json")
        if not netlist.is_file():
            netlist = bit.with_name("chip.json")
        lut = ROOT / "fpga" / "gen" / "weight_rom_lut.sv"
        from fpga.init_decode import assert_decoded_matches_intended

        if netlist.is_file():
            assert_decoded_matches_intended(netlist_json=netlist, label="bitstream program")
        elif lut.is_file():
            assert_decoded_matches_intended(lut_sv=lut, label="bitstream program")
        else:
            raise SystemExit("refusing program: no netlist or weight_rom_lut.sv for INIT digest check")
    if args.board == "nexys_video":
        if subprocess.run(["which", "openFPGALoader"], capture_output=True).returncode == 0:
            subprocess.check_call(["openFPGALoader", "-b", "nexysVideo", "-m", str(bit)])
            print("programmed via openFPGALoader (-m volatile SRAM)")
            return
    print("no programmer found (unverified)", file=sys.stderr)


def main() -> None:
    p = argparse.ArgumentParser(prog="chip_uart_host")
    p.add_argument("--golden", type=Path, default=DEFAULT_GOLDEN)
    p.add_argument("--port", default="/dev/ttyUSB0")
    p.add_argument("--baud", type=int, default=115200)
    p.add_argument("--deadline", type=float, default=120.0)
    sub = p.add_subparsers(dest="cmd", required=True)

    sub.add_parser("identify")
    pr = sub.add_parser("probe")
    pr.add_argument("--mock", action="store_true")

    mt = sub.add_parser("mock-test")
    mt.add_argument("--repeats", type=int, default=3)
    mt.add_argument("--n-new", type=int, default=2)

    t = sub.add_parser("test")
    t.add_argument("--repeats", type=int, default=2)
    t.add_argument("--log", type=Path, default=ROOT / "results" / "host_uart_test.json")

    b = sub.add_parser("benchmark")
    b.add_argument("--mock", action="store_true")
    b.add_argument("--n-new", type=int, default=2)

    w = sub.add_parser("watchdog")
    w.add_argument("--watchdog", type=float, default=180.0)
    w.add_argument("--repeats", type=int, default=1)
    w.add_argument("--log", type=Path, default=ROOT / "results" / "host_uart_watchdog.json")

    pg = sub.add_parser("program")
    pg.add_argument(
        "--skip-init-check",
        action="store_true",
        help="bringup/smoke bitstreams without full weight ROM",
    )
    pg.add_argument(
        "--init-netlist",
        type=Path,
        default=None,
        help="nextpnr JSON used to decode LUT INIT (default: chip_routed.json beside bit)",
    )
    pg.add_argument("--bit", type=Path, required=True)
    pg.add_argument("--board", choices=["nexys_video", "ac701"], default="nexys_video")

    args = p.parse_args()
    {
        "identify": cmd_identify,
        "probe": cmd_probe,
        "mock-test": cmd_mock_test,
        "test": cmd_test,
        "benchmark": cmd_benchmark,
        "watchdog": cmd_watchdog,
        "program": cmd_program,
    }[args.cmd](args)


if __name__ == "__main__":
    main()