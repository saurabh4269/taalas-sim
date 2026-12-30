#!/usr/bin/env python3
"""Replay T32 frozen predictions from fit anchor ce734aa (no T32 calibration rows).

CI gate: committed freeze must match deterministic regeneration from multi_image
calibration on results/ at fit anchor ce734aa using eval code at that commit. Blinding is replay-based,
not timestamped preregistration (freeze commit post-dates sealed receipts on main).

Requires single-thread BLAS, ``OPENBLAS_CORETYPE=Zen3``, and ``NPY_DISABLE_CPU_FEATURES``
(AVX-512 off) in parent and ce734aa subprocess. CI: ``python:3.12-bookworm`` (ADR-116).
``OPENBLAS_CORETYPE=Haswell`` on GHA forced digest **8886a342…** on all parallel shards;
**AMD EPYC 7763** hosts stay on **8886…** even with Zen3+NPY.
Do not add retry-until-pass.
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
EXPECTED_CALIBRATION_POOL_BYTES_SHA256 = (
    "c3e7ef55e2d15013fe92b2b78b5b60856d0349bcec6137eb841cfe68df23b3e4"
)
WITHDRAWN_EPHEMERAL_BUNDLE = (
    "9ad4d4f64e511ef3e177a695d0bf1d88635d8d2d329a7f389387cef48b17c574"
)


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
    """Overwrite thread and dynamic-BLAS knobs (do not use setdefault)."""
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


# NumPy dispatcher: disable AVX-512 variants so host SKUs do not pick different loops.
# OPENBLAS_CORETYPE=Haswell on GHA (52826187131) → 20/20 digest 8886a342… (not canonical).
# NPY-only (969201e / 52828851018) → 15/20 c6cfb23b…; failures are all AMD EPYC 7763 → 8886a342….
_OPENBLAS_CORETYPE_PIN = "Zen3"
_NPY_DISABLE_AVX512_FEATURES = (
    "AVX512F,AVX512CD,AVX512_SKX,AVX512_CLX,AVX512_CNL,AVX512_ICL,AVX512_SPR,"
    "AVX512_BF16,AVX512_VBMI,AVX512_VBMI2,AVX512_VNNI,AVX512_BITALG,"
    "AVX512_VPOPCNTDQ,AVX512_IFMA,AVX512_VP2INTERSECT"
)


def deterministic_replay_env() -> dict[str, str]:
    """Environment for ce734aa worktree replay (single-thread BLAS, stable hash seed)."""
    env = _single_thread_blas_env()
    env["PYTHONHASHSEED"] = "0"
    env["OPENBLAS_CORETYPE"] = _OPENBLAS_CORETYPE_PIN
    env["NPY_DISABLE_CPU_FEATURES"] = _NPY_DISABLE_AVX512_FEATURES
    return env


def apply_deterministic_replay_env() -> None:
    """Pin parent-process env before any NumPy import (probe / unit hook)."""
    for key, value in deterministic_replay_env().items():
        os.environ[key] = value


def _subprocess_env(worktree: Path) -> dict[str, str]:
    env = {k: v for k, v in os.environ.items() if k not in ("PYTHONPATH", "PYTHONHOME")}
    # eval + fpga must both resolve inside the fit-anchor worktree.
    env["PYTHONPATH"] = str(worktree)
    env.update(deterministic_replay_env())
    return env


def _replay_python_cmd(script: str) -> list[str]:
    core = [sys.executable, "-c", script]
    taskset = shutil.which("taskset")
    if taskset:
        return [taskset, "-c", "0", *core]
    return core


def _worktree_replay(*, anchor: str) -> tuple[dict, Path]:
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
if pool_hash != {EXPECTED_CALIBRATION_POOL_BYTES_SHA256!r}:
    raise SystemExit(f"calibration pool bytes hash {{pool_hash[:16]}}… mismatch")
model, _ = fit_production_model(cal)
from eval.track_c.tournament import _model_digest
digest = _model_digest(model)
doc, _ = freeze_mapper_predictions(
    model, t32_clean_v1_workloads(), cohort="t32_clean_v1_sealed"
)
doc["git_head"] = {FIT_ANCHOR_FULL!r}
print(json.dumps(doc))
"""
        out = subprocess.check_output(
            _replay_python_cmd(script),
            cwd=worktree,
            env=env,
            text=True,
            stderr=subprocess.STDOUT,
        )
        doc = json.loads(out.strip().splitlines()[-1])
        doc["bundle_sha256"] = _bundle_sha256(doc)
        return doc, anchor_results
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


def verify() -> dict[str, object]:
    anchor = _git_rev_parse(FIT_ANCHOR_SHORT)
    if not anchor.startswith(FIT_ANCHOR_FULL[:12]):
        raise SystemExit(f"unexpected anchor ref: {anchor}")
    if not COMMITTED_FREEZE.is_file():
        raise SystemExit(f"missing committed freeze: {COMMITTED_FREEZE}")
    committed = json.loads(COMMITTED_FREEZE.read_text())
    if committed.get("bundle_sha256") == WITHDRAWN_EPHEMERAL_BUNDLE:
        raise SystemExit("committed freeze still uses withdrawn 9ad4d4f bundle")

    replayed, results_dir = _worktree_replay(anchor=anchor)
    if replayed.get("model_digest_sha256") != committed.get("model_digest_sha256"):
        raise SystemExit(
            "replay model_digest_sha256 mismatch: "
            f"{replayed.get('model_digest_sha256')} vs committed "
            f"{committed.get('model_digest_sha256')}"
        )
    if replayed["bundle_sha256"] != EXPECTED_BUNDLE_SHA256:
        raise SystemExit(
            f"replay bundle mismatch: {replayed['bundle_sha256'][:16]}… "
            f"expected {EXPECTED_BUNDLE_SHA256[:16]}… "
            f"(n_calibration replayed={replayed.get('n_calibration')}, "
            f"committed={committed.get('n_calibration')})"
        )
    if committed.get("bundle_sha256") != EXPECTED_BUNDLE_SHA256:
        raise SystemExit(
            f"committed bundle mismatch: {committed.get('bundle_sha256')}"
        )

    # Compare prediction payloads (order-stable list equality).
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
            out.append(
                tuple(row.get(f) for f in key_fields)
            )
        return sorted(out)

    if _norm(replayed["predictions"]) != _norm(committed["predictions"]):
        raise SystemExit("replayed predictions differ from committed freeze JSON")

    return {
        "fit_anchor": anchor,
        "bundle_sha256": EXPECTED_BUNDLE_SHA256,
        "calibration_results_dir": str(results_dir),
        "t32_rows_in_calibration": 0,
        "withdrawn_ephemeral_bundle": WITHDRAWN_EPHEMERAL_BUNDLE,
    }


def main() -> None:
    apply_deterministic_replay_env()
    summary = verify()
    print(json.dumps({"status": "ok", **summary}, indent=2))


if __name__ == "__main__":
    main()