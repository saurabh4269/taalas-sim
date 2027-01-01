#!/usr/bin/env python3
"""WP10 prospective protocol and prediction seals (no target EDA before prediction commit)."""

from __future__ import annotations

import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]

# Corrected matched_v2 prospective series (distinct from historical geometry_reuse_v1).
CORRECTED_COHORT = "geometry_reuse_corrected_v1"
WP02_ACCEPTANCE_COMMIT = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
WP02_ACCEPTANCE_RECORD_PATH = (
    ROOT / "results/matched_v2/qualification/wp02_acceptance_record.json"
)
# matched_v2/core directory names (storage_style `dist` → lutram).
CORE_FAMILY_BY_STORAGE_STYLE: dict[str, str] = {
    "bram": "bram",
    "dist": "lutram",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic_inferred": "logic",
}
HOLDOUT_IMAGE_ID = "B2Q"
HOLDOUT_PROJECTION = "b2_q"
HOLDOUT_LOGICAL_TRITS_SHA256 = (
    "076787d4b1a79186c0b05a748e3e1829c1edbda2bf90c075bb03dc8dbf3eb3d2"
)
PRIMARY_WEIGHTS_HEX_SHA256 = (
    "964fe29f262f415adea0e51d52a302c07aa4f73823d39e128db93652a3fcc03b"
)

OPENXC7_PIN = "openXC7/toolchain-nix@68a64b2137d6229599ae149f43c8dfa43235cd26"

WIDTHS_P_CORRECTED = (8, 64)
IMPLEMENTATION_SEEDS = (7, 13, 29)
STORAGE_STYLES = ("bram", "dist", "init_p", "init_s", "logic_inferred")
NON_LOGIC_STYLES = ("bram", "dist", "init_p", "init_s")

REFERENCE_IMAGE_ID = "T16"
REFERENCE_PROJECTION = "b0_q"
# Filled when corrected reference receipts exist; protocol names the rule only.
CORRECTED_REFERENCE_ATTEMPT_PLACEHOLDER = "matched_v2_core"

PROTOCOL_PATH = (
    ROOT / "results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_protocol.json"
)
PREDICTIONS_PATH = (
    ROOT
    / "results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_predictions.json"
)
PREDICTIONS_DRAFT_PATH = (
    ROOT
    / "results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_predictions_draft.json"
)
ANALYSIS_SCRIPT = ROOT / "eval/matched_v2/prospective/score_geometry_reuse_corrected.py"


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_file(path: Path) -> str:
    return sha256_bytes(path.read_bytes())


def canonical_json(obj: object) -> str:
    return json.dumps(obj, sort_keys=True, separators=(",", ":"))


def analysis_script_hash() -> str:
    if ANALYSIS_SCRIPT.is_file():
        return sha256_file(ANALYSIS_SCRIPT)
    # Protocol may reference script before first commit; use lib scorer hash as fallback.
    legacy = ROOT / "eval/score_geometry_reuse_v1.py"
    return sha256_file(legacy) if legacy.is_file() else "unverified"


def build_corrected_protocol_document(*, git_head: str | None = None) -> dict[str, Any]:
    """Stage 1: hypotheses, grid, baselines, exclusions — no numerical predictions."""
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    doc: dict[str, Any] = {
        "schema": "taalas-matched-v2-prospective-protocol-v1",
        "phase": "protocol",
        "status": "frozen",
        "cohort": CORRECTED_COHORT,
        "architecture_generation": "corrected_matched_v2",
        "created_at_utc": now,
        "release_sequence": {
            "stage_1_protocol": "This file (no numerical predictions).",
            "stage_2_predictions": (
                "geometry_reuse_corrected_v1_predictions.json committed only after "
                "corrected-source reference observations exist and before any "
                "corrected-target (B2Q) implementation receipts."
            ),
            "stage_3_target_eda": (
                "Target jobs gated until predictions seal sha256 is recorded and "
                "orchestrator confirms release."
            ),
        },
        "holdout_candidate": {
            "image_id": HOLDOUT_IMAGE_ID,
            "projection": HOLDOUT_PROJECTION,
            "n_trits": 16_384,
            "logical_trits_sha256": HOLDOUT_LOGICAL_TRITS_SHA256,
            "controller_weights_hex_sha256": PRIMARY_WEIGHTS_HEX_SHA256,
            "eligibility": (
                "Third qualifying 128×128 query projection from primary checkpoint; "
                "not previously used in p_storage/sealed implementation outcomes."
            ),
            "invalidation": (
                "Prior examination of this image's implementation outcomes voids "
                "prospective status; do not substitute another image after unfavorable results."
            ),
        },
        "hypotheses": {
            "H1_non_logic_packed_reuse": (
                "For BRAM, LUTRAM (dist), INIT-P, INIT-S at equal geometry on the "
                "corrected aligned implementation, B2Q packed slice_lutx, slice_ffx, "
                "and ramb36_equiv equal corrected-source T16 at the same (P, family, seed)."
            ),
            "H2_logic_content_sensitive": (
                "For logic_inferred, B2Q packed metrics do not exactly match corrected-source T16 "
                "at the same (P, family, seed)."
            ),
        },
        "implementation_grid": {
            "widths_p": list(WIDTHS_P_CORRECTED),
            "storage_styles": list(STORAGE_STYLES),
            "implementation_seeds": list(IMPLEMENTATION_SEEDS),
            "planned_attempts": len(WIDTHS_P_CORRECTED)
            * len(STORAGE_STYLES)
            * len(IMPLEMENTATION_SEEDS),
            "attempt_tag": CORRECTED_COHORT,
            "partition": "holdout_content",
            "clock_cohort": "OOC_100MHz",
            "device": "xc7a200t-sbg484-1",
            "toolchain_pin": OPENXC7_PIN,
        },
        "corrected_reference_rule": {
            "source_image_id": REFERENCE_IMAGE_ID,
            "source_projection": REFERENCE_PROJECTION,
            "source_attempt_tag": CORRECTED_REFERENCE_ATTEMPT_PLACEHOLDER,
            "receipt_glob": (
                "results/matched_v2/core/<family>/P<P>/s<seed>/T16/*.json"
            ),
            "forbidden_sources": [
                "historical t16_clean_v1 receipts for corrected-target scoring",
                "transferring numerical predictions across architecture generations",
            ],
            "non_logic_seed_fallback": (
                "If corrected-source receipt missing at seed 13/29 for (P, family), "
                "use corrected-source seed 7 at same (P, family) for packed metrics only "
                "(document in prediction row)."
            ),
            "logic_no_fallback": True,
        },
        "decision_baselines": {
            "always_recompute": "Run full implementation for B2Q; no reuse of source metrics.",
            "geometry_only_copy": (
                "Reuse all equal-geometry corrected-source packed metrics for every family "
                "(including LOGIC)."
            ),
            "family_only_rule": (
                "Reuse corrected-source packed metrics for bram, dist, init_p, init_s; "
                "always recompute logic_inferred."
            ),
            "prospective_primary": (
                "Preregistered family-aware geometry reuse (H1/H2) scored against "
                "corrected-source receipts."
            ),
        },
        "pass_fail": {
            "scored_metrics": ["slice_lutx", "slice_ffx", "ramb36_equiv"],
            "metric_source": "routed_physical_bels when route_completed else ineligible",
            "non_logic_rule": "exact equality to sealed prediction triplet",
            "logic_rule": "observed triplet must differ from corrected-source reference",
            "eligibility": [
                "route_completed",
                "wire_overuse==0",
                "datapath_gate_ok",
                f"attempt {CORRECTED_COHORT}",
                f"image_id {HOLDOUT_IMAGE_ID}",
                "corrected aligned implementation closure",
            ],
            "excluded_from_pass_fail": [
                "routed_fmax_mhz",
                "occupied_lut_positions",
                "functional_streaming_equivalence",
            ],
        },
        "predictions_policy": {
            "included_in_this_file": False,
            "predictions_artifact": str(
                PREDICTIONS_PATH.relative_to(ROOT)
            ),
            "requires_corrected_source_observations": True,
        },
        "analysis_script": str(ANALYSIS_SCRIPT.relative_to(ROOT)),
        "analysis_script_sha256": analysis_script_hash(),
        "target_output_roots": {
            "runs": "results/matched_v2/prospective/runs/",
            "score": "results/matched_v2/prospective/score/",
        },
        "historical_series_note": (
            "preregistered/geometry_reuse_v1.json is a distinct historical-architecture "
            "bundle; it does not authorize corrected-target execution."
        ),
    }
    if git_head:
        doc["protocol_git_head"] = git_head
    digest = sha256_bytes(canonical_json(doc).encode())
    doc["protocol_sha256"] = digest
    return doc


def write_corrected_protocol(path: Path | None = None) -> Path:
    import subprocess

    path = path or PROTOCOL_PATH
    path.parent.mkdir(parents=True, exist_ok=True)
    head = subprocess.check_output(
        ["git", "rev-parse", "HEAD"], cwd=ROOT, text=True
    ).strip()
    doc = build_corrected_protocol_document(git_head=head)
    path.write_text(json.dumps(doc, indent=2) + "\n")
    (path.parent / f"{path.stem}.sha256").write_text(doc["protocol_sha256"] + "\n")
    return path


def load_protocol(path: Path = PROTOCOL_PATH) -> dict[str, Any]:
    return json.loads(path.read_text())


def load_wp02_acceptance_record(
    path: Path = WP02_ACCEPTANCE_RECORD_PATH,
) -> dict[str, Any]:
    if not path.is_file():
        raise SystemExit(f"missing WP02 acceptance record {path}")
    doc = json.loads(path.read_text())
    if doc.get("git_head") != WP02_ACCEPTANCE_COMMIT:
        raise SystemExit(
            f"WP02 record git_head {doc.get('git_head')!r} != "
            f"pinned {WP02_ACCEPTANCE_COMMIT}"
        )
    return doc


def core_receipt_dir(
    root: Path, *, family: str, p: int, seed: int, image_id: str = REFERENCE_IMAGE_ID
) -> Path:
    return (
        root
        / "results/matched_v2/core"
        / family
        / f"P{p}"
        / f"s{seed}"
        / image_id
    )