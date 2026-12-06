"""Checkpoint and tokenizer fingerprints for metric reports."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def checkpoint_manifest(ckpt_dir: Path) -> dict:
    root = Path(ckpt_dir)
    saf = root / "model.safetensors"
    out: dict = {"path": str(root)}
    if saf.is_file():
        out["model_sha256"] = sha256_file(saf)
    vocab = root / "vocab.json"
    if vocab.is_file():
        text = vocab.read_text()
        out["vocab_sha256"] = hashlib.sha256(text.encode()).hexdigest()
        out["vocab_itos"] = json.loads(text).get("itos")
    meta = root / "train_meta.json"
    if meta.is_file():
        out["train_meta_sha256"] = hashlib.sha256(meta.read_bytes()).hexdigest()
    return out