"""Checkpoint digest binding for frozen goldens and weight parity."""

from __future__ import annotations

import json
from pathlib import Path

from model.checkpoint_hash import checkpoint_manifest

PRIMARY_WEIGHTS_HEX_SHA256 = (
    "964fe29f262f415adea0e51d52a302c07aa4f73823d39e128db93652a3fcc03b"
)


def bind_checkpoint(ckpt_dir: Path, extra: dict | None = None) -> dict:
    base = checkpoint_manifest(ckpt_dir)
    if extra:
        base.update(extra)
    return base


def assert_checkpoint_match(payload: dict, ckpt_dir: Path, *, label: str = "golden") -> dict:
    """Raise SystemExit if embedded checkpoint digests differ from disk."""
    expect = checkpoint_manifest(ckpt_dir)
    emb = payload.get("checkpoint") or {}
    required = ("model_sha256", "vocab_sha256")
    for key in required:
        if key not in emb:
            raise SystemExit(f"{label}: missing checkpoint.{key}")
        if emb[key] != expect.get(key):
            raise SystemExit(
                f"{label}: stale {key} (golden {emb[key][:12]}… vs ckpt {expect[key][:12]}…)"
            )
    for key in ("train_meta_sha256",):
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


def assert_weights_binding(
    payload: dict,
    weights_hex: Path,
    *,
    label: str = "golden",
    require_file: bool = False,
) -> None:
    want = payload.get("weights_hex_sha256")
    if want is None:
        if payload.get("weights_binding") == "checkpoint_only_software_golden":
            return
        if require_file:
            raise SystemExit(f"{label}: missing weights_hex_sha256")
        return
    digest = weights_hex_digest(weights_hex)
    if digest is None:
        if require_file:
            raise SystemExit(f"{label}: weights file missing at {weights_hex}")
        return
    if want != digest:
        raise SystemExit(f"{label}: weights_hex stale ({want[:12]}… vs {digest[:12]}…)")


def assert_regression_not_primary_rom(payload: dict, *, label: str = "regression golden") -> None:
    """Regression software goldens must not bind the primary Nexys ROM image."""
    if payload.get("weights_binding") == "checkpoint_only_software_golden":
        return
    want = payload.get("weights_hex_sha256")
    if want and want == PRIMARY_WEIGHTS_HEX_SHA256:
        raise SystemExit(f"{label}: illegally binds primary weights_hex digest")


def checkpoint_dir_fingerprint(ckpt_dir: Path) -> dict[str, str]:
    """Stable hashes for immutable-checkpoint CI guards."""
    out: dict[str, str] = {}
    for name in ("model.safetensors", "vocab.json", "train_meta.json", "config.json"):
        path = ckpt_dir / name
        if path.is_file():
            import hashlib

            if name.endswith(".safetensors"):
                h = hashlib.sha256()
                with path.open("rb") as f:
                    for chunk in iter(lambda: f.read(1 << 20), b""):
                        h.update(chunk)
                out[name] = h.hexdigest()
            else:
                out[name] = hashlib.sha256(path.read_bytes()).hexdigest()
    return out