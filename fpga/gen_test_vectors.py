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
from model.golden_bind import PRIMARY_WEIGHTS_HEX_SHA256, weights_hex_digest
from model.reference import TinyModel
from model.s0_golden_corpus import write_s0_corpus

PRIMARY_WEIGHTS_HEX = ROOT / "fpga" / "gen" / "weights.hex"


def main() -> None:
    ckpt = ROOT / "model" / "checkpoint"
    reg = ROOT / "model" / "checkpoint_regression"
    out_dir = ROOT / "fpga" / "test_vectors"
    out_dir.mkdir(parents=True, exist_ok=True)

    for label, path, prompt, n_new, weights_hex in (
        (
            "primary_once_upon",
            ckpt,
            "once upon a time ",
            0,
            PRIMARY_WEIGHTS_HEX,
        ),
        (
            "regression_golden",
            reg,
            (ROOT / "model" / "corpus.txt").read_text().splitlines()[0] + "\n",
            0,
            None,
        ),
    ):
        if not (path / "model.safetensors").is_file():
            continue
        wh = weights_hex_digest(weights_hex) if weights_hex is not None else None
        model = TinyModel.from_checkpoint(path)
        fixed = FixedModel(model)
        text, logits_q = fixed.run(prompt, n_new)
        payload = {
            "checkpoint": checkpoint_manifest(path),
            "prompt": prompt,
            "n_new": n_new,
            "logits_q16": logits_q,
            "decoded": text,
        }
        if wh is not None:
            payload["weights_hex_sha256"] = wh
            payload["weights_hex_path"] = str(weights_hex.relative_to(ROOT))
        else:
            payload["weights_binding"] = "checkpoint_only_software_golden"
        dest = out_dir / f"{label}.json"
        dest.write_text(json.dumps(payload, indent=2) + "\n")
        print("wrote", dest, "weights", (wh or "n/a")[:12] if wh else "n/a")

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
    primary_wh = weights_hex_digest(PRIMARY_WEIGHTS_HEX)
    man.write_text(
        json.dumps(
            {
                "vectors": entries,
                "checkpoint": checkpoint_manifest(ckpt),
                "primary_weights_hex_sha256": primary_wh or PRIMARY_WEIGHTS_HEX_SHA256,
                "primary_weights_hex_path": str(PRIMARY_WEIGHTS_HEX.relative_to(ROOT)),
            },
            indent=2,
        )
        + "\n"
    )
    print("wrote", man)

    if (ckpt / "model.safetensors").is_file():
        s0_path = write_s0_corpus()
        if s0_path is not None:
            print("wrote", s0_path)


if __name__ == "__main__":
    main()