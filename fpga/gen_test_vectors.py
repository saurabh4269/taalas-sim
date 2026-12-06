#!/usr/bin/env python3
"""Write independent chip golden vectors (Q16 integer logits) for CI."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from fpga.fixed import FixedModel
import hashlib

from model.checkpoint_hash import checkpoint_manifest
from model.golden_bind import weights_hex_digest
from model.reference import TinyModel


def main() -> None:
    ckpt = ROOT / "model" / "checkpoint"
    reg = ROOT / "model" / "checkpoint_regression"
    out_dir = ROOT / "fpga" / "test_vectors"
    out_dir.mkdir(parents=True, exist_ok=True)
    weights_hex = ROOT / "fpga" / "gen" / "weights.hex"
    wh = weights_hex_digest(weights_hex)

    for label, path, prompt, n_new in (
        (
            "primary_once_upon",
            ckpt,
            "once upon a time ",
            0,
        ),
        (
            "regression_golden",
            reg,
            (ROOT / "model" / "corpus.txt").read_text().splitlines()[0] + "\n",
            0,
        ),
    ):
        if not (path / "model.safetensors").is_file():
            continue
        model = TinyModel.from_checkpoint(path)
        fixed = FixedModel(model)
        text, logits_q = fixed.run(prompt, n_new)
        payload = {
            "checkpoint": checkpoint_manifest(path),
            "weights_hex_sha256": wh,
            "prompt": prompt,
            "n_new": n_new,
            "logits_q16": logits_q,
            "decoded": text,
        }
        dest = out_dir / f"{label}.json"
        dest.write_text(json.dumps(payload, indent=2) + "\n")
        print("wrote", dest)

    man = out_dir / "manifest.json"
    entries = []
    for p in sorted(out_dir.glob("*.json")):
        if p.name == "manifest.json":
            continue
        entries.append(
            {
                "file": p.name,
                "sha256": hashlib.sha256(p.read_bytes()).hexdigest(),
            }
        )
    man.write_text(
        json.dumps(
            {
                "vectors": entries,
                "checkpoint": checkpoint_manifest(ckpt),
                "weights_hex_sha256": wh,
            },
            indent=2,
        )
        + "\n"
    )
    print("wrote", man)


if __name__ == "__main__":
    main()