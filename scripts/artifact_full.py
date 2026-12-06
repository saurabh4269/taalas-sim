#!/usr/bin/env python3
"""Driver for heavy box runs (docs/box-run-queue.md). Prints plan; optional --run."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "fpga"))
sys.path.insert(0, str(SCRIPTS))

from box_queue.steps import STEPS  # noqa: E402
from receipt_lib import run_stage  # noqa: E402

# Expected resource envelope (honest labels; box measurements from AGENTS.md).
HEAVY_STEPS = [
    {
        "id": "artix_rom_lut_route",
        "command": ["fpga/box_queue/run_artix_rom.sh", "lut", "route"],
        "wall": "≤10 h (PN_TIMEOUT cap)",
        "ram": "~12–15 GB peak during Yosys on full core; one job at a time",
        "output": "results/artix_rom_lut.json",
    },
    {
        "id": "pack_matrix_seq_vcc",
        "command": ["fpga/box_queue/run_pack_matrix.sh", "seq_vcc"],
        "wall": "minutes to 1 h (pack-only)",
        "ram": "~4–8 GB",
        "output": "results/pack_matrix_seq_vcc.json",
    },
    {
        "id": "layer_L1_base_route",
        "command": ["fpga/box_queue/run_layers.sh", "L1_base_route"],
        "wall": "≤10 h (censored if cap)",
        "ram": "~12 GB",
        "output": "results/layer_L1_base_route.json",
    },
    {
        "id": "ecp5_gate_real",
        "command": ["fpga/box_queue/run_ecp5_gate.sh", "real"],
        "wall": "~1–3 h",
        "ram": "~4 GB",
        "output": "results/ecp5_gate_real.json",
    },
    {
        "id": "board_place",
        "command": ["fpga/box_queue/run_board.sh", "place"],
        "wall": "~1–2 h",
        "ram": "~8 GB",
        "output": "results/board_clock.json",
    },
    {
        "id": "slice_probe",
        "command": ["physical/run_slice_probe.sh", "slice"],
        "wall": "hours (LibreLane slice)",
        "ram": "~12 GB peak Yosys",
        "output": "results/hier_slice.json",
    },
]


def write_plan(dest: Path) -> None:
    doc = {
        "kind": "artifact-full-plan",
        "source": "docs/box-run-queue.md",
        "note": "Run on the EDA box after runs/fpga/full is archived. One EDA job at a time.",
        "layer_sweep_ids": [row["id"] for row in STEPS],
        "steps": HEAVY_STEPS,
    }
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(json.dumps(doc, indent=2) + "\n")
    print(dest)


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--write-plan", type=Path, default=ROOT / "results" / "artifact_full_plan.json")
    ap.add_argument("--run", choices=[s["id"] for s in HEAVY_STEPS], help="execute one heavy step (box only)")
    ap.add_argument("--list", action="store_true")
    args = ap.parse_args()
    if args.list or not args.run:
        write_plan(args.write_plan)
        for row in HEAVY_STEPS:
            print(f"- {row['id']}: {' '.join(row['command'])}  [{row['wall']}, {row['ram']}]")
        if not args.run:
            return
    row = next(s for s in HEAVY_STEPS if s["id"] == args.run)
    argv = [str(ROOT / row["command"][0]), *row["command"][1:]]
    rc = run_stage(
        f"artifact_full_{args.run}",
        ["bash", *argv],
        inputs=["model/checkpoint/train_meta.json", "toolchain/pins.json"],
        outputs=[(row["output"], "report")],
    )
    raise SystemExit(rc)


if __name__ == "__main__":
    main()