#!/usr/bin/env python3
"""Yosys LUT6 delta vs frozen 0a5d430 for T16 P8/P64 LOGIC + INIT-S."""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
BASE_SHA = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
CELLS = (
    ("t16", 8, "logic"),
    ("t16", 64, "logic"),
    ("t16", 8, "init_s"),
    ("t16", 64, "init_s"),
)
YOSYS = "/home/ubuntu/taalas-ws/yosys-nix/bin/yosys"
OUT = ROOT / "results/matched_v2/qualification/wp02_prototype_lut_delta.json"


def lut6_from_cell(cell_dir: Path) -> int:
    from fpga.parse_xilinx_stat import load_cells

    cells, _ = load_cells(cell_dir)
    return int(cells.get("LUT6", 0))


def synth_one(image: str, p: int, family: str) -> Path:
    from fpga.matched_v2.generator.emit_cell import emit_one_cell

    cell_dir = ROOT / "results/matched_v2/synth/prototype_delta" / f"{image}_P{p}_{family}"
    if not (cell_dir / "cell_meta.json").is_file():
        emit_one_cell(image=image, p=p, family=family, out_dir=cell_dir, source_commit="prototype")
    manifest = cell_dir / "synthesis_manifest.json"
    ys = cell_dir / "synth.ys"
    subprocess.run(
        [
            sys.executable,
            str(ROOT / "fpga/matched_v2/generator/write_synth_ys.py"),
            "--manifest",
            str(manifest),
            "--out",
            str(ys),
        ],
        cwd=ROOT,
        check=True,
    )
    log = (cell_dir / "yosys.log").open("w")
    subprocess.run([YOSYS, "synth.ys"], cwd=cell_dir, check=True, stdout=log, stderr=subprocess.STDOUT)
    log.close()
    return cell_dir


def baseline_lut6(image: str, p: int, family: str) -> int:
    blob = json.loads(
        (
            ROOT / "results/matched_v2/synth/synth_matrix_results.json"
        ).read_text()
    )
    for row in blob:
        if row.get("image") == image and row.get("p") == p and row.get("family") == family:
            return int(row.get("rollup", {}).get("LUT6", -1))
    return -1


def main() -> int:
  rows = []
  for image, p, family in CELLS:
      cell_dir = synth_one(image, p, family)
      new_lut = lut6_from_cell(cell_dir)
      old_lut = baseline_lut6(image, p, family)
      rows.append(
          {
              "image": image,
              "p": p,
              "family": family,
              "lut6_baseline_0a5d430": old_lut,
              "lut6_prototype": new_lut,
              "delta_lut6": new_lut - old_lut if old_lut >= 0 and new_lut >= 0 else None,
              "cell_dir": str(cell_dir.relative_to(ROOT)),
          }
      )
  doc = {
      "label": "measured_eda",
      "baseline_git": BASE_SHA,
      "prototype_branch": "cursor/wp02-fatal-tag-illegal-read-222f",
      "yosys": "0.72",
      "cells": rows,
  }
  OUT.parent.mkdir(parents=True, exist_ok=True)
  OUT.write_text(json.dumps(doc, indent=2) + "\n")
  print(json.dumps(doc, indent=2))
  return 0


if __name__ == "__main__":
  sys.exit(main())