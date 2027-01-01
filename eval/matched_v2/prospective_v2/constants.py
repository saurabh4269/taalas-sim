"""Frozen cohort constants for prospective_multi_image_v2."""

from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]

COHORT = "prospective_multi_image_v2"
SCHEMA_PROTOCOL = "taalas-matched-v2-prospective-protocol-v2"
SCHEMA_PREDICTIONS = "taalas-matched-v2-prospective-predictions-v2"
SCHEMA_SCORE = "prospective-multi-image-v2-score"

REFERENCE_IMAGE_ID = "T16"
REFERENCE_ATTEMPT = "t16_clean_v1"
IMPLEMENTATION_SEED = 7
WIDTHS_P = (8, 64)
STORAGE_STYLES = ("bram", "dist", "init_p", "init_s", "logic_inferred")
NON_LOGIC_STYLES = ("bram", "dist", "init_p", "init_s")
LOGIC_STYLE = "logic_inferred"
N_TRITS = 16_384
I_EXTENT = 128
J_EXTENT = 128

SEALS_DIR = ROOT / "results/matched_v2/prospective_v2/seals"
RUNS_ROOT = ROOT / "results/matched_v2/prospective_v2/runs"
SCORE_DIR = ROOT / "results/matched_v2/prospective_v2/score"
ARCHIVE_ROOT = ROOT / "results/matched_v2/prospective_v2/memory_archives"

PROTOCOL_PATH = SEALS_DIR / "prospective_multi_image_v2_protocol.json"
PREDICTIONS_PATH = SEALS_DIR / "prospective_multi_image_v2_predictions.json"
PRIOR_ROUTING_PATH = SEALS_DIR / "prospective_multi_image_v2_prior_routing_audit.json"
GATED_HASH_LEDGER_PATH = SEALS_DIR / "prospective_multi_image_v2_gated_hash_ledger.json"
ANALYSIS_SCRIPT = ROOT / "eval/matched_v2/prospective_v2/score.py"

PLANNED_CELLS = len(WIDTHS_P) * len(STORAGE_STYLES) * 5  # five holdout images × grid

STYLE_TO_FAMILY = {
    "bram": "bram",
    "dist": "lutram",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic_inferred": "logic",
}

PRIOR_ROUTED_PROJECTIONS = ("b0_q", "b1_q", "b2_q")