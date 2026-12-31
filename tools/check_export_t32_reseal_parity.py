#!/usr/bin/env python3
"""Record/check T32 export replay: re-sealed vs ce734aa unresealed bytes (max pred diff must be 0)."""

from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import sys
import tempfile
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def _predictions_digest(predictions: list[dict]) -> str:
    payload = json.dumps(predictions, sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(payload.encode("utf-8")).hexdigest()


def _fit_predictions_subprocess(
    export_root: Path, results_dir: Path, *, pool_hash_expected: str | None
) -> list[dict]:
    from eval.track_c.verify_t32_freeze_replay import deterministic_replay_env
    from eval.track_c.verify_t32_freeze_replay_export import (
        EXPECTED_CALIBRATION_ROW_COUNT,
        _replay_python_cmd,
    )

    env = {k: v for k, v in __import__("os").environ.items() if k not in ("PYTHONPATH", "PYTHONHOME")}
    env["PYTHONPATH"] = str(export_root)
    env.update(deterministic_replay_env())
    pool_check = ""
    if pool_hash_expected:
        pool_check = f"""
if pool_hash != {pool_hash_expected!r}:
    raise SystemExit(f"calibration pool bytes hash {{pool_hash[:16]}}… mismatch")
"""
    script = f"""
import os
for _k, _v in {repr(deterministic_replay_env())}.items():
    os.environ[_k] = _v
import hashlib
import json
from pathlib import Path
from eval.track_c.analysis import load_multi_image_calibration_pool
from eval.track_c.model import fit_production_model
from eval.track_c.tournament import freeze_mapper_predictions
from eval.track_c.sealed_cohorts import t32_clean_v1_workloads

results = Path({str(results_dir)!r})
cal = load_multi_image_calibration_pool(
    results, enforce_frozen_production_pool=False
)
if not cal:
    raise SystemExit("empty calibration pool")
pool_hasher = hashlib.sha256()
for row in sorted(cal, key=lambda r: str(r.get("_path") or "")):
    p = Path(row["_path"])
    pool_hasher.update(p.name.encode())
    pool_hasher.update(p.read_bytes())
pool_hash = pool_hasher.hexdigest()
if len(cal) != {EXPECTED_CALIBRATION_ROW_COUNT!r}:
    raise SystemExit(f"calibration row count {{len(cal)}}, expected {EXPECTED_CALIBRATION_ROW_COUNT}")
{pool_check}
model, _ = fit_production_model(cal)
doc, _ = freeze_mapper_predictions(
    model, t32_clean_v1_workloads(), cohort="t32_clean_v1_sealed"
)
print(json.dumps(doc["predictions"]))
"""
    out = subprocess.check_output(
        _replay_python_cmd(script),
        cwd=export_root,
        env=env,
        text=True,
        stderr=subprocess.STDOUT,
    )
    return json.loads(out.strip().splitlines()[-1])


def max_abs_prediction_diff(a: list[dict], b: list[dict]) -> float:
    from eval.track_c.t32_replay_contract import (
        PREDICTION_NUMERIC_FIELDS,
        _prediction_row_key,
    )

    am = {_prediction_row_key(r): r for r in a}
    bm = {_prediction_row_key(r): r for r in b}
    max_abs = 0.0
    for key in am:
        for field in PREDICTION_NUMERIC_FIELDS:
            max_abs = max(
                max_abs,
                abs(float(am[key][field]) - float(bm[key][field])),
            )
    return max_abs


def measure(export_root: Path, *, git_cwd: Path) -> dict[str, object]:
    export_root = export_root.resolve()
    snap = export_root / "anon_snapshots" / "t32_fit_anchor_ce734aa"
    resealed_results = snap / "results"
    if not resealed_results.is_dir():
        raise SystemExit(f"missing {resealed_results}")

    sys.path.insert(0, str(export_root))
    for mod in list(sys.modules):
        if mod.startswith("eval."):
            del sys.modules[mod]
    from eval.track_c.analysis import load_multi_image_calibration_pool

    rows = load_multi_image_calibration_pool(
        resealed_results, enforce_frozen_production_pool=False
    )
    basenames = sorted({Path(r["_path"]).name for r in rows})
    if not basenames:
        raise SystemExit("empty calibration pool in export snapshot")

    mapping_path = export_root / "anon" / "RESEAL_MAPPING.json"
    pool_hash_expected = None
    if mapping_path.is_file():
        pool_hash_expected = json.loads(mapping_path.read_text()).get(
            "calibration_pool_bytes_sha256_export"
        )

    resealed_pred = _fit_predictions_subprocess(
        export_root, resealed_results, pool_hash_expected=None
    )

    with tempfile.TemporaryDirectory() as td:
        u = Path(td)
        for name in basenames:
            raw = subprocess.check_output(
                ["git", "show", f"ce734aa:results/{name}"], cwd=git_cwd
            )
            (u / name).write_bytes(raw)
        unresealed_pred = _fit_predictions_subprocess(
            export_root, u, pool_hash_expected=None
        )

    max_diff = max_abs_prediction_diff(resealed_pred, unresealed_pred)
    if max_diff != 0.0:
        raise SystemExit(
            f"T32 re-seal changed predictions: max_abs_diff={max_diff} (expected 0)"
        )
    return {
        "export_t32_predictions_sha256": _predictions_digest(resealed_pred),
        "export_t32_reseal_prediction_max_abs_diff": max_diff,
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("export_root", type=Path)
    ap.add_argument(
        "--git-cwd",
        type=Path,
        default=ROOT,
        help="checkout with ce734aa available (maintainer/CI only)",
    )
    args = ap.parse_args()
    print(json.dumps(measure(args.export_root, git_cwd=args.git_cwd), indent=2))


if __name__ == "__main__":
    main()