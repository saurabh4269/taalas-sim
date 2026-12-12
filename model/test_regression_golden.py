"""Software golden for the regression checkpoint (ROM CI uses primary weights)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from fpga.fixed import FixedModel
from model.reference import TinyModel


def main() -> None:
    reg = ROOT / "model" / "checkpoint_regression"
    vec_path = ROOT / "fpga" / "test_vectors" / "regression_golden.json"
    if not (reg / "model.safetensors").is_file() or not vec_path.is_file():
        print("skip regression golden")
        return
    from model.golden_bind import assert_checkpoint_match, assert_regression_not_primary_rom

    payload = json.loads(vec_path.read_text())
    assert_checkpoint_match(payload, ROOT / "model" / "checkpoint_regression")
    assert_regression_not_primary_rom(payload)
    if payload.get("weights_hex_sha256"):
        raise SystemExit("regression golden must not bind weights_hex_sha256")
    model = TinyModel.from_checkpoint(reg)
    fixed = FixedModel(model)
    prompt = payload["prompt"]
    text, logits = fixed.run(prompt, 0)
    golden = payload["logits_q16"]
    if logits != golden:
        raise SystemExit("regression golden vectors stale")
    sample = reg / "reference_sample.txt"
    if sample.is_file():
        goal = sample.read_text()
        n_new = max(0, len(goal) - len(prompt))
        full = model.generate(prompt, n_new)
        if full != goal:
            raise SystemExit(f"reference_sample mismatch vs integer generate({n_new})")
    print("regression golden ok")


if __name__ == "__main__":
    main()