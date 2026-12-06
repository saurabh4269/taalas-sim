"""TinyStories character corpus for the fixed 32-symbol hardware vocab."""

from __future__ import annotations

import json
from collections import Counter
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
VOCAB_SIZE = 32
CACHE_DIR = ROOT / "runs" / "data"
META_PATH = CACHE_DIR / "tinystories_meta.json"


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

    @property
    def stoi(self) -> dict[str, int]:
        return {c: i for i, c in enumerate(self.itos)}

    def encode(self, text: str) -> list[int]:
        st = self.stoi
        return [st[c] for c in text]


def load_tinystories(
    *,
    train_char_budget: int = 8_000_000,
    val_char_budget: int = 400_000,
    val_fraction: float = 0.02,
    seed: int = 0,
    vocab_itos: str | None = None,
) -> CharCorpus:
    """Stream TinyStories, build a 32-char vocab, return encoded train/val ids."""
    from datasets import load_dataset

    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    ds = load_dataset("roneneldan/TinyStories", split="train", streaming=True)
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
    train_text = fold_to_vocab(train_raw, itos)
    val_text = fold_to_vocab(val_raw, itos)
    stoi = {c: i for i, c in enumerate(itos)}
    train_ids = [stoi[c] for c in train_text]
    val_ids = [stoi[c] for c in val_text]

    meta = {
        "dataset": "roneneldan/TinyStories",
        "vocab_size": VOCAB_SIZE,
        "itos": itos,
        "train_chars": len(train_text),
        "val_chars": len(val_text),
        "train_char_budget": train_char_budget,
        "val_char_budget": val_char_budget,
        "val_fraction": val_fraction,
        "seed": seed,
    }
    META_PATH.write_text(json.dumps(meta, indent=2) + "\n")
    return CharCorpus(itos, train_ids, val_ids, len(train_text), len(val_text))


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