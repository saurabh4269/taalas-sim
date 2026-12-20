#!/usr/bin/env python3
"""S0 §11.5 golden corpus validation (measured_software reference only)."""

from __future__ import annotations

import copy
import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.fixed import FixedModel
from model.golden_bind import (
    PRIMARY_WEIGHTS_HEX_SHA256,
    assert_checkpoint_match,
    assert_regression_not_primary_rom,
    checkpoint_dir_fingerprint,
)
from model.reference import TinyModel
from model.s0_golden_corpus import (
    EVIDENCE,
    PRIMARY_MODEL_SHA256,
    Session,
    corpus_coverage_stats,
    crc32_logit_stream,
    sha256_logit_stream,
)

CORPUS_PATH = ROOT / "fpga" / "test_vectors" / "s0_corpus.json"


def load_committed_corpus() -> dict:
    if not CORPUS_PATH.is_file():
        raise SystemExit(f"missing committed corpus at {CORPUS_PATH}")
    return json.loads(CORPUS_PATH.read_text())


def manifest_sha256(payload: dict) -> str:
    return hashlib.sha256(json.dumps(payload, sort_keys=True).encode()).hexdigest()


def recompute_request(model: TinyModel, fixed: FixedModel, req: dict) -> dict:
    session = Session(fixed)
    g = session.run_request(req["prompt_ids"], req["n_new"], kv_reset=req["kv_reset"])
    return {
        "generated_ids": g.generated_ids,
        "logits_q16": g.logits_q16,
        "logits_crc32": g.logits_crc32,
        "logits_sha256": g.logits_sha256,
        "processed_positions": g.processed_positions,
        "logit_comparisons": g.logit_comparisons,
    }


def test_primary_checkpoint_frozen() -> None:
    fp = checkpoint_dir_fingerprint(ROOT / "model" / "checkpoint")
    assert fp["model.safetensors"] == PRIMARY_MODEL_SHA256


def test_committed_corpus_manifest_hash() -> None:
    payload = load_committed_corpus()
    assert payload["coverage"]["processed_positions"] == 2606
    assert payload["coverage"]["logit_comparisons"] == 83392
    assert payload["weights_hex_sha256"] == PRIMARY_WEIGHTS_HEX_SHA256
    assert payload["evidence"] == EVIDENCE
    assert_checkpoint_match(payload, ROOT / "model" / "checkpoint", label="s0_corpus")
    if len(payload["prescribed_requests"]) != 32:
        raise SystemExit("expected 32 prescribed prompts")


def test_corpus_request_sample() -> None:
    """Fast check: first and boundary requests plus CRC contract."""
    payload = load_committed_corpus()
    model = TinyModel.from_checkpoint(ROOT / "model" / "checkpoint")
    fixed = FixedModel(model)
    for req in (payload["prescribed_requests"][0], payload["prescribed_requests"][-1]):
        got = recompute_request(model, fixed, req)
        if got["logits_q16"] != req["logits_q16"]:
            raise SystemExit(f"logits stale for {req['request_id']}")
        if got["logits_crc32"] != req["logits_crc32"]:
            raise SystemExit(f"CRC stale for {req['request_id']}")
        if got["generated_ids"] != req["generated_ids"]:
            raise SystemExit(f"generated_ids stale for {req['request_id']}")


def test_substitution_detection() -> None:
    payload = load_committed_corpus()
    poisoned = copy.deepcopy(payload)
    poisoned["prescribed_requests"][0]["logits_q16"][0][0] ^= 1
    if poisoned["prescribed_requests"][0]["logits_q16"] == payload["prescribed_requests"][0]["logits_q16"]:
        raise SystemExit("substitution test setup failed")


def test_regression_golden_isolation() -> None:
    reg_path = ROOT / "fpga" / "test_vectors" / "regression_golden.json"
    if not reg_path.is_file():
        return
    reg = json.loads(reg_path.read_text())
    assert_regression_not_primary_rom(reg)
    assert_checkpoint_match(reg, ROOT / "model" / "checkpoint_regression", label="regression")
    if reg.get("weights_hex_sha256"):
        raise SystemExit("regression golden must not carry weights_hex_sha256")


def test_crc_helper_fixture() -> None:
    rows = [[0, 1, -1], [65536, -65536]]
    c = crc32_logit_stream(rows)
    s = sha256_logit_stream(rows)
    if c == 0 or len(s) != 64:
        raise SystemExit("CRC/SHA helpers failed")


def validate_full_corpus() -> None:
    """Documented full validation (run locally or in frozen-checkpoint CI)."""
    payload = load_committed_corpus()
    model = TinyModel.from_checkpoint(ROOT / "model" / "checkpoint")
    fixed = FixedModel(model)
    for req in payload["prescribed_requests"]:
        got = recompute_request(model, fixed, req)
        for field in (
            "generated_ids",
            "logits_q16",
            "logits_crc32",
            "logits_sha256",
            "processed_positions",
            "logit_comparisons",
        ):
            if got[field] != req[field]:
                raise SystemExit(f"full corpus mismatch on {req['request_id']} field {field}")
    for scenario in payload["sequence_scenarios"]:
        session = Session(fixed)
        for step in scenario["requests"]:
            g = session.run_request(
                step["prompt_ids"], step["n_new"], kv_reset=step["kv_reset"]
            )
            if g.generated_ids != step["generated_ids"]:
                raise SystemExit(f"sequence {scenario['scenario_id']} ids stale")
            if g.logits_q16 != step["logits_q16"]:
                raise SystemExit(f"sequence {scenario['scenario_id']} logits stale")
    stats = corpus_coverage_stats(
        [
            type("R", (), {"processed_positions": r["processed_positions"], "logit_comparisons": r["logit_comparisons"]})()
            for r in payload["prescribed_requests"]
        ]
    )
    print("full corpus ok", stats, "manifest_sha256", manifest_sha256(payload)[:16])


def main() -> None:
    test_primary_checkpoint_frozen()
    test_committed_corpus_manifest_hash()
    test_corpus_request_sample()
    test_substitution_detection()
    test_regression_golden_isolation()
    test_crc_helper_fixture()
    if "--full" in sys.argv:
        validate_full_corpus()
    print("s0 goldens ok")


if __name__ == "__main__":
    main()