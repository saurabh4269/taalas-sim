#!/usr/bin/env python3
"""T32 freeze replay for anonymised exports (no git worktree).

Uses anon_snapshots/t32_fit_anchor_<ce734aa>/ from tools/make_anon_export.sh.
Replay validation follows ADR-116 via verify_replay_contract (two digest pairs,
atol 2e-12, rounded-model digest). Export calibration pool bytes are hash-pinned
(not scrubbed); expected digest from tools/anon_fit_anchor_hash_map.json or baked constant.
"""

from __future__ import annotations

import hashlib
import json
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Any

from eval.track_c.verify_t32_freeze_replay import (
    FIT_ANCHOR_FULL,
    WITHDRAWN_EPHEMERAL_BUNDLE,
    _bundle_sha256,
    apply_deterministic_replay_env,
    deterministic_replay_env,
    verify_replay_contract,
)

ROOT = Path(__file__).resolve().parents[2]
COMMITTED_FREEZE = (
    ROOT / "paper" / "track_c" / "preregistered" / "tournament_predictions_t32_sealed.json"
)
FIT_ANCHOR_SHORT = "ce734aa"
EXPECTED_CALIBRATION_ROW_COUNT = 64
EXPECTED_CALIBRATION_POOL_BYTES_SHA256_EXPORT = (
    "e4dd6e14d6a72e6da5ed430c1ee70df9158a0541fd6deb6226fdb28ba714177d"
)
MAP_FILE = ROOT / "tools" / "anon_fit_anchor_hash_map.json"
SNAPSHOT = ROOT / "anon_snapshots" / f"t32_fit_anchor_{FIT_ANCHOR_SHORT}"


def _export_replay_contract_options() -> tuple[
    frozenset[tuple[str, str]], float | None
]:
    reseal = ROOT / "anon" / "RESEAL_MAPPING.json"
    if not reseal.is_file():
        return frozenset(), None
    doc = json.loads(reseal.read_text())
    model = str(doc.get("t32_export_replay_model_digest_sha256") or "")
    bundle = str(doc.get("t32_export_replay_bundle_sha256") or "")
    if not model or not bundle:
        return frozenset(), None
    atol_raw = doc.get("export_prediction_numeric_atol")
    atol = float(atol_raw) if atol_raw is not None else None
    return frozenset({(model, bundle)}), atol


def _expected_calibration_pool_bytes_sha256() -> str:
    import os

    env_hash = os.environ.get("ANON_EXPORT_CALIBRATION_POOL_SHA256")
    if env_hash:
        return str(env_hash)
    reseal = ROOT / "anon" / "RESEAL_MAPPING.json"
    if reseal.is_file():
        doc = json.loads(reseal.read_text())
        export_hash = doc.get("calibration_pool_bytes_sha256_export")
        if export_hash:
            return str(export_hash)
    if MAP_FILE.is_file():
        doc = json.loads(MAP_FILE.read_text())
        return str(doc["calibration_pool_bytes_sha256_export"])
    return EXPECTED_CALIBRATION_POOL_BYTES_SHA256_EXPORT


def _replay_python_cmd(script: str) -> list[str]:
    core = [sys.executable, "-c", script]
    taskset = shutil.which("taskset")
    if taskset:
        return [taskset, "-c", "0", *core]
    return core


def _subprocess_env(anchor_root: Path) -> dict[str, str]:
    import os

    env = {k: v for k, v in os.environ.items() if k not in ("PYTHONPATH", "PYTHONHOME")}
    env["PYTHONPATH"] = str(anchor_root)
    env.update(deterministic_replay_env())
    return env


def _snapshot_replay() -> tuple[dict[str, Any], dict[str, Any], Path]:
    anchor_root = SNAPSHOT
    if not anchor_root.is_dir():
        raise SystemExit(
            f"missing fit-anchor snapshot: {anchor_root} "
            "(re-export with tools/make_anon_export.sh)"
        )
    anchor_results = anchor_root / "results"
    if not anchor_results.is_dir():
        raise SystemExit(f"missing results/ in snapshot: {anchor_results}")

    pool_hash_expected = _expected_calibration_pool_bytes_sha256()
    env = _subprocess_env(anchor_root)
    script = f"""
import os
for _k, _v in {repr(deterministic_replay_env())}.items():
    os.environ[_k] = _v
import hashlib
import json
from pathlib import Path
from eval.track_c.analysis import load_multi_image_calibration_pool
from eval.track_c.model import fit_production_model
from eval.track_c.tournament import freeze_mapper_predictions, _model_digest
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
if pool_hash != {pool_hash_expected!r}:
    raise SystemExit(f"calibration pool bytes hash {{pool_hash[:16]}}… mismatch")
model, _ = fit_production_model(cal)
digest = _model_digest(model)
doc, _ = freeze_mapper_predictions(
    model, t32_clean_v1_workloads(), cohort="t32_clean_v1_sealed"
)
doc["git_head"] = {FIT_ANCHOR_FULL!r}
doc["model_digest_sha256"] = digest
payload = {{k: v for k, v in doc.items() if k != "bundle_sha256"}}
doc["bundle_sha256"] = hashlib.sha256(
    json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
).hexdigest()
print(json.dumps({{"freeze_doc": doc, "model_dict": model.to_dict()}}))
"""
    out = subprocess.check_output(
        _replay_python_cmd(script),
        cwd=anchor_root,
        env=env,
        text=True,
        stderr=subprocess.STDOUT,
    )
    payload = json.loads(out.strip().splitlines()[-1])
    replayed = payload["freeze_doc"]
    model_dict = payload["model_dict"]
    recomputed_bundle = _bundle_sha256(replayed)
    if replayed.get("bundle_sha256") != recomputed_bundle:
        raise SystemExit("replayed bundle_sha256 does not match payload recompute")
    replayed["bundle_sha256"] = recomputed_bundle
    return replayed, model_dict, anchor_results


def verify() -> dict[str, object]:
    if not COMMITTED_FREEZE.is_file():
        raise SystemExit(f"missing committed freeze: {COMMITTED_FREEZE}")
    committed = json.loads(COMMITTED_FREEZE.read_text())
    if committed.get("bundle_sha256") == WITHDRAWN_EPHEMERAL_BUNDLE:
        raise SystemExit("committed freeze still uses withdrawn 9ad4d4f bundle")

    replayed, model_dict, results_dir = _snapshot_replay()
    extra_pairs, export_atol = _export_replay_contract_options()
    contract = verify_replay_contract(
        committed,
        replayed,
        model_dict,
        results_dir=results_dir,
        extra_replay_pairs=extra_pairs,
        prediction_numeric_atol=export_atol,
    )
    return {
        "fit_anchor": FIT_ANCHOR_FULL,
        "bundle_sha256": committed.get("bundle_sha256"),
        "replay_model_digest_sha256": replayed.get("model_digest_sha256"),
        "replay_bundle_sha256": replayed.get("bundle_sha256"),
        "calibration_results_dir": str(results_dir),
        "t32_rows_in_calibration": 0,
        "export_mode": True,
        "snapshot_dir": str(SNAPSHOT),
        "calibration_pool_bytes_sha256_export": _expected_calibration_pool_bytes_sha256(),
        **contract,
    }


def main() -> None:
    apply_deterministic_replay_env()
    summary = verify()
    print(json.dumps({"status": "ok", **summary}, indent=2))


if __name__ == "__main__":
    main()