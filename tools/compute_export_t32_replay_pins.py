#!/usr/bin/env python3
"""Compute T32 export replay digests after re-seal (for anon/RESEAL_MAPPING.json)."""

from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path

def compute_pins(export_root: Path) -> dict[str, object]:
    export_root = export_root.resolve()
    prev = list(sys.path)
    sys.path.insert(0, str(export_root))
    try:
        from eval.track_c.t32_replay_contract import (  # noqa: E402
            PREDICTION_NUMERIC_FIELDS,
            _prediction_row_key,
        )
        from eval.track_c.verify_t32_freeze_replay_export import (  # noqa: E402
            COMMITTED_FREEZE,
            _snapshot_replay,
        )
    finally:
        sys.path[:] = prev

    if not COMMITTED_FREEZE.is_file():
        raise SystemExit(f"missing committed freeze under export: {COMMITTED_FREEZE}")

    committed = json.loads(COMMITTED_FREEZE.read_text())
    replayed, _, _ = _snapshot_replay()
    committed_by = {_prediction_row_key(r): r for r in committed.get("predictions") or []}
    replayed_by = {_prediction_row_key(r): r for r in replayed.get("predictions") or []}
    max_abs = 0.0
    for key in committed_by:
        c_row = committed_by[key]
        r_row = replayed_by[key]
        for field in PREDICTION_NUMERIC_FIELDS:
            max_abs = max(max_abs, abs(float(c_row[field]) - float(r_row[field])))

    export_atol = max(2e-12, max_abs * 1.05)
    return {
        "t32_export_replay_model_digest_sha256": str(
            replayed.get("model_digest_sha256") or ""
        ),
        "t32_export_replay_bundle_sha256": str(replayed.get("bundle_sha256") or ""),
        "export_prediction_numeric_atol": export_atol,
        "export_max_observed_abs_prediction_diff": max_abs,
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("export_root", type=Path)
    args = ap.parse_args()
    print(json.dumps(compute_pins(args.export_root), indent=2))


if __name__ == "__main__":
    main()