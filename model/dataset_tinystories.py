"""TinyStories character corpus for the fixed 32-symbol hardware vocab."""

from __future__ import annotations

import hashlib
import json
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
VOCAB_SIZE = 32
CACHE_DIR = ROOT / "runs" / "data"
META_PATH = CACHE_DIR / "tinystories_meta.json"

DATASET_NAME = "roneneldan/TinyStories"
# Hugging Face dataset revision (parquet snapshot); pin for reproducibility.
DATASET_REVISION = "f54c09fd23315a6f9c86f9dc80f725de7d8f9c64"


def sha256_text(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def normalize_text(text: str) -> str:
    """Lowercase ASCII; fold other whitespace to space; keep newlines."""
    out: list[str] = []
    for ch in text.lower():
        o = ord(ch)
        if ch == "\n":
            out.append(ch)
        elif ch == "\r":
            continue
        elif ch == "\t":
            out.append(" ")
        elif 32 <= o <= 126:
            out.append(ch)
        else:
            out.append(" ")
    return "".join(out)


def build_vocab(text: str, size: int = VOCAB_SIZE) -> str:
    counts = Counter(text)
    if "\n" not in counts:
        counts["\n"] = 1
    # Space is always in vocab for OOV folding.
    counts[" "] = counts.get(" ", 0) + len(text) // 100 + 1
    common = [ch for ch, _ in counts.most_common(size)]
    if len(common) < size:
        pool = "abcdefghijklmnopqrstuvwxyz0123456789.,!?'-\""
        for ch in pool:
            if ch not in common:
                common.append(ch)
            if len(common) >= size:
                break
    ordered: list[str] = []
    for ch in common:
        if ch not in ordered:
            ordered.append(ch)
    if "\n" not in ordered:
        ordered.insert(0, "\n")
    while len(ordered) < size:
        for ch in "abcdefghijklmnopqrstuvwxyz0123456789.,!?'\" ":
            if ch not in ordered:
                ordered.append(ch)
            if len(ordered) >= size:
                break
    itos = "".join(ordered[:size])
    if len(itos) != size:
        raise RuntimeError(f"vocab has {len(itos)} symbols, need {size}")
    return itos


def fold_to_vocab(text: str, itos: str) -> str:
    allow = set(itos)
    space = " " if " " in allow else itos[0]
    return "".join(ch if ch in allow else space for ch in text)


@dataclass
class CharCorpus:
    itos: str
    train_ids: list[int]
    val_ids: list[int]
    train_chars: int
    val_chars: int
    provenance: dict = field(default_factory=dict)

    @property
    def stoi(self) -> dict[str, int]:
        return {c: i for i, c in enumerate(self.itos)}

    def encode(self, text: str) -> list[int]:
        st = self.stoi
        return [st[c] for c in text]


def _write_meta(meta: dict) -> None:
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    META_PATH.write_text(json.dumps(meta, indent=2) + "\n")


def _encode_corpus(text: str, itos: str) -> list[int]:
    stoi = {c: i for i, c in enumerate(itos)}
    folded = fold_to_vocab(text, itos)
    return [stoi[c] for c in folded], folded


def load_tinystories_official(
    *,
    train_char_budget: int = 8_000_000,
    val_char_budget: int = 400_000,
    vocab_itos: str | None = None,
    seed: int = 0,
) -> CharCorpus:
    """Train from HF ``train`` split; validation from official ``validation`` split (disjoint stories)."""
    from datasets import load_dataset

    train_ds = load_dataset(
        DATASET_NAME,
        split="train",
        streaming=True,
        revision=DATASET_REVISION,
    )
    val_ds = load_dataset(
        DATASET_NAME,
        split="validation",
        streaming=True,
        revision=DATASET_REVISION,
    )

    train_story_hashes: list[str] = []
    train_raw_chunks: list[str] = []
    train_total = 0
    for row in train_ds:
        norm = normalize_text(row["text"])
        train_story_hashes.append(sha256_text(norm))
        train_raw_chunks.append(norm)
        train_total += len(norm)
        if train_total >= train_char_budget:
            break

    val_story_hashes: list[str] = []
    val_raw_chunks: list[str] = []
    val_total = 0
    for row in val_ds:
        norm = normalize_text(row["text"])
        val_story_hashes.append(sha256_text(norm))
        val_raw_chunks.append(norm)
        val_total += len(norm)
        if val_total >= val_char_budget:
            break

    overlap = set(train_story_hashes) & set(val_story_hashes)
    if overlap:
        raise RuntimeError(
            f"train/validation story hash overlap ({len(overlap)} stories); split is not disjoint"
        )

    train_raw = "".join(train_raw_chunks)[:train_char_budget]
    val_raw = "".join(val_raw_chunks)[:val_char_budget]

    if vocab_itos is not None:
        if len(vocab_itos) != VOCAB_SIZE:
            raise ValueError(f"vocab_itos len {len(vocab_itos)} != {VOCAB_SIZE}")
        itos = vocab_itos
    else:
        itos = build_vocab(train_raw, VOCAB_SIZE)

    train_ids, train_text = _encode_corpus(train_raw, itos)
    val_ids, val_text = _encode_corpus(val_raw, itos)

    meta = {
        "dataset": DATASET_NAME,
        "dataset_revision": DATASET_REVISION,
        "split_mode": "official_hf_train_and_validation",
        "vocab_size": VOCAB_SIZE,
        "itos": itos,
        "train_chars": len(train_text),
        "val_chars": len(val_text),
        "train_char_budget": train_char_budget,
        "val_char_budget": val_char_budget,
        "train_story_count": len(train_story_hashes),
        "val_story_count": len(val_story_hashes),
        "train_folded_text_sha256": sha256_text(train_text),
        "val_folded_text_sha256": sha256_text(val_text),
        "story_hash_disjoint": True,
        "seed": seed,
    }
    _write_meta(meta)
    return CharCorpus(
        itos,
        train_ids,
        val_ids,
        len(train_text),
        len(val_text),
        provenance=meta,
    )


def load_tinystories_legacy_train_tail(
    *,
    train_char_budget: int = 8_000_000,
    val_char_budget: int = 400_000,
    val_fraction: float = 0.02,
    seed: int = 0,
    vocab_itos: str | None = None,
) -> CharCorpus:
    """Legacy loader: validation tail from the same ``train`` stream (not held-out at story level)."""
    from datasets import load_dataset

    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    ds = load_dataset(
        DATASET_NAME,
        split="train",
        streaming=True,
        revision=DATASET_REVISION,
    )
    raw_chunks: list[str] = []
    total = 0
    for row in ds:
        raw_chunks.append(normalize_text(row["text"]))
        total += len(raw_chunks[-1])
        if total >= train_char_budget + val_char_budget:
            break
    blob = "".join(raw_chunks)
    cut = int(len(blob) * (1.0 - val_fraction))
    train_raw = blob[:cut]
    val_raw = blob[cut:]
    if len(train_raw) > train_char_budget:
        train_raw = train_raw[:train_char_budget]
    if len(val_raw) > val_char_budget:
        val_raw = val_raw[:val_char_budget]

    if vocab_itos is not None:
        if len(vocab_itos) != VOCAB_SIZE:
            raise ValueError(f"vocab_itos len {len(vocab_itos)} != {VOCAB_SIZE}")
        itos = vocab_itos
    else:
        itos = build_vocab(train_raw, VOCAB_SIZE)
    train_ids, train_text = _encode_corpus(train_raw, itos)
    val_ids, val_text = _encode_corpus(val_raw, itos)

    meta = {
        "dataset": DATASET_NAME,
        "dataset_revision": DATASET_REVISION,
        "split_mode": "legacy_train_stream_tail",
        "held_out_claim_valid": False,
        "vocab_size": VOCAB_SIZE,
        "itos": itos,
        "train_chars": len(train_text),
        "val_chars": len(val_text),
        "train_char_budget": train_char_budget,
        "val_char_budget": val_char_budget,
        "val_fraction": val_fraction,
        "train_folded_text_sha256": sha256_text(train_text),
        "val_folded_text_sha256": sha256_text(val_text),
        "seed": seed,
    }
    _write_meta(meta)
    return CharCorpus(
        itos,
        train_ids,
        val_ids,
        len(train_text),
        len(val_text),
        provenance=meta,
    )


def load_tinystories(
    *,
    train_char_budget: int = 8_000_000,
    val_char_budget: int = 400_000,
    val_fraction: float = 0.02,
    seed: int = 0,
    vocab_itos: str | None = None,
    split_mode: str = "official",
) -> CharCorpus:
    """Load TinyStories with a documented split policy (default: official HF validation)."""
    if split_mode == "official":
        return load_tinystories_official(
            train_char_budget=train_char_budget,
            val_char_budget=val_char_budget,
            vocab_itos=vocab_itos,
            seed=seed,
        )
    if split_mode == "legacy_train_tail":
        return load_tinystories_legacy_train_tail(
            train_char_budget=train_char_budget,
            val_char_budget=val_char_budget,
            val_fraction=val_fraction,
            seed=seed,
            vocab_itos=vocab_itos,
        )
    raise ValueError(f"unknown split_mode {split_mode!r}")


def load_official_validation_corpus(
    *,
    val_char_budget: int = 400_000,
    vocab_itos: str,
) -> tuple[list[int], dict]:
    """Encode the official validation split only (no train streaming)."""
    stories = load_validation_stories(char_budget=val_char_budget)
    stoi = {c: i for i, c in enumerate(vocab_itos)}
    ids: list[int] = []
    folded_parts: list[str] = []
    for story in stories:
        folded = fold_to_vocab(story["normalized"], vocab_itos)
        folded_parts.append(folded)
        ids.extend(stoi[c] for c in folded)
    stream = "".join(folded_parts)[:val_char_budget]
    prov = {
        "dataset": DATASET_NAME,
        "dataset_revision": DATASET_REVISION,
        "split_mode": "official_hf_validation_only",
        "val_chars": len(stream),
        "val_char_budget": val_char_budget,
        "validation_folded_text_sha256": sha256_text(stream),
        "story_count": len(stories),
        "held_out_claim_valid": True,
    }
    return ids, prov


def load_validation_stories(*, char_budget: int) -> list[dict]:
    """Stream the official HF validation split up to a character budget."""
    from datasets import load_dataset

    ds = load_dataset(
        DATASET_NAME,
        split="validation",
        streaming=True,
        revision=DATASET_REVISION,
    )
    stories: list[dict] = []
    total = 0
    for index, row in enumerate(ds):
        norm = normalize_text(row["text"])
        stories.append(
            {
                "index": index,
                "normalized": norm,
                "text_sha256": sha256_text(norm),
            }
        )
        total += len(norm)
        if total >= char_budget:
            break
    return stories


def sample_windows(
    ids: list[int],
    batch: int,
    seq_len: int,
    rng,
) -> "torch.Tensor":
    import torch

    if len(ids) <= seq_len:
        raise ValueError("corpus shorter than seq_len")
    starts = rng.integers(0, len(ids) - seq_len, size=batch)
    rows = [ids[s : s + seq_len + 1] for s in starts]
    return torch.tensor(rows, dtype=torch.long)