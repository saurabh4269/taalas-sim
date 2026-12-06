"""Checkpoint digest binding for frozen goldens and weight parity."""

from __future__ import annotations

import json
from pathlib import Path

from model.checkpoint_hash import checkpoint_manifest


def bind_checkpoint(ckpt_dir: Path, extra: dict | None = None) -> dict:
    base = checkpoint_manifest(ckpt_dir)
    if extra:
        base.update(extra)
    return base


def assert_checkpoint_match(payload: dict, ckpt_dir: Path, *, label: str = "golden") -> dict:
    """Raise SystemExit if embedded checkpoint digests differ from disk."""
    expect = checkpoint_manifest(ckpt_dir)
    emb = payload.get("checkpoint") or {}
    for key in ("model_sha256", "vocab_sha256", "train_meta_sha256"):
        if key in emb and key in expect and emb[key] != expect[key]:
            raise SystemExit(
                f"{label}: stale {key} (golden {emb[key][:12]}… vs ckpt {expect[key][:12]}…)"
            )
    if "vocab_itos" in emb and "vocab_itos" in expect and emb["vocab_itos"] != expect["vocab_itos"]:
        raise SystemExit(f"{label}: vocab_itos mismatch")
    return expect


def weights_hex_digest(weights_hex: Path) -> str | None:
    if not weights_hex.is_file():
        return None
    import hashlib

    return hashlib.sha256(weights_hex.read_bytes()).hexdigest()


def assert_weights_binding(payload: dict, weights_hex: Path) -> None:
    digest = weights_hex_digest(weights_hex)
    if digest is None:
        return
    want = payload.get("weights_hex_sha256")
    if want and want != digest:
        raise SystemExit(f"golden weights_hex stale ({want[:12]}… vs {digest[:12]}…)")