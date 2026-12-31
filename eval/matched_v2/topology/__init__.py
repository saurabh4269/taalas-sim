"""Coefficient-aware structural comparison for matched_v2 (agent D / WP12)."""

from eval.matched_v2.topology.structural import (
    StructuralPairVerdict,
    classify_pair,
    emit_historical_report,
    negative_control_mutations,
)

__all__ = [
    "StructuralPairVerdict",
    "classify_pair",
    "emit_historical_report",
    "negative_control_mutations",
]