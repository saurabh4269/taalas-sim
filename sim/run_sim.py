"""Bit-exact Verilator check of the tiny model's mask-ROM grids.

One persistent ``layer_sim`` process per projection. The process cwd is
the bundle directory, because the generated ``$readmemh`` paths are
relative (``sim/<layer>/r*_c*.wpos.memh``). Signed int8 activations are
two unsigned passes, matching ``model.reference.signed_mvm``.

Attention, RMSNorm, RoPE, and the squared ReLU stay in Python. Token
text is produced by ``TinyModel.generate`` with the grid processes as
the matmul backend, then compared with the pure-Python integer model.
"""

from __future__ import annotations

import json
import os
import subprocess
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from model.reference import TinyModel, signed_mvm, unsigned_mvm

BUNDLE = ROOT / "runs" / "tiny" / "bundle"
SIM_ROOT = ROOT / "runs" / "sim"
HARNESS = Path(__file__).resolve().parent / "harness.cpp"
RESULT = ROOT / "results" / "sim_bitexact.json"
TEXT = ROOT / "results" / "sim_generation.txt"


def _verilator() -> str:
    return os.environ.get("VERILATOR", "verilator")


def _compile(layer: dict) -> Path:
    name = layer["layer"]
    work = SIM_ROOT / name
    obj = work / "obj"
    binary = obj / "layer_sim"
    if binary.is_file() and binary.stat().st_mtime > (BUNDLE / "bundle_manifest.json").stat().st_mtime:
        return binary
    work.mkdir(parents=True, exist_ok=True)
    wrapper = work / "layer_dut.sv"
    top = layer["top"]
    wrapper.write_text(
        "\n".join([
            "`default_nettype none",
            "module layer_dut (",
            "    input  logic       clk,",
            "    input  logic       rst_n,",
            "    input  logic [7:0] ui,",
            "    input  logic       act_wr,",
            "    input  logic       start,",
            "    output logic [7:0] result,",
            "    output logic       result_valid,",
            "    output logic       busy,",
            "    output logic       done",
            ");",
            f"    {top} u (",
            "        .clk(clk), .rst_n(rst_n), .ui(ui), .act_wr(act_wr), .start(start),",
            "        .result(result), .result_valid(result_valid), .busy(busy), .done(done)",
            "    );",
            "endmodule",
            "`default_nettype wire",
            "",
        ])
    )
    sources = [
        BUNDLE / "rtl" / "lib" / "cirom_grid_ctrl.sv",
        BUNDLE / "rtl" / "lib" / "cirom_array_beh.sv",
        BUNDLE / layer["afe"],
        BUNDLE / layer["top_file"],
        wrapper,
        HARNESS,
    ]
    cmd = [
        _verilator(), "--cc", "--exe", "--build",
        "-O1", "--x-assign", "fast", "--x-initial", "fast",
        "--unroll-count", "4096",
        "-Wno-fatal", "-Wno-WIDTHEXPAND", "-Wno-WIDTHTRUNC",
        "-Wno-UNUSEDSIGNAL", "-Wno-UNUSEDPARAM", "-Wno-UNOPTFLAT",
        "--build-jobs", "2",
        "--top-module", "layer_dut",
        "-o", "layer_sim",
        "--Mdir", str(obj),
        *[str(p) for p in sources],
        "-CFLAGS", "-O1",
    ]
    print(f"verilator {name} ({layer['n']}x{layer['m']})", flush=True)
    proc = subprocess.run(cmd, cwd=work, capture_output=True, text=True)
    if proc.returncode != 0 or not binary.is_file():
        log = work / "verilator.log"
        log.write_text(proc.stdout + "\n" + proc.stderr)
        tail = "\n".join((proc.stderr or proc.stdout).splitlines()[-40:])
        raise RuntimeError(f"verilator failed for {name} (see {log}):\n{tail}")
    return binary


class GridProc:
    def __init__(self, layer: dict, binary: Path):
        self.name = layer["layer"]
        self.n = int(layer["n"])
        self.m = int(layer["m"])
        err = SIM_ROOT / self.name / "sim.err"
        self._err = err.open("w")
        self.proc = subprocess.Popen(
            [str(binary), str(self.n), str(self.m)],
            cwd=BUNDLE,
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=self._err,
            text=True,
            bufsize=1,
        )
        self._send("PING")
        reply = self._read()
        if reply != "PONG":
            raise RuntimeError(f"{self.name} handshake got {reply!r}")

    def _send(self, line: str) -> None:
        assert self.proc.stdin is not None
        self.proc.stdin.write(line + "\n")
        self.proc.stdin.flush()

    def _read(self) -> str:
        assert self.proc.stdout is not None
        line = self.proc.stdout.readline()
        if not line:
            raise RuntimeError(f"{self.name} exited (see {SIM_ROOT / self.name / 'sim.err'})")
        return line.strip()

    def run(self, activation: np.ndarray) -> tuple[np.ndarray, int]:
        acts = np.asarray(activation, dtype=np.int64)
        if acts.shape != (self.n,):
            raise RuntimeError(f"{self.name}: activation {acts.shape} != {(self.n,)}")
        if np.any(acts < 0) or np.any(acts > 255):
            raise RuntimeError(f"{self.name}: activation outside 0..255")
        hexed = "".join(f"{int(v):02x}" for v in acts)
        self._send("LOAD " + hexed)
        line = self._read()
        if not line.startswith("OK "):
            raise RuntimeError(f"{self.name}: {line}")
        parts = line.split()
        cycles = int(parts[1])
        count = int(parts[2])
        values = np.asarray([int(x) for x in parts[3:]], dtype=np.int64)
        if count != self.m or values.shape != (self.m,):
            raise RuntimeError(f"{self.name}: got {values.shape}, expected {(self.m,)}")
        return values, cycles

    def close(self) -> None:
        if self.proc.poll() is None:
            try:
                self._send("QUIT")
                self._read()
            except Exception:
                pass
            self.proc.terminate()
        self._err.close()


def _check(name: str, got: np.ndarray, expect: np.ndarray) -> None:
    if not np.array_equal(got, expect):
        bad = np.flatnonzero(got != expect)
        i = int(bad[0])
        raise AssertionError(
            f"{name} mismatch at column {i}: rtl {int(got[i])} python {int(expect[i])} "
            f"({bad.size} columns)"
        )


def main() -> None:
    manifest_path = BUNDLE / "bundle_manifest.json"
    if not manifest_path.is_file():
        raise SystemExit(f"missing {manifest_path}; run compile/compile_tiny.py first")
    manifest = json.loads(manifest_path.read_text())
    if manifest["act_w"] != 8 or manifest["acc_w"] != 16:
        raise SystemExit("bundle is not the 8-bit / 16-bit grid this harness drives")

    model = TinyModel.from_checkpoint(ROOT / "model" / "checkpoint")
    rng = np.random.default_rng(7)
    layers = manifest["layers"]
    procs: dict[str, GridProc] = {}
    report_layers = []
    try:
        for layer in layers:
            binary = _compile(layer)
            proc = GridProc(layer, binary)
            procs[layer["layer"]] = proc
            weights = model.W[layer["layer"]]
            unsigned = rng.integers(0, 128, size=layer["n"])
            got_u, cyc_u = proc.run(unsigned)
            _check(layer["layer"] + " unsigned", got_u, unsigned_mvm(weights, unsigned))
            signed = rng.integers(-127, 128, size=layer["n"])
            pos = np.clip(signed, 0, None)
            neg = np.clip(-signed, 0, None)
            got_p, cyc_p = proc.run(pos)
            got_n, cyc_n = proc.run(neg)
            got_s = got_p - got_n
            _check(layer["layer"] + " signed", got_s, signed_mvm(weights, signed))
            report_layers.append({
                "layer": layer["layer"],
                "n": layer["n"],
                "m": layer["m"],
                "unsigned_cycles": cyc_u,
                "signed_pos_cycles": cyc_p,
                "signed_neg_cycles": cyc_n,
                "bit_exact": True,
            })
            print(f"bit-exact {layer['layer']}", flush=True)

        def backend(name: str, activation: np.ndarray) -> np.ndarray:
            q = np.asarray(activation, dtype=np.int64)
            pos = np.clip(q, 0, None)
            neg = np.clip(-q, 0, None)
            got = procs[name].run(pos)[0] - procs[name].run(neg)[0]
            _check(name + " trace", got, signed_mvm(model.W[name], q))
            return got

        acc_path = ROOT / "results" / "model_accuracy.json"
        if acc_path.is_file():
            acc = json.loads(acc_path.read_text())
            prompt = acc["generations"][0]["prompt"] + " "
            goal = None
        else:
            corpus = (ROOT / "model" / "corpus.txt").read_text()
            prompt = corpus.splitlines()[0] + "\n"
            goal = corpus[:120]
        python_text = model.generate(prompt, 64)
        model.backend = backend
        rtl_text = model.generate(prompt, 64)
        if rtl_text != python_text:
            raise AssertionError("RTL generation diverged from the integer reference")
        if goal is None:
            goal = rtl_text
        TEXT.write_text(rtl_text)
        report = {
            "bit_exact": True,
            "activation_passes": "signed int8 as two unsigned passes, each 0..127",
            "layers_checked": len(report_layers),
            "random_vectors_per_layer": {"unsigned_0_127": 1, "signed_-127_127": 1},
            "generation_tokens_checked": True,
            "generation_matches_integer_reference": True,
            "generation_matches_corpus_prefix": goal is not None and rtl_text == goal,
            "prompt": prompt,
            "generated": rtl_text,
            "layers": report_layers,
            "verilator": subprocess.check_output([_verilator(), "--version"], text=True).strip(),
        }
        RESULT.parent.mkdir(parents=True, exist_ok=True)
        RESULT.write_text(json.dumps(report, indent=2) + "\n")
        print("generated:", rtl_text.replace("\n", " / "))
        print(f"corpus prefix match: {rtl_text == goal}")
        print(f"wrote {RESULT}")
    finally:
        for proc in procs.values():
            proc.close()


if __name__ == "__main__":
    main()
