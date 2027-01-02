#!/usr/bin/env python3
"""Honest derived validation of Ext1 independent-training checkpoints vs primary."""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.populations.schedule import row_major_codes  # noqa: E402
from eval.matched_v2.populations.stats import trit_histogram_codes  # noqa: E402
from eval.s0_oracle import CheckpointBundle  # noqa: E402
from model.export_infer import load_ternary_lm_exported  # noqa: E402
from model.metrics import ce_to_bpc, eval_ce_fixed_tokens  # noqa: E402

PRIMARY = ROOT / "model" / "checkpoint"
INDEP_ROOT = ROOT / "results" / "matched_v2" / "populations" / "checkpoints"
CORPUS = ROOT / "model" / "corpus.txt"
OUT = ROOT / "results" / "matched_v2" / "populations" / "validation" / "independent_training_validation.json"


def _itos(ckpt: Path) -> str:
    return json.loads((ckpt / "vocab.json").read_text())["itos"]


def _load_vocab_stoi(ckpt: Path) -> dict[str, int]:
    vocab = json.loads((ckpt / "vocab.json").read_text())
    itos: str = vocab["itos"]
    return {c: i for i, c in enumerate(itos)}


def _corpus_token_ids(ckpt: Path) -> list[int]:
    stoi = _load_vocab_stoi(ckpt)
    text = CORPUS.read_text()
    missing = sorted({c for c in text if c not in stoi})
    if missing:
        raise ValueError(f"checkpoint {ckpt} vocab missing chars: {missing[:8]}")
    return [stoi[c] for c in text]


def _b0_q_histogram(ckpt: Path) -> dict[str, int]:
    bundle = CheckpointBundle.load(ckpt)
    b0_q = next(p for p in bundle.projections if p.layer == 0 and p.suffix == "q")
    return trit_histogram_codes(row_major_codes(b0_q))


def _train_meta(ckpt: Path) -> dict:
    path = ckpt / "train_meta.json"
    return json.loads(path.read_text()) if path.is_file() else {}


def _paired_eval_text() -> tuple[str, str]:
    """Characters encodable by primary vocab (TinyStories charset), a subset of repo corpus."""
    allowed = set(_itos(PRIMARY))
    raw = CORPUS.read_text()
    filtered = "".join(c for c in raw if c in allowed)
    return filtered, (
        "Filtered model/corpus.txt to characters in primary checkpoint vocab for "
        "paired derived CE/BPC across all checkpoints."
    )


def _eval_block(ckpt: Path, text: str) -> dict:
    ids = [ _load_vocab_stoi(ckpt)[c] for c in text ]
    model = load_ternary_lm_exported(ckpt)
    ce = eval_ce_fixed_tokens(model, ids)
    return {
        "token_count": len(ids),
        "cross_entropy_nats": ce,
        "bpc": ce_to_bpc(ce),
    }


def build_report() -> dict:
    primary_meta = _train_meta(PRIMARY)
    paired_text, paired_note = _paired_eval_text()
    rows = []
    for seed in (101, 202):
        ckpt = INDEP_ROOT / f"seed_{seed}"
        ids = _corpus_token_ids(ckpt)
        model = load_ternary_lm_exported(ckpt)
        ce = eval_ce_fixed_tokens(model, ids)
        meta = _train_meta(ckpt)
        rows.append(
            {
                "checkpoint": str(ckpt.relative_to(ROOT)),
                "training_seed": seed,
                "train_meta": meta,
                "training_bpc_from_recorded_loss": ce_to_bpc(meta.get("final_loss", float("nan"))),
                "derived_eval_full_repo_corpus": {
                    "corpus": str(CORPUS.relative_to(ROOT)),
                    "corpus_chars": len(CORPUS.read_text()),
                    "token_count": len(ids),
                    "cross_entropy_nats": ce,
                    "bpc": ce_to_bpc(ce),
                },
                "derived_eval_paired_subset": _eval_block(ckpt, paired_text),
                "b0_q_row_major_trit_histogram": _b0_q_histogram(ckpt),
            }
        )

    primary_model = load_ternary_lm_exported(PRIMARY)
    primary_paired = _eval_block(PRIMARY, paired_text)

    report = {
        "schema": "taalas-matched-v2-ext1-independent-validation-v1",
        "evidence_label": "derived",
        "note": (
            "Primary was trained on TinyStories (see train_meta); Ext1 seeds trained on "
            "model/corpus.txt with early stop. Recorded training loss/BPC are not "
            "comparable across regimes; use derived_eval_paired_subset for a fair "
            "likelihood comparison on the same character sequence."
        ),
        "derived_eval_paired_subset_note": paired_note,
        "derived_eval_paired_subset_chars": len(paired_text),
        "primary_checkpoint": {
            "path": str(PRIMARY.relative_to(ROOT)),
            "train_meta": primary_meta,
            "training_bpc_from_recorded_loss": ce_to_bpc(primary_meta.get("final_loss", float("nan"))),
            "derived_eval_paired_subset": primary_paired,
            "b0_q_row_major_trit_histogram": _b0_q_histogram(PRIMARY),
        },
        "independent_checkpoints": rows,
        "interpretation": {
            "non_random_b0_q": (
                "Trit histograms should match ternary training (dominant zeros, balanced "
                "±1); near-uniform code counts would suggest broken export."
            ),
            "genuine_training": (
                "Low CE on model/corpus.txt after hundreds of steps indicates the "
                "independent runs overfit the small corpus but are genuinely trained, "
                "not random initialization."
            ),
        },
    }
    return report


def main() -> None:
    doc = build_report()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(doc, indent=2) + "\n")
    print(OUT)


if __name__ == "__main__":
    main()