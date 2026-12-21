#!/usr/bin/env python3
"""Re-apply v2 integrity fields to committed PILOT7 receipts (in-tree results/)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from eval.experiment_integrity import annotate_pilot7_invalid_receipt  # noqa: E402
from eval.receipts import validate_receipt  # noqa: E402


def main() -> None:
    patterns = (
        "p_storage_P8_*_s1_pilot7_c6.json",
    )
    for pattern in patterns:
        for path in sorted((ROOT / "results").glob(pattern)):
            doc = json.loads(path.read_text())
            updated = annotate_pilot7_invalid_receipt(doc)
            validate_receipt(updated, path=path)
            path.write_text(json.dumps(updated, indent=2) + "\n")
            print(path, "fit_eligible=", updated.get("fit_eligible"), updated.get("fit_rejection_reason"))


if __name__ == "__main__":
    main()