#!/usr/bin/env python3
"""Re-stamp partition and fit_eligible on existing receipts (no EDA re-run)."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from eval.experiment_integrity import apply_integrity_fields  # noqa: E402
from eval.receipts import validate_receipt  # noqa: E402
from eval.s0_matrix import resolve_partition  # noqa: E402


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--glob", default="results/p_storage_*_t2_clean_v1.json")
    ap.add_argument("--image-id", default="T2")
    args = ap.parse_args()
    paths = sorted(ROOT.glob(args.glob))
    for path in paths:
        doc = json.loads(path.read_text())
        if doc.get("image_id") != args.image_id:
            continue
        p = int(doc["read_parallelism_p"])
        part = resolve_partition(image_id=args.image_id, p=p)
        doc["partition"] = part
        doc["fit_rejection_reason"] = None
        run_guess = (
            ROOT
            / "runs/fpga/p_storage"
            / f"P{p}_{doc['storage_style']}"
            / f"seed-{doc['seed']['implementation']}"
            / "t2_clean_v1"
        )
        updated = apply_integrity_fields(doc, out_dir=run_guess if run_guess.is_dir() else None)
        path.write_text(json.dumps(updated, indent=2) + "\n")
        validate_receipt(json.loads(path.read_text()), path=path)
        print(path.name, part, updated["fit_eligible"])


if __name__ == "__main__":
    main()