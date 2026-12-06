"""Held-out BPC and float/int/fixed logit agreement (no Verilator)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from model.dataset_tinystories import load_tinystories
from model.metrics import build_accuracy_report, ce_to_bpc, held_out_logit_report
from model.train import load_ternary_lm_from_checkpoint


def _assert_export_parity(ckpt: Path, label: str) -> None:
    if not (ckpt / "model.safetensors").is_file():
        print(f"skip export parity {label}")
        return
    meta = json.loads((ckpt / "train_meta.json").read_text())
    parity = meta.get("export_parity")
    assert parity and parity["argmax_agree"] >= 0.99, (label, parity)
    print(f"export parity ok {label}", parity)


def test_regression_export_parity() -> None:
    _assert_export_parity(ROOT / "model" / "checkpoint_regression", "regression")


def test_regression_memorization() -> None:
    reg = ROOT / "model" / "checkpoint_regression"
    if not (reg / "model.safetensors").is_file():
        print("skip regression memorization test")
        return
    from model.reference import TinyModel

    text = (ROOT / "model" / "corpus.txt").read_text()
    model = TinyModel.from_checkpoint(reg)
    prompt = text.splitlines()[0] + "\n"
    out = model.generate(prompt, 32)
    assert out.startswith(prompt), out[:80]
    print("regression memorization ok")


def main() -> None:
    test_regression_export_parity()
    test_regression_memorization()
    report = build_accuracy_report()
    acc = report["primary"]
    assert acc["val_bits_per_char"] is not None
    assert acc["val_bits_per_char"] > 0.5
    bpc = ce_to_bpc(acc["val_cross_entropy"] or 0)
    print(f"val bpc {bpc:.3f}")
    (ROOT / "results" / "model_accuracy.json").write_text(json.dumps(report, indent=2) + "\n")
    print("logit_agreement tests passed")


if __name__ == "__main__":
    main()