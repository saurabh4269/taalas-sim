"""Pinned primary checkpoint guard for weight extraction and WP02 emit."""

from __future__ import annotations

from pathlib import Path

from model.checkpoint_hash import checkpoint_manifest, sha256_file
from model.s0_golden_corpus import PRIMARY_MODEL_SHA256

ROOT = Path(__file__).resolve().parents[1]
PRIMARY_CHECKPOINT_DIR = ROOT / "model" / "checkpoint"
DEFAULT_TRAIN_EXPORT_DIR = ROOT / "runs" / "train_smoke" / "checkpoint"
_GIT_LFS_MARKER = b"version https://git-lfs.github.com/spec/v1"


def is_primary_checkpoint_dir(out_dir: Path) -> bool:
    """True when training export would replace the pinned primary checkpoint tree."""
    primary = PRIMARY_CHECKPOINT_DIR.resolve()
    target = out_dir.resolve()
    return target == primary


def resolve_training_out_dir(out_dir: Path, *, overwrite_pinned: bool) -> Path:
    target = out_dir.resolve()
    if is_primary_checkpoint_dir(target) and not overwrite_pinned:
        raise SystemExit(
            f"refusing to write training export to pinned {PRIMARY_CHECKPOINT_DIR}; "
            f"use --out {DEFAULT_TRAIN_EXPORT_DIR} (default) or pass --overwrite-pinned"
        )
    target.mkdir(parents=True, exist_ok=True)
    return target


def primary_checkpoint_model_path(ckpt_dir: Path | None = None) -> Path:
    root = ckpt_dir or (Path(__file__).resolve().parents[1] / "model" / "checkpoint")
    return root / "model.safetensors"


def inspect_primary_checkpoint_model(ckpt_dir: Path | None = None) -> dict:
    """Return sha256, byte size, and skip_reason when the file cannot be used."""
    path = primary_checkpoint_model_path(ckpt_dir)
    out: dict = {
        "path": path.as_posix(),
        "pinned_sha256": PRIMARY_MODEL_SHA256,
        "present": path.is_file(),
        "bytes": None,
        "sha256": None,
        "is_git_lfs_pointer": False,
        "skip_reason": None,
    }
    if not path.is_file():
        out["skip_reason"] = f"missing {path}"
        return out
    raw = path.read_bytes()
    out["bytes"] = len(raw)
    if raw.startswith(_GIT_LFS_MARKER):
        out["is_git_lfs_pointer"] = True
        out["skip_reason"] = f"{path} is a git-lfs pointer, not safetensors payload"
        return out
    out["sha256"] = sha256_file(path)
    if out["sha256"] != PRIMARY_MODEL_SHA256:
        out["skip_reason"] = (
            f"checkpoint model_sha256 {out['sha256']} != pinned {PRIMARY_MODEL_SHA256}"
        )
    return out


def assert_primary_checkpoint_model(ckpt_dir: Path | None = None) -> dict:
    """Hard-fail unless the primary model.safetensors matches the pinned SHA-256."""
    info = inspect_primary_checkpoint_model(ckpt_dir)
    if info.get("skip_reason"):
        raise SystemExit(info["skip_reason"])
    return info


def checkpoint_manifest_for_emit(ckpt_dir: Path | None = None) -> dict:
    """Pinned checkpoint digest for cell_meta / audit sidecars."""
    info = assert_primary_checkpoint_model(ckpt_dir)
    root = primary_checkpoint_model_path(ckpt_dir).parent
    man = checkpoint_manifest(root)
    man["pinned_model_sha256"] = PRIMARY_MODEL_SHA256
    man["model_bytes"] = info["bytes"]
    return man