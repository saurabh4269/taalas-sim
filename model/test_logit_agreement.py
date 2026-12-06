"""Held-out BPC and float/int/fixed logit agreement (no Verilator)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from model.dataset_tinystories import load_tinystories
from model.metrics import build_accuracy_report, ce_to_bpc, held_out_logit_report
from model.export_diagnostic import build_export_diagnostic
from model.export_infer import load_ternary_lm_exported
from model.train import load_ternary_lm_latent


def _assert_export_parity(ckpt: Path, label: str, *, min_agree: float = 0.99) -> None:
    if not (ckpt / "model.safetensors").is_file():
        print(f"skip export parity {label}")
        return
    from model.reference import TinyModel
    from model.train import export_parity

    ref = TinyModel.from_checkpoint(ckpt)
    text_path = ROOT / "model" / "corpus.txt"
    if label == "regression" and text_path.is_file():
        text = text_path.read_text()
        ids = ref.encode(text[:96])
    else:
        from model.val_windows import load_manifest

        win = load_manifest()["windows"][0]
        ids = win["token_ids"][:96]
    model = load_ternary_lm_latent(ckpt)
    parity = export_parity(model, ckpt, ids)
    key = parity.get("exported_torch_argmax_agree", parity["argmax_agree"])
    assert key >= min_agree, (label, parity)
    print(f"export parity ok {label}", parity)


def test_regression_export_parity() -> None:
    _assert_export_parity(
        ROOT / "model" / "checkpoint_regression",
        "regression",
        min_agree=0.98,
    )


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


def test_exported_matches_integer() -> None:
    ckpt = ROOT / "model" / "checkpoint"
    if not (ckpt / "model.safetensors").is_file():
        print("skip exported/integer test")
        return
    from model.reference import TinyModel
    from model.val_windows import load_manifest

    win = load_manifest()["windows"][0]
    ids = win["token_ids"]
    ref = TinyModel.from_checkpoint(ckpt)
    exp = load_ternary_lm_exported(ckpt)
    import torch

    with torch.no_grad():
        fl = exp(torch.tensor([ids]))[0].numpy()
    il = ref.forward(ids)
    agree = float((fl.argmax(-1) == il.argmax(-1)).mean())
    assert agree >= 0.99, agree
    print("exported/int argmax", agree)


def main() -> None:
    test_regression_export_parity()
    test_regression_memorization()
    test_exported_matches_integer()
    from model.block0_stripe import run_stripe_check
    from model.val_windows import write_manifest_if_missing

    write_manifest_if_missing()
    (ROOT / "results").mkdir(exist_ok=True)
    (ROOT / "results" / "export_diagnostic.json").write_text(
        __import__("json").dumps(build_export_diagnostic(), indent=2) + "\n"
    )
    (ROOT / "results" / "block0_stripe_check.json").write_text(
        __import__("json").dumps(run_stripe_check(), indent=2) + "\n"
    )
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