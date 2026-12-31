"""Emit oracle manifest and deterministic fixtures."""

from __future__ import annotations

import json
from pathlib import Path

from eval.matched_v2.oracle.checkpoint import load_pr16_b1_q, load_t16_b0_q, linear_code_stream
from eval.matched_v2.oracle.digests import (
    canonical_logical_trits_sha256,
    historical_logical_trits_hextext_sha256,
    packed_words_payload_sha256,
    scheduled_op_code_stream_sha256,
)
from eval.matched_v2.oracle.streams import (
    WIDTHS_PRIMARY,
    compare_layouts,
    op_scheduled_code_stream,
    pack_linear_words,
    pack_op_words,
)

HISTORICAL_T16_HEXTEXT_SHA256 = (
    "858d7fd5bbef96270e688bb53be153532d349f553fc7bb5b826a4118522cc2b8"
)
HISTORICAL_PR16_HEXTEXT_SHA256 = (
    "5a00a0a154ef4f1d86b16f7ddde044ee73d570a4860a542622acaae01276032f"
)


def build_layout_report(ckpt_dir: str | Path) -> dict:
    t16 = load_t16_b0_q(ckpt_dir)
    pr16 = load_pr16_b1_q(ckpt_dir)
    t16_codes = linear_code_stream(t16)
    pr16_codes = linear_code_stream(pr16)
    dig_t16 = historical_logical_trits_hextext_sha256(t16_codes)
    dig_pr16 = historical_logical_trits_hextext_sha256(pr16_codes)
    report: dict = {
        "images": {
            "T16_b0_q": {
                "historical_logical_trits_hextext_sha256": dig_t16,
                "canonical_logical_trits_sha256": canonical_logical_trits_sha256(t16_codes),
                "historical_anchor_match": dig_t16 == HISTORICAL_T16_HEXTEXT_SHA256,
            },
            "PR16_b1_q": {
                "historical_logical_trits_hextext_sha256": dig_pr16,
                "canonical_logical_trits_sha256": canonical_logical_trits_sha256(pr16_codes),
                "historical_anchor_match": dig_pr16 == HISTORICAL_PR16_HEXTEXT_SHA256,
            },
        },
        "layout_compare": {},
    }
    for label, pw in (("T16", t16), ("PR16", pr16)):
        report["layout_compare"][label] = {}
        for p in WIDTHS_PRIMARY:
            cc = compare_layouts(pw, p)
            linear_w = pack_linear_words(linear_code_stream(pw), p)
            op_w = pack_op_words(pw, p)
            cc["packed_words_linear_payload_sha256"] = packed_words_payload_sha256(linear_w, p)
            cc["packed_words_op_payload_sha256"] = packed_words_payload_sha256(op_w, p)
            cc["scheduled_op_codes_sha256"] = scheduled_op_code_stream_sha256(
                op_scheduled_code_stream(pw, p)
            )
            if p == 8 and label == "T16":
                w1_lin = linear_w[1]
                w1_op = op_w[1]
                cc["word1_hex"] = {
                    "linear": f"{w1_lin:04X}",
                    "op": f"{w1_op:04X}",
                }
            report["layout_compare"][label][f"P{p}"] = cc
    return report


def write_fixtures(ckpt_dir: str | Path, out_dir: str | Path) -> Path:
    root = Path(out_dir)
    root.mkdir(parents=True, exist_ok=True)
    report = build_layout_report(ckpt_dir)
    manifest_path = root / "manifest.json"
    manifest_path.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n")
    t16 = load_t16_b0_q(ckpt_dir)
    p8_fixture = {
        "image": "T16_b0_q",
        "p": 8,
        "word_tests": [
            {
                "word_index": 1,
                "linear_packed_hex": report["layout_compare"]["T16"]["P8"]["word1_hex"]["linear"],
                "op_packed_hex": report["layout_compare"]["T16"]["P8"]["word1_hex"]["op"],
            }
        ],
        "differing_count": report["layout_compare"]["T16"]["P8"]["differing_count"],
        "n_words": report["layout_compare"]["T16"]["P8"]["n_words"],
    }
    (root / "fixture_t16_p8_layout.json").write_text(
        json.dumps(p8_fixture, indent=2, sort_keys=True) + "\n"
    )
    return manifest_path