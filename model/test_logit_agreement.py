"""Held-out BPC and float/int/fixed logit agreement (no Verilator)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from model.dataset_tinystories import load_tinystories
from model.metrics import build_accuracy_report, ce_to_bpc, paired_window_metrics
from model.golden_bind import assert_checkpoint_match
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


def test_paired_windows_fidelity() -> None:
    ckpt = ROOT / "model" / "checkpoint"
    if not (ckpt / "model.safetensors").is_file():
        print("skip paired fidelity test")
        return
    paired = paired_window_metrics(ckpt)
    s = paired["summary"]
    assert s["exported_vs_integer_top1_min"] >= 0.98, s
    assert paired.get("held_out_claim_valid") is True, paired
    assert s["max_bpc_spread_exported_minus_integer"] < 0.01, s
    vec = ROOT / "fpga" / "test_vectors" / "primary_once_upon.json"
    if vec.is_file():
        import json

        payload = json.loads(vec.read_text())
        assert_checkpoint_match(payload, ckpt, label="primary_once_upon")
    print("paired fidelity ok", s)


def main() -> None:
    test_regression_export_parity()
    test_regression_memorization()
    test_paired_windows_fidelity()
    from model.block0_stripe import run_stripe_check
    from model.val_windows import write_manifest_if_missing

    write_manifest_if_missing(force=False)
    (ROOT / "results").mkdir(exist_ok=True)
    (ROOT / "results" / "export_diagnostic.json").write_text(
        __import__("json").dumps(build_export_diagnostic(), indent=2) + "\n"
    )
    (ROOT / "results" / "block0_stripe_check.json").write_text(
        __import__("json").dumps(run_stripe_check(), indent=2) + "\n"
    )
    report = build_accuracy_report(run_mass_eval=False)
    acc = report["primary"]
    mass = acc["official_validation_mass_eval"]
    assert mass["next_character_predictions"] >= 100_000
    assert mass["integer_bpc"] > 0.5
    bpc = mass["integer_bpc"]
    pw = acc["paired_validation_windows"]["summary"]
    print(
        f"val bpc {bpc:.3f}  "
        f"paired exported top1 min {pw['exported_vs_integer_top1_min']:.3f}"
    )
    (ROOT / "results" / "model_accuracy.json").write_text(json.dumps(report, indent=2) + "\n")
    print("logit_agreement tests passed")


if __name__ == "__main__":
    main()