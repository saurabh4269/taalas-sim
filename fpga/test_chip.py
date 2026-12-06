#!/usr/bin/env python3
"""Bit-exact chip_top_fpga against the Q16.16 twin and the float reference.

AXI is the proof. UART is the same one-token logits through the frame
0xA5, n_new, n_prompt, tokens. A second AXI prompt checks that returning
to the load state does not keep the previous sequence.
"""

from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.fixed import FixedModel
from model.reference import TinyModel

HERE = Path(__file__).resolve().parent
OBJ = ROOT / "runs" / "fpga" / "chip_obj"
BIN = OBJ / "chip_sim"


def build() -> None:
    OBJ.mkdir(parents=True, exist_ok=True)
    srcs = [
        HERE / "rtl" / "q16_div.sv",
        HERE / "rtl" / "q16_sqrt.sv",
        HERE / "rtl" / "uart_axis.sv",
        HERE / "rtl" / "weight_rom_mem.sv",
        HERE / "rtl" / "chip_core.sv",
        HERE / "rtl" / "chip_top_fpga.sv",
        HERE / "sim" / "chip_harness.cpp",
        HERE / "rtl" / "q16_funcs.svh",
    ]
    if BIN.is_file() and all(BIN.stat().st_mtime >= s.stat().st_mtime for s in srcs):
        return
    cmd = [
        "verilator", "--cc", "--exe", "--build",
        "-O3", "--x-assign", "fast", "--x-initial", "fast",
        "-Wno-fatal", "-Wno-WIDTHEXPAND", "-Wno-WIDTHTRUNC", "-Wno-UNOPTFLAT",
        "-Wno-BLKANDNBLK", "-Wno-INITIALDLY",
        "--build-jobs", "4",
        "--top-module", "chip_top_fpga",
        "-GCLKS_PER_BIT=4",
        "-o", "chip_sim",
        "--Mdir", str(OBJ),
        "+incdir+" + str(HERE / "rtl"),
        "+incdir+" + str(HERE / "gen"),
        str(HERE / "rtl" / "q16_div.sv"),
        str(HERE / "rtl" / "q16_sqrt.sv"),
        str(HERE / "rtl" / "uart_axis.sv"),
        str(HERE / "rtl" / "weight_rom_mem.sv"),
        str(HERE / "rtl" / "chip_core.sv"),
        str(HERE / "rtl" / "chip_top_fpga.sv"),
        str(HERE / "sim" / "chip_harness.cpp"),
        "-CFLAGS", "-O3",
    ]
    subprocess.check_call(cmd)


def run(cmd: str, n_new: int, ids: list[int]) -> tuple[int, list[list[int]]]:
    hex_tok = "".join(f"{i & 0xFF:02x}" for i in ids)
    proc = subprocess.run(
        [str(BIN)],
        input=f"{cmd} {n_new} {hex_tok}\nQUIT\n",
        text=True, capture_output=True,
    )
    if proc.returncode != 0:
        sys.stderr.write(proc.stdout)
        sys.stderr.write(proc.stderr)
        raise SystemExit(f"{cmd} failed ({proc.returncode})")
    lines = [ln for ln in proc.stdout.splitlines() if ln and not ln.startswith("BYE")]
    head = lines[0].split()
    if head[0] != "OK":
        raise SystemExit(proc.stdout + proc.stderr)
    cycles = int(head[1])
    nvec = int(head[2])
    vecs = []
    for ln in lines[1:1 + nvec]:
        vecs.append([int(x) for x in ln.split()])
    if len(vecs) != nvec:
        raise SystemExit(f"short output {len(vecs)} != {nvec}")
    print(f"{cmd} n_new={n_new} tokens={len(ids)} cycles={cycles}", file=sys.stderr)
    if proc.stderr:
        sys.stderr.write(proc.stderr)
    return cycles, vecs


def check(name: str, got: list[list[int]], exp: list[list[int]]) -> None:
    if len(got) != len(exp):
        raise SystemExit(f"{name} vector count {len(got)} vs {len(exp)}")
    for i, (a, b) in enumerate(zip(got, exp)):
        if a != b:
            for j, (x, y) in enumerate(zip(a, b)):
                if x != y:
                    raise SystemExit(f"{name} logit vec {i} lane {j}: rtl {x} ref {y}")
            raise SystemExit(f"{name} vec {i} length {len(a)} vs {len(b)}")


def greedy(model: TinyModel, prompt: str, vecs: list[list[int]], n_new: int) -> str:
    """Prompt tokens stay the prompt. New tokens are argmax of the logits
    that follow the last prompt token, which is every vector but the last."""
    ids = model.encode(prompt)
    fresh = vecs[len(ids) - 1:-1]
    if len(fresh) != n_new:
        raise SystemExit(f"expected {n_new} new tokens, got {len(fresh)}")
    for row in fresh:
        ids.append(max(range(len(row)), key=lambda i, row=row: row[i]))
    return model.decode(ids)


def load_golden_vectors(name: str) -> list[list[int]] | None:
    path = HERE / "test_vectors" / f"{name}.json"
    if not path.is_file():
        return None
    import json

    from model.golden_bind import assert_checkpoint_match, assert_weights_binding

    payload = json.loads(path.read_text())
    assert_checkpoint_match(payload, ROOT / "model" / "checkpoint")
    assert_weights_binding(payload, HERE / "gen" / "weights.hex")
    return [list(map(int, row)) for row in payload["logits_q16"]]


def expect(
    model: TinyModel,
    fixed: FixedModel,
    prompt: str,
    n_new: int,
    got: list[list[int]],
    name: str,
    *,
    golden_file: str | None = None,
) -> None:
    golden = load_golden_vectors(golden_file) if golden_file else None
    if golden is not None:
        check(name, got, golden)
    text, logits = fixed.run(prompt, n_new)
    check(name, got, logits)
    decoded = greedy(model, prompt, got, n_new)
    if decoded != text or decoded != model.generate(prompt, n_new):
        raise SystemExit(f"{name} text\n rtl {decoded!r}\n ref {text!r}")
    print(f"match {name}: {decoded!r}")


def _smoke_tokens(model: TinyModel) -> tuple[str, str]:
    """Single-character and two-character prompts that are always in-vocab."""
    letters = [c for c in model.itos if c.isalpha()]
    if not letters:
        raise SystemExit(f"no alphabetic symbols in vocab {model.itos!r}")
    one = letters[0]
    space = " " if " " in model.itos else letters[min(1, len(letters) - 1)]
    two = one + space
    return one, two


def main() -> None:
    if not (HERE / "gen" / "weights.hex").is_file():
        subprocess.check_call([sys.executable, str(HERE / "gen_model.py")])
    build()
    model = TinyModel.from_checkpoint(ROOT / "model" / "checkpoint")
    fixed = FixedModel(model)
    one, two = _smoke_tokens(model)

    # One process: AXI prompts, UART without harness reset between frames, multi-vector UART.
    tok_one = model.encode(one)[0]
    session = (
        f"AXI 0 {tok_one:02x}\n"
        f"AXI 0 {''.join(f'{i:02x}' for i in model.encode(two))}\n"
        f"UART 0 {tok_one:02x}\n"
        f"UART 0 {tok_one:02x}\n"
        f"UART 0 {tok_one:02x}\n"
        "QUIT\n"
    )
    proc = subprocess.run([str(BIN)], input=session, text=True, capture_output=True)
    if proc.returncode != 0:
        sys.stderr.write(proc.stdout)
        sys.stderr.write(proc.stderr)
        raise SystemExit(f"session failed ({proc.returncode})")
    blocks = []
    cur = None
    for ln in proc.stdout.splitlines():
        if ln.startswith("OK "):
            if cur:
                blocks.append(cur)
            cur = [ln]
        elif ln.startswith("BYE"):
            pass
        elif cur is not None:
            cur.append(ln)
    if cur:
        blocks.append(cur)
    if len(blocks) != 5:
        raise SystemExit(f"expected 5 results, got {len(blocks)}\n{proc.stdout}")

    def parse(block: list[str]) -> list[list[int]]:
        nvec = int(block[0].split()[2])
        vecs = [[int(x) for x in ln.split()] for ln in block[1:1 + nvec]]
        print(block[0], file=sys.stderr)
        return vecs

    expect(model, fixed, one, 0, parse(blocks[0]), f"AXI {one!r}")
    expect(model, fixed, two, 0, parse(blocks[1]), f"AXI {two!r}")
    expect(model, fixed, one, 0, parse(blocks[2]), f"UART {one!r}")
    expect(model, fixed, one, 0, parse(blocks[3]), f"UART rearm no-reset #1 {one!r}")
    expect(model, fixed, one, 0, parse(blocks[4]), f"UART rearm no-reset #2 {one!r}")

    # One UART request must stream every logit vector (not stop after lane 31).
    n_new_uart = 4
    _cyc, got_multi = run("UART", n_new_uart, model.encode(one))
    expect(model, fixed, one, n_new_uart, got_multi, f"UART multi-vector n_new={n_new_uart}")

    golden_prompt = "once upon a time "
    if all(c in model.stoi for c in golden_prompt):
        _cyc, got = run("AXI", 0, model.encode(golden_prompt))
        expect(
            model,
            fixed,
            golden_prompt,
            0,
            got,
            "AXI golden independent",
            golden_file="primary_once_upon",
        )

    from fpga.chip_prompts import chip_test_cases

    for prompt, n_new in chip_test_cases(model):
        _cyc, got = run("AXI", n_new, model.encode(prompt))
        expect(model, fixed, prompt, n_new, got, f"AXI {prompt!r} +{n_new}")

    default_prompt = "once upon a time"
    if not all(c in model.stoi for c in default_prompt):
        default_prompt = two
    if os.environ.get("CHIP_PROMPT"):
        prompt = os.environ["CHIP_PROMPT"]
        n_new = int(os.environ.get("CHIP_NEW", "16"))
        _cyc, got = run("AXI", n_new, model.encode(prompt))
        expect(model, fixed, prompt, n_new, got, f"AXI env {prompt!r} +{n_new}")
    print("chip ok")


if __name__ == "__main__":
    main()
