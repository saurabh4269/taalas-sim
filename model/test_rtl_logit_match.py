"""CI: bit-exact mask-ROM grids and chip logits when Verilator is installed."""

from __future__ import annotations

import json
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESULT = ROOT / "results" / "logit_bitexact_ci.json"


def main() -> None:
    py = sys.executable
    ckpt = ROOT / "model" / "checkpoint" / "model.safetensors"
    if not ckpt.is_file():
        raise SystemExit("missing checkpoint")
    out = {"verilator": shutil.which("verilator") is not None}
    subprocess.check_call([py, str(ROOT / "compile" / "compile_tiny.py")])
    if out["verilator"]:
        subprocess.check_call([py, str(ROOT / "fpga" / "emit_wmats.py")])
        subprocess.check_call([py, str(ROOT / "sim" / "run_sim.py")])
        out["grid_sim"] = json.loads((ROOT / "results" / "sim_bitexact.json").read_text())
        subprocess.check_call([py, str(ROOT / "fpga" / "gen_model.py")])
        if not (ROOT / "fpga" / "test_vectors" / "primary_once_upon.json").is_file():
            subprocess.check_call([py, str(ROOT / "fpga" / "gen_test_vectors.py")])
        subprocess.check_call([py, str(ROOT / "fpga" / "test_chip.py")])
        out["chip"] = "ok"
    else:
        out["note"] = "skipped RTL sim (install verilator for full check)"
    RESULT.write_text(json.dumps(out, indent=2) + "\n")
    print("logit_bitexact_ci ok")


if __name__ == "__main__":
    main()