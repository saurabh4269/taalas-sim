"""Histogram-preserving lane sort on S0 OP-scheduled coefficient streams (WP04).

All quantities here are derived (measured_software). No synthesis or routing.
"""

from __future__ import annotations

import hashlib
import json
from dataclasses import asdict, dataclass
from pathlib import Path
from typing import Iterable

from eval.s0_oracle import CheckpointBundle, ProjectionWeights, trit_to_code
from fpga.p_storage.explicit_init import (
    expected_init_p_leaves,
    expected_init_s_leaves,
    init_p_groups,
    init_p_leaf_init,
    init_s_groups,
    init_s_plane_init,
    word_depth,
)
from fpga.p_storage.layout import pack_words

# Planning review anchors (reproduced by computation, not asserted in tests).
EXPECTED_ORIGINAL_SHA256 = (
    "8350bedf0f50f3bad6d510f2b97bc74ca1d84d5c2c860c36c9b73c26fa8558b9"
)
EXPECTED_REARRANGED_SHA256 = (
    "6e4f0c74b2850356340eb1b0ecdbcce3095f8cc7900bbb154658d22f6bf2902c"
)
EXPECTED_CHANGED_POSITIONS = 10_515
EXPECTED_DISTINCT_INIT_P_REARRANGED = 73
EXPECTED_DISTINCT_INIT_S_REARRANGED = 196

INTERVENTION_ID = "histogram_preserving_regularity_v1"
PRIMARY_IMAGE = "T16"
PRIMARY_PROJECTION = "b0_q"
PRIMARY_P = 8
BLOCK_WORDS = 64


def scheduled_stream_sha256(coeffs: Iterable[int]) -> str:
    """One unsigned byte per scheduled coefficient (codes 0, 1, 2)."""
    return hashlib.sha256(bytes(int(c) & 3 for c in coeffs)).hexdigest()


def load_t16_b0_q(checkpoint_dir: str | Path) -> ProjectionWeights:
    bundle = CheckpointBundle.load(checkpoint_dir)
    for pw in bundle.projections:
        if pw.layer == 0 and pw.suffix == "q":
            return pw
    raise LookupError("T16 b0_q projection not found in checkpoint")


def op_scheduled_coefficients(pw: ProjectionWeights, p: int) -> list[int]:
    """S0 §4.1 OP stream C: word index g*I+i, lane k holds code(W[i, g*P+k])."""
    if p <= 0 or pw.j_dim % p != 0:
        raise ValueError(f"illegal P={p} for projection {pw.name}")
    i_dim, j_dim = pw.weights.shape
    groups = j_dim // p
    coeffs: list[int] = []
    for g in range(groups):
        for i in range(i_dim):
            for k in range(p):
                coeffs.append(trit_to_code(int(pw.weights[i, g * p + k])))
    depth_words = (len(coeffs) + p - 1) // p
    if depth_words * p != len(coeffs):
        raise ValueError("coefficient length not divisible by P")
    expected_len = i_dim * j_dim
    if len(coeffs) != expected_len:
        raise ValueError(f"expected {expected_len} coefficients, got {len(coeffs)}")
    return coeffs


def histogram_preserving_lane_sort(coeffs: list[int], *, p: int = PRIMARY_P) -> list[int]:
    """Sort each lane within each consecutive 64-word block; preserve all histograms."""
    if len(coeffs) % (BLOCK_WORDS * p) != 0:
        raise ValueError("stream length not divisible by 64-word block size")
    y = coeffs.copy()
    block_stride = BLOCK_WORDS * p
    for start in range(0, len(coeffs), block_stride):
        for lane in range(p):
            indexes = [start + p * j + lane for j in range(BLOCK_WORDS)]
            values = sorted(coeffs[i] for i in indexes)
            for index, value in zip(indexes, values):
                y[index] = value
    return y


def code_histogram(coeffs: list[int]) -> dict[int, int]:
    hist = {0: 0, 1: 0, 2: 0}
    for c in coeffs:
        code = int(c) & 3
        if code > 2:
            raise ValueError(f"illegal code {code}")
        hist[code] = hist.get(code, 0) + 1
    return hist


def block_lane_histograms(
    coeffs: list[int], *, p: int = PRIMARY_P
) -> list[list[dict[int, int]]]:
    block_stride = BLOCK_WORDS * p
    blocks: list[list[dict[int, int]]] = []
    for start in range(0, len(coeffs), block_stride):
        chunk = coeffs[start : start + block_stride]
        lane_hists: list[dict[int, int]] = []
        for lane in range(p):
            lane_vals = [chunk[p * j + lane] for j in range(BLOCK_WORDS)]
            lane_hists.append(code_histogram(lane_vals))
        blocks.append(lane_hists)
    return blocks


def assert_histogram_invariants(original: list[int], rearranged: list[int], *, p: int) -> None:
    if code_histogram(original) != code_histogram(rearranged):
        raise AssertionError("global coefficient histogram changed")
    orig_blocks = block_lane_histograms(original, p=p)
    rear_blocks = block_lane_histograms(rearranged, p=p)
    if len(orig_blocks) != len(rear_blocks):
        raise AssertionError("block count mismatch")
    for bi, (ob, rb) in enumerate(zip(orig_blocks, rear_blocks)):
        for lane, (oh, rh) in enumerate(zip(ob, rb)):
            if oh != rh:
                raise AssertionError(f"block {bi} lane {lane} histogram changed")


def count_changed_positions(a: list[int], b: list[int]) -> int:
    if len(a) != len(b):
        raise ValueError("length mismatch")
    return sum(1 for x, y in zip(a, b) if x != y)


def distinct_init_payload_counts(coeffs: list[int], *, p: int) -> dict[str, int]:
    n_trits = len(coeffs)
    dw = word_depth(n_trits, p)
    gp = init_p_groups(dw)
    gs = init_s_groups(dw)
    init_p: set[int] = set()
    for lane in range(p):
        for group in range(gp):
            init_p.add(init_p_leaf_init(coeffs, p, n_trits, lane, group))
    init_s: set[int] = set()
    for lane in range(p):
        for group in range(gs):
            for plane in (0, 1):
                init_s.add(init_s_plane_init(coeffs, p, n_trits, lane, group, plane))
    return {
        "nominal_init_p_leaves": expected_init_p_leaves(p, dw),
        "distinct_init_p_payloads": len(init_p),
        "nominal_init_s_leaves": expected_init_s_leaves(p, dw),
        "distinct_init_s_payloads": len(init_s),
    }


@dataclass(frozen=True)
class InterventionDerivedMetrics:
    n_coefficients: int
    n_blocks: int
    changed_positions: int
    original_scheduled_sha256: str
    rearranged_scheduled_sha256: str
    original_packed_words_sha256: str
    rearranged_packed_words_sha256: str
    init_payloads_original: dict[str, int]
    init_payloads_rearranged: dict[str, int]

    def to_dict(self) -> dict:
        return asdict(self)


def derive_metrics(original: list[int], rearranged: list[int], *, p: int) -> InterventionDerivedMetrics:
    assert_histogram_invariants(original, rearranged, p=p)
    from fpga.p_storage.layout import digest_words

    orig_words = pack_words(original, p)
    rear_words = pack_words(rearranged, p)
    block_stride = BLOCK_WORDS * p
    return InterventionDerivedMetrics(
        n_coefficients=len(original),
        n_blocks=len(original) // block_stride,
        changed_positions=count_changed_positions(original, rearranged),
        original_scheduled_sha256=scheduled_stream_sha256(original),
        rearranged_scheduled_sha256=scheduled_stream_sha256(rearranged),
        original_packed_words_sha256=digest_words(orig_words, p),
        rearranged_packed_words_sha256=digest_words(rear_words, p),
        init_payloads_original=distinct_init_payload_counts(original, p=p),
        init_payloads_rearranged=distinct_init_payload_counts(rearranged, p=p),
    )


def write_coefficient_artifacts(
    repo_root: Path,
    out_dir: Path,
    original: list[int],
    rearranged: list[int],
    *,
    p: int,
) -> dict[str, str]:
    out_dir.mkdir(parents=True, exist_ok=True)
    paths: dict[str, str] = {}

    def _write_bytes(name: str, coeffs: list[int]) -> None:
        path = out_dir / name
        path.write_bytes(bytes(int(c) & 3 for c in coeffs))
        paths[name] = str(path.relative_to(repo_root))

    def _write_packed_hex(name: str, coeffs: list[int]) -> None:
        words = pack_words(coeffs, p)
        width = 2 * p
        hexw = (width + 3) // 4
        path = out_dir / name
        lines = [f"{w & ((1 << width) - 1):0{hexw}X}" for w in words]
        path.write_text("\n".join(lines) + "\n")
        paths[name] = str(path.relative_to(repo_root))

    def _write_packed_hex_readmemh(name: str, coeffs: list[int]) -> None:
        """Optional drop-in: same payload as WP02 write_hex_words (@0 header)."""
        words = pack_words(coeffs, p)
        width = 2 * p
        hexw = max(1, (width + 3) // 4)
        path = out_dir / name
        lines = [f"{w & ((1 << width) - 1):0{hexw}X}" for w in words]
        path.write_text("@0\n" + "\n".join(lines) + "\n")
        paths[name] = str(path.relative_to(repo_root))

    _write_bytes("t16_p8_op_original.codes", original)
    _write_bytes("t16_p8_op_rearranged_synthetic.codes", rearranged)
    _write_packed_hex("t16_p8_op_original_packed.hex", original)
    _write_packed_hex("t16_p8_op_rearranged_synthetic_packed.hex", rearranged)
    _write_packed_hex_readmemh("t16_p8_op_original_weight_words_P8.hex", original)
    _write_packed_hex_readmemh("t16_p8_op_rearranged_synthetic_weight_words_P8.hex", rearranged)
    return paths


def build_manifest(
    *,
    checkpoint_dir: Path,
    metrics: InterventionDerivedMetrics,
    artifact_paths: dict[str, str],
    git_base: str,
) -> dict:
    ckpt = CheckpointBundle.load(checkpoint_dir)
    body = {
        "series": "matched_v2",
        "intervention_id": INTERVENTION_ID,
        "label": "histogram_preserving_lane_sort_within_64_word_blocks",
        "git_base_commit": git_base,
        "checkpoint": {
            "path": "model/checkpoint",
            "model_sha256": ckpt.model_sha256,
        },
        "image": {
            "image_id": PRIMARY_IMAGE,
            "projection": PRIMARY_PROJECTION,
            "schedule": "output_parallel",
            "p": PRIMARY_P,
            "i_dim": 128,
            "j_dim": 128,
            "n_coefficients": metrics.n_coefficients,
        },
        "variants": {
            "original": {
                "role": "trained_primary_checkpoint",
                "scheduled_stream_sha256": metrics.original_scheduled_sha256,
                "packed_words_sha256": metrics.original_packed_words_sha256,
                "init_payloads": metrics.init_payloads_original,
                "artifacts": {
                    k: v
                    for k, v in artifact_paths.items()
                    if "original" in k and "rearranged" not in k
                },
            },
            "rearranged_synthetic": {
                "role": "controlled_diagnostic_no_trained_model_claim",
                "scheduled_stream_sha256": metrics.rearranged_scheduled_sha256,
                "packed_words_sha256": metrics.rearranged_packed_words_sha256,
                "init_payloads": metrics.init_payloads_rearranged,
                "changed_positions_vs_original": metrics.changed_positions,
                "artifacts": {k: v for k, v in artifact_paths.items() if "rearranged" in k},
            },
        },
        "transformation": {
            "block_words": BLOCK_WORDS,
            "per_lane_sort": "ascending unsigned ternary code within each 64-word OP block",
            "preserves": [
                "total coefficient count",
                "global code histogram",
                "per-block per-lane histogram",
                "memory width depth and OP access schedule",
            ],
        },
        "implementation_plan": {
            "families": ["bram", "lutram", "init_p", "init_s", "logic"],
            "p": PRIMARY_P,
            "seed": 7,
            "note": "Five cells at implementation gate WP09; no EDA before preregistration commit.",
        },
    }
    from eval.matched_v2.intervention.manifest_io import wp02_generator_binding

    body["wp02_generator_binding"] = wp02_generator_binding(body)
    return body


def freeze_intervention_definition(
    *,
    repo_root: Path,
    checkpoint_dir: Path,
    out_dir: Path,
    git_base: str,
) -> tuple[dict, InterventionDerivedMetrics]:
    pw = load_t16_b0_q(checkpoint_dir)
    original = op_scheduled_coefficients(pw, PRIMARY_P)
    rearranged = histogram_preserving_lane_sort(original, p=PRIMARY_P)
    metrics = derive_metrics(original, rearranged, p=PRIMARY_P)
    artifact_paths = write_coefficient_artifacts(
        repo_root, out_dir, original, rearranged, p=PRIMARY_P
    )
    manifest = build_manifest(
        checkpoint_dir=checkpoint_dir,
        metrics=metrics,
        artifact_paths=artifact_paths,
        git_base=git_base,
    )
    manifest_path = out_dir / "intervention_manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")
    metrics_path = out_dir / "derived_metrics.json"
    metrics_path.write_text(json.dumps(metrics.to_dict(), indent=2) + "\n")
    return manifest, metrics