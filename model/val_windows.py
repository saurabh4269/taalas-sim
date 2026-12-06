"""Predeclared held-out validation windows (paired across QAT / int / Q16)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "model" / "val_windows_manifest.json"
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))


def _default_manifest(seed: int = 42) -> dict:
    from model.dataset_tinystories import load_tinystories

    vocab_path = ROOT / "model" / "checkpoint" / "vocab.json"
    vocab_itos = None
    if vocab_path.is_file():
        vocab_itos = json.loads(vocab_path.read_text())["itos"]
    corpus = load_tinystories(
        train_char_budget=500_000,
        val_char_budget=120_000,
        seed=seed,
        vocab_itos=vocab_itos,
    )
    rng = np.random.default_rng(seed)
    windows: list[dict] = []
    for i in range(4):
        length = 64 if i < 2 else 96
        start = int(rng.integers(0, max(1, len(corpus.val_ids) - length - 1)))
        ids = corpus.val_ids[start : start + length]
        windows.append(
            {
                "name": f"val_w{i}",
                "start": start,
                "length": length,
                "token_ids": ids,
            }
        )
    return {"seed": seed, "val_char_budget": 120_000, "windows": windows}


def load_manifest() -> dict:
    if not MANIFEST.is_file():
        data = _default_manifest()
        MANIFEST.write_text(json.dumps(data, indent=2) + "\n")
    return json.loads(MANIFEST.read_text())


def write_manifest_if_missing() -> Path:
    load_manifest()
    return MANIFEST


if __name__ == "__main__":
    path = write_manifest_if_missing()
    print(f"wrote {path}")