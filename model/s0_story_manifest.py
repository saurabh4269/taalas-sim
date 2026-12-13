"""S0 E15 frozen story-level held-out evaluation manifest (seed 701)."""

from __future__ import annotations

import hashlib
import json
from dataclasses import dataclass, field
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_MANIFEST = ROOT / "model" / "s0_eval_manifest.json"

from model.dataset_tinystories import (  # noqa: E402
    DATASET_NAME,
    DATASET_REVISION,
    VOCAB_SIZE,
    fold_to_vocab,
    normalize_text,
    sha256_text,
)

S0_EVAL_SEED = 701
S0_WINDOW_LEN = 128
S0_PREDICTIONS_PER_WINDOW = S0_WINDOW_LEN - 1
TARGET_STORY_WINDOWS = 800
MIN_NEXT_CHAR_PREDICTIONS = 100_000
PRIMARY_TRAIN_CHAR_BUDGET = 6_000_000
NEAR_DUP_JACCARD_THRESHOLD = 0.8
FIVE_GRAM_SIZE = 5
# Cap text length for five-gram Jaccard (full stories can be very long).
NEAR_DUP_MAX_CHARS = 512


def story_order_digest(*, row_index: int, evaluation_seed: int = S0_EVAL_SEED) -> str:
    payload = {
        "dataset_revision": DATASET_REVISION,
        "evaluation_seed": evaluation_seed,
        "row_index": row_index,
        "split": "validation",
    }
    return hashlib.sha256(json.dumps(payload, sort_keys=True).encode()).hexdigest()


def window_offset_digest(
    *,
    row_index: int,
    window_slot: int,
    evaluation_seed: int = S0_EVAL_SEED,
) -> str:
    payload = {
        "dataset_revision": DATASET_REVISION,
        "evaluation_seed": evaluation_seed,
        "row_index": row_index,
        "split": "validation",
        "window_slot": window_slot,
    }
    return hashlib.sha256(json.dumps(payload, sort_keys=True).encode()).hexdigest()


def char_fivegrams(text: str) -> set[str]:
    if len(text) < FIVE_GRAM_SIZE:
        return {text} if text else set()
    return {text[i : i + FIVE_GRAM_SIZE] for i in range(len(text) - FIVE_GRAM_SIZE + 1)}


def fivegram_jaccard(a: str, b: str) -> float:
    ga, gb = char_fivegrams(a), char_fivegrams(b)
    if not ga and not gb:
        return 1.0
    union = len(ga | gb)
    if union == 0:
        return 0.0
    return len(ga & gb) / union


def _train_fivegram_index(train_stories: list[dict]) -> dict[str, list[int]]:
    index: dict[str, list[int]] = {}
    for story_i, story in enumerate(train_stories):
        for gram in char_fivegrams(story["folded_text"]):
            index.setdefault(gram, []).append(story_i)
    return index


def _gram_sets_for_near_dup(folded: str) -> set[str]:
    return char_fivegrams(folded[:NEAR_DUP_MAX_CHARS])


def _precompute_train_gram_sets(train_stories: list[dict]) -> list[set[str]]:
    return [_gram_sets_for_near_dup(s["folded_text"]) for s in train_stories]


def max_train_fivegram_jaccard_sets(
    val_grams: set[str],
    train_stories: list[dict],
    train_gram_sets: list[set[str]],
    gram_index: dict[str, list[int]],
) -> tuple[float, int | None]:
    candidate_ids: set[int] = set()
    for gram in val_grams:
        for story_i in gram_index.get(gram, ()):
            candidate_ids.add(story_i)
    if not candidate_ids and train_stories:
        candidate_ids = set(range(min(32, len(train_stories))))
    if len(candidate_ids) > 48:
        candidate_ids = set(sorted(candidate_ids)[:48])
    best = 0.0
    best_row: int | None = None
    for story_i in candidate_ids:
        tg = train_gram_sets[story_i]
        union = len(val_grams | tg)
        if union == 0:
            j = 1.0
        else:
            j = len(val_grams & tg) / union
        if j > best:
            best = j
            best_row = train_stories[story_i]["row_index"]
    return best, best_row


def _fingerprint_window(text: str) -> int:
    base = 911382323
    mod = (1 << 64) - 1
    h = 0
    for ch in text:
        h = (h * base + ord(ch)) % mod
    return h


def _window_in_train(snippet: str, fps: set[int]) -> bool:
    """Membership test using 64-bit rolling fingerprints (negligible collision at N≈6e6)."""
    if len(snippet) != S0_WINDOW_LEN:
        return False
    return _fingerprint_window(snippet) in fps


def _rolling_window_fingerprints(text: str, winlen: int) -> set[int]:
    """Fast 64-bit rolling fingerprints for exact-length window membership."""
    if len(text) < winlen:
        return set()
    base = 911382323
    mod = (1 << 64) - 1
    powL = pow(base, winlen - 1, mod)
    out: set[int] = set()
    h = 0
    for i, ch in enumerate(text):
        h = (h * base + ord(ch)) % mod
        if i >= winlen - 1:
            if i >= winlen:
                h = (h - ord(text[i - winlen]) * powL) % mod
            out.add(h)
    return out


def manifest_body_digest(data: dict) -> str:
    payload = {k: v for k, v in data.items() if k not in ("manifest_sha256", "manifest_frozen_at_utc")}
    return hashlib.sha256(json.dumps(payload, sort_keys=True).encode()).hexdigest()


def _load_train_prefix_stories(*, vocab_itos: str, train_char_budget: int) -> tuple[str, list[dict]]:
    from datasets import load_dataset

    ds = load_dataset(
        DATASET_NAME,
        split="train",
        streaming=True,
        revision=DATASET_REVISION,
    )
    folded_chunks: list[str] = []
    stories: list[dict] = []
    total = 0
    for row_index, row in enumerate(ds):
        if total >= train_char_budget:
            break
        raw = row["text"]
        norm = normalize_text(raw)
        folded = fold_to_vocab(norm, vocab_itos)
        if not folded:
            continue
        remaining = train_char_budget - total
        piece = folded[:remaining]
        if not piece:
            continue
        stories.append(
            {
                "split": "train",
                "row_index": row_index,
                "raw_sha256": sha256_text(raw),
                "normalized_sha256": sha256_text(norm),
                "folded_sha256": sha256_text(piece),
                "folded_text": piece,
            }
        )
        folded_chunks.append(piece)
        total += len(piece)
    prefix = "".join(folded_chunks)[:train_char_budget]
    return prefix, stories


def _load_all_validation_rows() -> list[dict]:
    from model.dataset_tinystories import load_validation_stories

    stories = load_validation_stories(char_budget=50_000_000)
    return [
        {
            "split": "validation",
            "row_index": story["index"],
            "raw_sha256": story["text_sha256"],
            "normalized_sha256": story["text_sha256"],
            "normalized": story["normalized"],
        }
        for story in stories
    ]


def _legal_window_span(folded_len: int, *, window_len: int) -> int:
    if folded_len < window_len:
        return 0
    return folded_len - window_len + 1


def _pick_window_offset(
    *,
    row_index: int,
    window_slot: int,
    folded_len: int,
    window_len: int = S0_WINDOW_LEN,
) -> int | None:
    span = _legal_window_span(folded_len, window_len=window_len)
    if span <= 0:
        return None
    digest = window_offset_digest(row_index=row_index, window_slot=window_slot)
    return int(digest[:16], 16) % span


def _used_ranges_for_story(windows: list[dict], row_index: int) -> list[tuple[int, int]]:
    ranges: list[tuple[int, int]] = []
    for w in windows:
        if w["row_index"] != row_index:
            continue
        start = w["char_start_in_story"]
        end = start + w["window_len"]
        ranges.append((start, end))
    return ranges


def _overlaps_existing(start: int, end: int, ranges: list[tuple[int, int]]) -> bool:
    for a, b in ranges:
        if start < b and end > a:
            return True
    return False


@dataclass
class ManifestBuildStats:
    validation_rows_scanned: int = 0
    near_duplicate_rejects: int = 0
    train_story_hash_overlap_rejects: int = 0
    train_window_overlap_rejects: int = 0
    too_short_rejects: int = 0


def build_s0_manifest(
    *,
    vocab_itos: str,
    evaluation_seed: int = S0_EVAL_SEED,
    train_char_budget: int = PRIMARY_TRAIN_CHAR_BUDGET,
    target_story_windows: int = TARGET_STORY_WINDOWS,
    min_predictions: int = MIN_NEXT_CHAR_PREDICTIONS,
    freeze_timestamp: bool = True,
    near_duplicate_check: bool = True,
) -> dict:
    if len(vocab_itos) != VOCAB_SIZE:
        raise ValueError(f"vocab_itos length {len(vocab_itos)} != {VOCAB_SIZE}")

    import time

    _t0 = time.monotonic()

    train_prefix, train_stories = _load_train_prefix_stories(
        vocab_itos=vocab_itos,
        train_char_budget=train_char_budget,
    )
    train_window_fps = _rolling_window_fingerprints(train_prefix, S0_WINDOW_LEN)
    _t1 = time.monotonic()
    train_norm_hashes = {s["normalized_sha256"] for s in train_stories}
    train_folded_hashes = {s["folded_sha256"] for s in train_stories}
    train_gram_index = _train_fivegram_index(train_stories)
    train_gram_sets = _precompute_train_gram_sets(train_stories)

    val_rows = _load_all_validation_rows()
    _t2 = time.monotonic()
    stats = ManifestBuildStats(validation_rows_scanned=len(val_rows))

    enriched: list[dict] = []
    for row in val_rows:
        folded = fold_to_vocab(row["normalized"], vocab_itos)
        row = dict(row)
        row["folded_text"] = folded
        row["folded_sha256"] = sha256_text(folded)
        row["order_key"] = story_order_digest(row_index=row["row_index"], evaluation_seed=evaluation_seed)
        enriched.append(row)

    enriched.sort(key=lambda r: r["order_key"])
    _t3 = time.monotonic()

    windows: list[dict] = []
    near_dup_flags: list[dict] = []

    stoi = {c: i for i, c in enumerate(vocab_itos)}

    for row in enriched:
        folded = row["folded_text"]
        if len(folded) < S0_WINDOW_LEN:
            stats.too_short_rejects += 1
            continue
        if row["normalized_sha256"] in train_norm_hashes or row["folded_sha256"] in train_folded_hashes:
            stats.train_story_hash_overlap_rejects += 1
            continue

        offset = _pick_window_offset(row_index=row["row_index"], window_slot=0, folded_len=len(folded))
        assert offset is not None
        snippet = folded[offset : offset + S0_WINDOW_LEN]
        if _window_in_train(snippet, train_window_fps):
            stats.train_window_overlap_rejects += 1
            continue

        if near_duplicate_check:
            jacc, train_row = max_train_fivegram_jaccard_sets(
                _gram_sets_for_near_dup(folded),
                train_stories,
                train_gram_sets,
                train_gram_index,
            )
            if jacc >= NEAR_DUP_JACCARD_THRESHOLD:
                stats.near_duplicate_rejects += 1
                near_dup_flags.append(
                    {
                        "row_index": row["row_index"],
                        "near_duplicate_train_row_index": train_row,
                        "folded_fivegram_jaccard": jacc,
                    }
                )
                continue

        token_ids = [stoi[c] for c in snippet]
        windows.append(
            {
                "window_id": f"s0_w{len(windows)}",
                "row_index": row["row_index"],
                "window_slot": 0,
                "window_len": S0_WINDOW_LEN,
                "char_start_in_story": offset,
                "predictions": S0_PREDICTIONS_PER_WINDOW,
                "token_ids": token_ids,
                "folded_window_sha256": sha256_text(snippet),
                "story_folded_sha256": row["folded_sha256"],
                "story_normalized_sha256": row["normalized_sha256"],
            }
        )
        if len(windows) >= target_story_windows:
            break
    _t3a = time.monotonic()

    # Deterministic round-robin fallback for extra non-overlapping windows.
    story_order = sorted({w["row_index"] for w in windows})
    eligible_by_row = {r["row_index"]: r for r in enriched if len(r["folded_text"]) >= S0_WINDOW_LEN}
    slot = 1
    max_fallback_slots = 512
    while sum(w["predictions"] for w in windows) < min_predictions and slot <= max_fallback_slots:
        progressed = False
        for row_index in story_order:
            row = eligible_by_row.get(row_index)
            if row is None:
                continue
            folded = row["folded_text"]
            ranges = _used_ranges_for_story(windows, row_index)
            offset = _pick_window_offset(row_index=row_index, window_slot=slot, folded_len=len(folded))
            if offset is None:
                continue
            end = offset + S0_WINDOW_LEN
            if _overlaps_existing(offset, end, ranges):
                continue
            snippet = folded[offset:end]
            if _window_in_train(snippet, train_window_fps):
                continue
            token_ids = [stoi[c] for c in snippet]
            windows.append(
                {
                    "window_id": f"s0_w{len(windows)}",
                    "row_index": row_index,
                    "window_slot": slot,
                    "window_len": S0_WINDOW_LEN,
                    "char_start_in_story": offset,
                    "predictions": S0_PREDICTIONS_PER_WINDOW,
                    "token_ids": token_ids,
                    "folded_window_sha256": sha256_text(snippet),
                    "story_folded_sha256": row["folded_sha256"],
                    "story_normalized_sha256": row["normalized_sha256"],
                }
            )
            progressed = True
            if sum(w["predictions"] for w in windows) >= min_predictions:
                break
        if not progressed:
            break
        slot += 1

    total_predictions = sum(w["predictions"] for w in windows)
    _t4 = time.monotonic()
    data: dict[str, Any] = {
        "spec": "S0 E15 held-out story manifest",
        "dataset": DATASET_NAME,
        "dataset_revision": DATASET_REVISION,
        "evaluation_seed": evaluation_seed,
        "vocab_itos": vocab_itos,
        "train_char_budget": train_char_budget,
        "train_folded_prefix_sha256": sha256_text(train_prefix),
        "train_window_overlap_method": "rolling_64bit_fingerprint",
        "near_duplicate_max_chars": NEAR_DUP_MAX_CHARS,
        "near_duplicate_candidate_cap": 48,
        "train_story_count_in_prefix": len(train_stories),
        "validation_rows_scanned": stats.validation_rows_scanned,
        "target_story_windows": target_story_windows,
        "min_next_character_predictions": min_predictions,
        "window_len": S0_WINDOW_LEN,
        "held_out_claim_valid": total_predictions >= min_predictions,
        "selection_stats": {
            "too_short_rejects": stats.too_short_rejects,
            "train_story_hash_overlap_rejects": stats.train_story_hash_overlap_rejects,
            "train_window_overlap_rejects": stats.train_window_overlap_rejects,
            "near_duplicate_rejects": stats.near_duplicate_rejects,
        },
        "near_duplicate_examples": near_dup_flags[:20],
        "windows": windows,
        "next_character_predictions": total_predictions,
        "distinct_stories": len({w["row_index"] for w in windows}),
        "build_seconds": {
            "train_prefix": round(_t1 - _t0, 3),
            "validation_load": round(_t2 - _t1, 3),
            "enrich_sort": round(_t3 - _t2, 3),
            "primary_window_select": round(_t3a - _t3, 3),
            "fallback_select": round(_t4 - _t3a, 3),
        },
    }
    data["manifest_sha256"] = manifest_body_digest(data)
    if freeze_timestamp:
        data["manifest_frozen_at_utc"] = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    return data


def write_manifest(path: Path = DEFAULT_MANIFEST, **kwargs: Any) -> dict:
    data = build_s0_manifest(**kwargs)
    path.write_text(json.dumps(data, indent=2) + "\n")
    return data


def load_manifest(path: Path = DEFAULT_MANIFEST) -> dict:
    if not path.is_file():
        return write_manifest(path)
    return json.loads(path.read_text())


if __name__ == "__main__":
    vocab = json.loads((ROOT / "model" / "checkpoint" / "vocab.json").read_text())["itos"]
    data = write_manifest(vocab_itos=vocab)
    print(
        f"wrote {DEFAULT_MANIFEST} stories={data['distinct_stories']} "
        f"preds={data['next_character_predictions']} "
        f"sha={data['manifest_sha256'][:12]}"
    )