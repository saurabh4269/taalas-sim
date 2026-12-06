#!/usr/bin/env python3
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main() -> None:
    gen = ROOT / "fpga" / "gen_model.py"
    py = ROOT / ".venv/bin/python" if (ROOT / ".venv/bin/python").is_file() else sys.executable
    subprocess.check_call([str(py), str(gen), "--lut"], cwd=ROOT)
    subprocess.check_call([str(py), str(ROOT / "fpga" / "rom_integrity.py")], cwd=ROOT)
    print("rom integrity ok")


if __name__ == "__main__":
    main()