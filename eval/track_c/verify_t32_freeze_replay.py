#!/usr/bin/env python3
"""Replay T32 frozen predictions from fit anchor ce734aa (no T32 calibration rows).

CI gate (ADR-116): committed freeze stays canonical ``c6cfb23b…`` / ``ad7e0db…``; cross-host
replay accepts only two empirically established full (model_digest, bundle_digest) pairs with
identical rounded-model digest and prediction absolute error ≤ 2×10⁻¹² (rtol=0), plus identical
downstream policy selections. Single-thread BLAS, ``OPENBLAS_CORETYPE=Zen3``, ``NPY_DISABLE_CPU_FEATURES``;
``python:3.12-bookworm``. No retry-until-pass.
"""

from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Any

from eval.track_c.analysis import load_t2_clean_replication
from eval.track_c.t32_replay_contract import (
    COMMITTED_BUNDLE_SHA256,
    COMMITTED_MODEL_DIGEST_SHA256,
    ROUNDED_MODEL_DIGEST_SHA256,
    classify_replay_pair,
    compare_policy_selections,
    compare_predictions_to_committed,
    verify_committed_freeze_payload,
)
from eval.track_c.t32_rounded_model_digest import rounded_model_digest_sha256_from_dict
from eval.track_c.tournament import seed_swing_table

ROOT = Path(__file__).resolve().parents[2]
COMMITTED_FREEZE = (
    ROOT / "paper" / "track_c" / "preregistered" / "tournament_predictions_t32_sealed.json"
)
FIT_ANCHOR_FULL = "ce734aab4c63e5a3ad3ce082165f3102014457c2"
FIT_ANCHOR_SHORT = "ce734aa"
EXPECTED_CALIBRATION_ROW_COUNT = 64
EXPECTED_CALIBRATION_POOL_BYTES_SHA256 = (
    "c3e7ef55e2d15013fe92b2b78b5b60856d0349bcec6137eb841cfe68df23b3e4"
)
WITHDRAWN_EPHEMERAL_BUNDLE = (
    "9ad4d4f64e511ef3e177a695d0bf1d88635d8d2d329a7f389387cef48b17c574"
)

# Back-compat aliases for probes and tests (committed artifact digests).
EXPECTED_BUNDLE_SHA256 = COMMITTED_BUNDLE_SHA256
EXPECTED_MODEL_DIGEST_SHA256 = COMMITTED_MODEL_DIGEST_SHA256


def _bundle_sha256(doc: dict) -> str:
    payload = {k: v for k, v in doc.items() if k != "bundle_sha256"}
    return hashlib.sha256(
        json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    ).hexdigest()


def _git_rev_parse(ref: str) -> str:
    out = subprocess.check_output(
        ["git", "rev-parse", ref],
        cwd=ROOT,
        stderr=subprocess.STDOUT,
        text=True,
    ).strip()
    return out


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


_OPENBLAS_CORETYPE_PIN = "Zen3"
_NPY_DISABLE_AVX512_FEATURES = (
    "AVX512F,AVX512CD,AVX512_SKX,AVX512_CLX,AVX512_CNL,AVX512_ICL,AVX512_SPR,"
    "AVX512_BF16,AVX512_VBMI,AVX512_VBMI2,AVX512_VNNI,AVX512_BITALG,"
    "AVX512_VPOPCNTDQ,AVX512_IFMA,AVX512_VP2INTERSECT"
)


def deterministic_replay_env() -> dict[str, str]:
    env = _single_thread_blas_env()
    env["PYTHONHASHSEED"] = "0"
    env["OPENBLAS_CORETYPE"] = _OPENBLAS_CORETYPE_PIN
    env["NPY_DISABLE_CPU_FEATURES"] = _NPY_DISABLE_AVX512_FEATURES
    return env


def apply_deterministic_replay_env() -> None:
    for key, value in deterministic_replay_env().items():
        os.environ[key] = value


def _subprocess_env(worktree: Path) -> dict[str, str]:
    env = {k: v for k, v in os.environ.items() if k not in ("PYTHONPATH", "PYTHONHOME")}
    env["PYTHONPATH"] = str(worktree)
    env.update(deterministic_replay_env())
    return env


def _replay_python_cmd(script: str) -> list[str]:
    core = [sys.executable, "-c", script]
    taskset = shutil.which("taskset")
    if taskset:
        return [taskset, "-c", "0", *core]
    return core


def _worktree_replay(*, anchor: str) -> tuple[dict[str, Any], dict[str, Any], Path]:
    worktree = ROOT / ".worktrees" / f"t32-freeze-replay-{anchor[:12]}"
    if worktree.is_dir():
        subprocess.run(
            ["git", "worktree", "remove", "--force", str(worktree)],
            cwd=ROOT,
            check=False,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    worktree.parent.mkdir(parents=True, exist_ok=True)
    subprocess.check_call(
        ["git", "worktree", "add", "--detach", str(worktree), anchor],
        cwd=ROOT,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    anchor_results = worktree / "results"
    if not anchor_results.is_dir():
        raise SystemExit(f"missing results/ in fit anchor worktree: {anchor_results}")
    try:
        env = _subprocess_env(worktree)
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
if pool_hash != {EXPECTED_CALIBRATION_POOL_BYTES_SHA256!r}:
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
            cwd=worktree,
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
    finally:
        subprocess.run(
            ["git", "worktree", "remove", "--force", str(worktree)],
            cwd=ROOT,
            check=False,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        if worktree.parent.is_dir() and not any(worktree.parent.iterdir()):
            shutil.rmtree(worktree.parent, ignore_errors=True)


def verify_replay_contract(
    committed: dict[str, Any],
    replayed: dict[str, Any],
    model_dict: dict[str, Any],
    *,
    results_dir: Path,
    extra_replay_pairs: frozenset[tuple[str, str]] | None = None,
    prediction_numeric_atol: float | None = None,
) -> dict[str, str]:
    verify_committed_freeze_payload(committed)
    model_digest = str(replayed.get("model_digest_sha256") or "")
    bundle_sha256 = str(replayed.get("bundle_sha256") or "")
    variant = classify_replay_pair(
        model_digest, bundle_sha256, extra_pairs=extra_replay_pairs
    )
    rounded = rounded_model_digest_sha256_from_dict(model_dict)
    if rounded != ROUNDED_MODEL_DIGEST_SHA256:
        raise SystemExit(
            f"rounded_model_digest_sha256 {rounded} != expected {ROUNDED_MODEL_DIGEST_SHA256}"
        )
    compare_predictions_to_committed(
        committed.get("predictions") or [],
        replayed.get("predictions") or [],
        numeric_atol=prediction_numeric_atol,
    )
    swing_by_p = seed_swing_table(load_t2_clean_replication(results_dir))
    compare_policy_selections(
        committed.get("predictions") or [],
        replayed.get("predictions") or [],
        swing_by_p=swing_by_p,
    )
    return {"replay_variant": variant, "rounded_model_digest_sha256": rounded}


def verify() -> dict[str, object]:
    anchor = _git_rev_parse(FIT_ANCHOR_SHORT)
    if not anchor.startswith(FIT_ANCHOR_FULL[:12]):
        raise SystemExit(f"unexpected anchor ref: {anchor}")
    if not COMMITTED_FREEZE.is_file():
        raise SystemExit(f"missing committed freeze: {COMMITTED_FREEZE}")
    committed = json.loads(COMMITTED_FREEZE.read_text())
    if committed.get("bundle_sha256") == WITHDRAWN_EPHEMERAL_BUNDLE:
        raise SystemExit("committed freeze still uses withdrawn 9ad4d4f bundle")

    replayed, model_dict, results_dir = _worktree_replay(anchor=anchor)
    contract = verify_replay_contract(
        committed, replayed, model_dict, results_dir=results_dir
    )
    return {
        "fit_anchor": anchor,
        "bundle_sha256": committed.get("bundle_sha256"),
        "replay_model_digest_sha256": replayed.get("model_digest_sha256"),
        "replay_bundle_sha256": replayed.get("bundle_sha256"),
        "calibration_results_dir": str(results_dir),
        "t32_rows_in_calibration": 0,
        "withdrawn_ephemeral_bundle": WITHDRAWN_EPHEMERAL_BUNDLE,
        **contract,
    }


def main() -> None:
    apply_deterministic_replay_env()
    summary = verify()
    print(json.dumps({"status": "ok", **summary}, indent=2))


if __name__ == "__main__":
    main()