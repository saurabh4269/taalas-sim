"""Predeclared held-out validation windows (paired across QAT / int / Q16)."""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "model" / "val_windows_manifest.json"
LEGACY_MANIFEST = ROOT / "model" / "val_windows_manifest_legacy.json"
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))


def _manifest_digest(data: dict) -> str:
    payload = {k: v for k, v in data.items() if k != "manifest_sha256"}
    return hashlib.sha256(json.dumps(payload, sort_keys=True).encode()).hexdigest()


def build_manifest(
    *,
    seed: int = 42,
    val_char_budget: int = 400_000,
) -> dict:
    """Build paired windows from the official HF validation split (story-disjoint from train)."""
    from model.dataset_tinystories import (
        DATASET_NAME,
        DATASET_REVISION,
        fold_to_vocab,
        load_validation_stories,
        sha256_text,
    )

    vocab_path = ROOT / "model" / "checkpoint" / "vocab.json"
    vocab_itos = None
    if vocab_path.is_file():
        vocab_itos = json.loads(vocab_path.read_text())["itos"]

    stories = load_validation_stories(char_budget=val_char_budget)
    if vocab_itos is None:
        from model.dataset_tinystories import build_vocab

        train_sample = "".join(s["normalized"] for s in stories[: min(200, len(stories))])
        vocab_itos = build_vocab(train_sample, 32)
    stoi = {c: i for i, c in enumerate(vocab_itos)}

    corpus_ids: list[int] = []
    story_boundaries: list[dict] = []
    folded_parts: list[str] = []
    for story in stories:
        folded = fold_to_vocab(story["normalized"], vocab_itos)
        folded_parts.append(folded)
        ids = [stoi[c] for c in folded]
        if len(ids) < 2:
            continue
        story_boundaries.append(
            {
                "story_index": story["index"],
                "story_text_sha256": story["text_sha256"],
                "folded_text_sha256": sha256_text(folded),
                "token_offset_global": len(corpus_ids),
                "token_count": len(ids),
            }
        )
        corpus_ids.extend(ids)

    if len(corpus_ids) < 2000:
        raise RuntimeError("validation stream too short for window manifest")

    rng = np.random.default_rng(seed)
    windows: list[dict] = []
    used_starts: set[tuple[int, int]] = set()
    for i, length in enumerate((64, 64, 96, 96)):
        for _ in range(500):
            start = int(rng.integers(0, len(corpus_ids) - length - 1))
            key = (start, length)
            if key in used_starts:
                continue
            used_starts.add(key)
            break
        else:
            raise RuntimeError(f"could not pick unique window for val_w{i}")
        token_ids = corpus_ids[start : start + length]
        story_idx = next(
            (
                b
                for b in story_boundaries
                if b["token_offset_global"] <= start < b["token_offset_global"] + b["token_count"]
            ),
            None,
        )
        windows.append(
            {
                "name": f"val_w{i}",
                "start_token": start,
                "length": length,
                "token_ids": token_ids,
                "story_index": story_idx["story_index"] if story_idx else None,
                "story_text_sha256": story_idx["story_text_sha256"] if story_idx else None,
            }
        )

    stream = "".join(folded_parts)[:val_char_budget]
    data: dict = {
        "dataset": DATASET_NAME,
        "dataset_revision": DATASET_REVISION,
        "split_mode": "official_hf_validation",
        "held_out_claim_valid": True,
        "seed": seed,
        "val_char_budget": val_char_budget,
        "vocab_itos": vocab_itos,
        "validation_folded_corpus_sha256": sha256_text(stream),
        "story_count": len(story_boundaries),
        "windows": windows,
    }
    data["manifest_sha256"] = _manifest_digest(data)
    return data


def load_manifest() -> dict:
    if not MANIFEST.is_file():
        data = build_manifest()
        MANIFEST.write_text(json.dumps(data, indent=2) + "\n")
    return json.loads(MANIFEST.read_text())


def load_legacy_manifest() -> dict:
    if LEGACY_MANIFEST.is_file():
        return json.loads(LEGACY_MANIFEST.read_text())
    return load_manifest()


def write_manifest_if_missing(*, force: bool = False) -> Path:
    if force or not MANIFEST.is_file():
        data = build_manifest()
        MANIFEST.write_text(json.dumps(data, indent=2) + "\n")
    return MANIFEST


if __name__ == "__main__":
    path = write_manifest_if_missing(force=True)
    data = json.loads(path.read_text())
    print(
        f"wrote {path}  split={data['split_mode']}  "
        f"manifest_sha256={data.get('manifest_sha256', '')[:12]}…"
    )