#!/usr/bin/env python3
"""Build a Zenodo + Hugging Face upload manifest. Does not publish or upload."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# Large logs stay on the private dataset; git carries JSON summaries and receipts.
HF_DATASET = "saurabh4269/taalas-sim-runs"
ZENODO_PLACEHOLDER = "unassigned — deposit after FCCM acceptance"


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1 << 20), b""):
            digest.update(block)
    return digest.hexdigest()


def glob_files(patterns: list[str]) -> list[Path]:
    out: list[Path] = []
    for pat in patterns:
        out.extend(sorted(ROOT.glob(pat)))
    return [p for p in out if p.is_file()]


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--write", type=Path, default=ROOT / "results" / "archive_manifest.json")
    args = ap.parse_args()

    zenodo_globs = [
        "toolchain/pins.json",
        "flake.nix",
        "receipts/*.json",
        "results/*.json",
        "model/checkpoint/*.json",
        "model/checkpoint/vocab.json",
        "paper/main_anon.pdf",
        "docs/ARTIFACT.md",
    ]
    hf_globs = [
        "runs/fpga/**/*.log",
        "runs/fpga/**/*.time",
        "runs/physical/**",
        "receipts/*.json",
    ]

    def pack(globs: list[str], dest: str) -> list[dict]:
        rows = []
        for path in glob_files(globs):
            rel = str(path.relative_to(ROOT))
            rows.append(
                {
                    "path": rel,
                    "bytes": path.stat().st_size,
                    "sha256": sha256_file(path),
                    "dest": dest,
                }
            )
        return rows

    doc = {
        "kind": "archive-manifest-v1",
        "zenodo": {
            "doi": ZENODO_PLACEHOLDER,
            "title": "taalas-sim FCCM artifact (code + summarized results + receipts)",
            "files": pack(zenodo_globs, "zenodo"),
        },
        "huggingface_dataset": {
            "repo_id": HF_DATASET,
            "visibility": "private",
            "note": "Upload box run logs and large nextpnr/OpenROAD artifacts here; include upload_manifest.json",
            "files": pack(hf_globs, "huggingface"),
        },
        "publish": False,
        "upload_commands_hint": [
            "huggingface-cli upload saurabh4269/taalas-sim-runs ./runs --repo-type dataset",
            "zenodo deposit via web UI after tarball from results/archive_manifest.json file list",
        ],
    }
    args.write.parent.mkdir(parents=True, exist_ok=True)
    args.write.write_text(json.dumps(doc, indent=2) + "\n")
    print(args.write)


if __name__ == "__main__":
    main()