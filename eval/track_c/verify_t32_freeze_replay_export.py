#!/usr/bin/env python3
"""T32 freeze replay for anonymised exports (no git worktree).

Uses anon_snapshots/t32_fit_anchor_<ce734aa>/ from tools/make_anon_export.sh.
The CI gate eval/track_c/verify_t32_freeze_replay.py is unchanged.
"""

from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
COMMITTED_FREEZE = (
    ROOT / "paper" / "track_c" / "preregistered" / "tournament_predictions_t32_sealed.json"
)
FIT_ANCHOR_FULL = "ce734aab4c63e5a3ad3ce082165f3102014457c2"
FIT_ANCHOR_SHORT = "ce734aa"
EXPECTED_BUNDLE_SHA256 = (
    "ad7e0db31957ea020bca7852e792277768bf30cb0d3ab7a8c1dbb63cef18df00"
)
EXPECTED_MODEL_DIGEST_SHA256 = (
    "c6cfb23bb462e7df4b9541381f61f73014a46e4c5aa9a6c973e34f47a1694497"
)
EXPECTED_CALIBRATION_ROW_COUNT = 64
# After export scrub (tools/anon_fit_anchor_hash_map.json); original CI hash is c3e7ef55…
EXPECTED_CALIBRATION_POOL_BYTES_SHA256_EXPORT = (
    "e8fa965dd876922b0011b0b2292d726828e1010d2b3e3dd7dddfc388b2bb2597"
)
MAP_FILE = ROOT / "tools" / "anon_fit_anchor_hash_map.json"


def _expected_calibration_pool_bytes_sha256() -> str:
    if MAP_FILE.is_file():
        doc = json.loads(MAP_FILE.read_text())
        return str(doc["calibration_pool_bytes_sha256_export"])
    return EXPECTED_CALIBRATION_POOL_BYTES_SHA256_EXPORT
WITHDRAWN_EPHEMERAL_BUNDLE = (
    "9ad4d4f64e511ef3e177a695d0bf1d88635d8d2d329a7f389387cef48b17c574"
)
SNAPSHOT = ROOT / "anon_snapshots" / f"t32_fit_anchor_{FIT_ANCHOR_SHORT}"


def _bundle_sha256(doc: dict) -> str:
    payload = {k: v for k, v in doc.items() if k != "bundle_sha256"}
    return hashlib.sha256(
        json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    ).hexdigest()


def _single_thread_blas_env() -> dict[str, str]:
    env: dict[str, str] = {}
    for key in (
        "OMP_NUM_THREADS",
        "OPENBLAS_NUM_THREADS",
        "MKL_NUM_THREADS",
        "VECLIB_MAXIMUM_THREADS",
        "NUMEXPR_NUM_THREADS",
        "BLIS_NUM_THREADS",
        "OMP_MAX_ACTIVE_LEVELS",
    ):
        env[key] = "1"
    env["OMP_DYNAMIC"] = "FALSE"
    env["OMP_WAIT_POLICY"] = "PASSIVE"
    env["MKL_DYNAMIC"] = "FALSE"
    return env


def _subprocess_env(anchor_root: Path) -> dict[str, str]:
    env = {k: v for k, v in os.environ.items() if k not in ("PYTHONPATH", "PYTHONHOME")}
    env["PYTHONPATH"] = str(anchor_root)
    env.update(_single_thread_blas_env())
    return env


def _replay_python_cmd(script: str) -> list[str]:
    core = [sys.executable, "-c", script]
    taskset = shutil.which("taskset")
    if taskset:
        return [taskset, "-c", "0", *core]
    return core


def _snapshot_replay() -> tuple[dict, Path]:
    anchor_root = SNAPSHOT
    if not anchor_root.is_dir():
        raise SystemExit(
            f"missing fit-anchor snapshot: {anchor_root} "
            "(re-export with tools/make_anon_export.sh)"
        )
    anchor_results = anchor_root / "results"
    if not anchor_results.is_dir():
        raise SystemExit(f"missing results/ in snapshot: {anchor_results}")
    env = _subprocess_env(anchor_root)
    script = f"""
import os
for _k, _v in {repr(_single_thread_blas_env())}.items():
    os.environ[_k] = _v
import hashlib
import json
from pathlib import Path
from eval.track_c.analysis import load_multi_image_calibration_pool
from eval.track_c.model import fit_production_model
from eval.track_c.tournament import freeze_mapper_predictions
from eval.track_c.sealed_cohorts import t32_clean_v1_workloads

results = Path({str(anchor_results)!r})
cal = load_multi_image_calibration_pool(results)
if any(str(r.get("image_id") or "").upper() == "T32" for r in cal):
    raise SystemExit("T32 rows present in multi_image calibration pool")
pool_hasher = hashlib.sha256()
for row in sorted(cal, key=lambda r: str(r.get("_path") or "")):
    pool_hasher.update(Path(row["_path"]).name.encode())
    pool_hasher.update(Path(row["_path"]).read_bytes())
pool_hash = pool_hasher.hexdigest()
if len(cal) != {EXPECTED_CALIBRATION_ROW_COUNT!r}:
    raise SystemExit(f"calibration row count {{len(cal)}}, expected {EXPECTED_CALIBRATION_ROW_COUNT}")
if pool_hash != {_expected_calibration_pool_bytes_sha256()!r}:
    raise SystemExit(f"calibration pool bytes hash {{pool_hash[:16]}}… mismatch")
model, _ = fit_production_model(cal)
doc, _ = freeze_mapper_predictions(
    model, t32_clean_v1_workloads(), cohort="t32_clean_v1_sealed"
)
doc["git_head"] = {FIT_ANCHOR_FULL!r}
print(json.dumps(doc))
"""
    out = subprocess.check_output(
        _replay_python_cmd(script),
        cwd=anchor_root,
        env=env,
        text=True,
        stderr=subprocess.STDOUT,
    )
    doc = json.loads(out.strip().splitlines()[-1])
    doc["bundle_sha256"] = _bundle_sha256(doc)
    return doc, anchor_results


def verify() -> dict[str, object]:
    if not COMMITTED_FREEZE.is_file():
        raise SystemExit(f"missing committed freeze: {COMMITTED_FREEZE}")
    committed = json.loads(COMMITTED_FREEZE.read_text())
    if committed.get("bundle_sha256") == WITHDRAWN_EPHEMERAL_BUNDLE:
        raise SystemExit("committed freeze still uses withdrawn 9ad4d4f bundle")

    replayed, results_dir = _snapshot_replay()
    if replayed.get("model_digest_sha256") != committed.get("model_digest_sha256"):
        raise SystemExit(
            "replay model_digest_sha256 mismatch: "
            f"{replayed.get('model_digest_sha256')} vs committed "
            f"{committed.get('model_digest_sha256')}"
        )
    if replayed["bundle_sha256"] != EXPECTED_BUNDLE_SHA256:
        raise SystemExit(
            f"replay bundle mismatch: {replayed['bundle_sha256'][:16]}… "
            f"expected {EXPECTED_BUNDLE_SHA256[:16]}…"
        )
    if committed.get("bundle_sha256") != EXPECTED_BUNDLE_SHA256:
        raise SystemExit(f"committed bundle mismatch: {committed.get('bundle_sha256')}")

    key_fields = (
        "image_id",
        "read_parallelism_p",
        "storage_style",
        "slice_lutx",
        "ramb36_equiv",
        "slice_ffx",
        "routed_fmax_mhz",
    )

    def _norm(rows: list[dict]) -> list[tuple]:
        out = []
        for row in rows:
            out.append(tuple(row.get(f) for f in key_fields))
        return sorted(out)

    if _norm(replayed["predictions"]) != _norm(committed["predictions"]):
        raise SystemExit("replayed predictions differ from committed freeze JSON")

    return {
        "fit_anchor": FIT_ANCHOR_FULL,
        "bundle_sha256": EXPECTED_BUNDLE_SHA256,
        "calibration_results_dir": str(results_dir),
        "t32_rows_in_calibration": 0,
        "export_mode": True,
        "snapshot_dir": str(SNAPSHOT),
    }


def main() -> None:
    summary = verify()
    print(json.dumps({"status": "ok", **summary}, indent=2))


if __name__ == "__main__":
    main()