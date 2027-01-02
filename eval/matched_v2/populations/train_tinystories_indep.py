#!/usr/bin/env python3
"""Train one TinyStories ternary checkpoint (primary regime, ternary-only)."""

from __future__ import annotations

import argparse
import json
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

import torch

from model.dataset_tinystories import VOCAB_SIZE, load_tinystories
from model.train import TernaryLM, export_checkpoint, set_seed
from model.train_real import train_loop

# Match model/checkpoint/train_meta.json
PRIMARY_STEPS = 2500
PRIMARY_BATCH = 32
PRIMARY_SEQ = 127
PRIMARY_LR = 0.003
PRIMARY_TRAIN_CHARS = 6_000_000
PRIMARY_VAL_CHARS = 300_000
PRIMARY_EVAL_EVERY = 100


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument(
        "--out",
        type=Path,
        default=None,
        help="default: results/.../checkpoints/tinystories_seed_<seed>",
    )
    ap.add_argument("--threads", type=int, default=4)
    args = ap.parse_args()
    out = args.out or (
        ROOT
        / "results/matched_v2/populations/checkpoints/tinystories_seed_{}".format(
            args.seed
        )
    )

    set_seed(args.seed)
    torch.set_num_threads(args.threads)
    wall0 = time.time()
    corpus = load_tinystories(
        train_char_budget=PRIMARY_TRAIN_CHARS,
        val_char_budget=PRIMARY_VAL_CHARS,
        seed=args.seed,
        split_mode="official",
    )
    if len(corpus.itos) != VOCAB_SIZE:
        raise SystemExit(f"vocab {len(corpus.itos)} != {VOCAB_SIZE}")

    ter_model = TernaryLM(len(corpus.itos))
    ter_stats = train_loop(
        "ternary",
        ter_model,
        corpus.train_ids,
        corpus.val_ids,
        steps=PRIMARY_STEPS,
        batch=PRIMARY_BATCH,
        seq_len=PRIMARY_SEQ,
        lr=PRIMARY_LR,
        eval_every=PRIMARY_EVAL_EVERY,
        seed=args.seed + 2,
    )

    export_meta = {
        "steps": PRIMARY_STEPS,
        "final_loss": ter_stats["final_val_loss"],
        "best_loss": min(p["val_loss"] for p in ter_stats["val_points"]),
        "seconds": ter_stats["seconds"],
        "vocab_size": len(corpus.itos),
        "corpus_chars": corpus.train_chars,
        "val_chars": corpus.val_chars,
        "seed": args.seed,
        "seq": PRIMARY_SEQ,
        "batch": PRIMARY_BATCH,
        "lr": PRIMARY_LR,
        "dataset": "TinyStories",
        "training_regime": "matched_primary_train_real_ternary_only",
        "eval_every": PRIMARY_EVAL_EVERY,
        "wall_seconds_including_export": None,
    }
    export_checkpoint(ter_model, corpus.itos, out, export_meta)
    try:
        from model.train import export_parity

        sample = corpus.val_ids[: min(96, len(corpus.val_ids) - 1)]
        export_meta["export_parity"] = export_parity(ter_model, out, sample)
    except Exception as exc:  # ankhdjet optional on cloud VM
        export_meta["export_parity"] = {"skipped": str(exc)}
    export_meta["wall_seconds_including_export"] = round(time.time() - wall0, 2)
    (out / "train_meta.json").write_text(json.dumps(export_meta, indent=2) + "\n")
    print(
        f"wrote {out} final_val_loss={export_meta['final_loss']:.4f} "
        f"wall={export_meta['wall_seconds_including_export']}s",
        flush=True,
    )


if __name__ == "__main__":
    main()