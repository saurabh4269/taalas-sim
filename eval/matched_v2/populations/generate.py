#!/usr/bin/env python3
"""Materialize Ext1 preregistered coefficient populations (derived / measured_software)."""

from __future__ import annotations

import hashlib
import json
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.populations.digests import (  # noqa: E402
    canonical_logical_trits_sha256,
    packed_words_op_payload_sha256,
    scheduled_op_codes_sha256,
)
from eval.matched_v2.populations.schedule import (  # noqa: E402
    op_packed_words,
    op_scheduled_coefficients,
    row_major_codes,
)
from eval.matched_v2.populations.stats import (  # noqa: E402
    distinct_init_payload_counts,
    trit_histogram_codes,
)
from eval.matched_v2.populations.transforms import (  # noqa: E402
    global_histogram_preserving_shuffle,
    op_block_word_repeat,
    zero_dominant_resample,
)
from eval.s0_oracle import CheckpointBundle, ProjectionWeights  # noqa: E402

PRIMARY_CKPT = ROOT / "model" / "checkpoint"
PREG = ROOT / "results" / "matched_v2" / "populations" / "preregistration" / "ext1_populations_prereg.json"
PREG_SHA = PREG.with_suffix(".json.sha256")
MANIFEST_DIR = ROOT / "results" / "matched_v2" / "populations" / "manifests"
ARCHIVE_DIR = MANIFEST_DIR / "archive"
INDEX_PATH = ROOT / "results" / "matched_v2" / "populations" / "population_index.json"
INDEP_CKPT_ROOT = ROOT / "results" / "matched_v2" / "populations" / "checkpoints"
WIDTHS = (8, 16, 32, 64)


@dataclass(frozen=True)
class ImageSpec:
    image_id: str
    pw: ProjectionWeights
    meta: dict[str, Any]


def _sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def assert_prereg_frozen() -> dict[str, Any]:
    if not PREG.is_file():
        raise SystemExit(f"missing preregistration {PREG}")
    digest = _sha256_file(PREG)
    if PREG_SHA.is_file():
        recorded = PREG_SHA.read_text().strip().split()[0]
        if recorded != digest:
            raise SystemExit("preregistration json changed after sha256 sidecar; update sidecar deliberately")
    else:
        PREG_SHA.write_text(f"{digest}  ext1_populations_prereg.json\n")
    return json.loads(PREG.read_text())


def _find_projection(bundle: CheckpointBundle, layer: int, suffix: str) -> ProjectionWeights:
    for pw in bundle.projections:
        if pw.layer == layer and pw.suffix == suffix:
            if pw.n_trits != 16384:
                raise ValueError(f"{pw.name} n_trits {pw.n_trits}")
            return pw
    raise LookupError(f"layer {layer} suffix {suffix}")


def _tinystories_checkpoint(seed: int) -> Path:
    out = INDEP_CKPT_ROOT / f"tinystories_seed_{seed}"
    if not (out / "model.safetensors").is_file():
        raise FileNotFoundError(
            f"missing TinyStories checkpoint {out}; run train_tinystories_indep.py --seed {seed}"
        )
    return out


def build_specs(prereg: dict[str, Any]) -> list[ImageSpec]:
    bundle = CheckpointBundle.load(PRIMARY_CKPT)
    b0_q = _find_projection(bundle, 0, "q")
    specs: list[ImageSpec] = []
    for row in prereg["planned_images"]:
        image_id = row["image_id"]
        if row["source"] == "primary_checkpoint_projection":
            proj = row["projection"]
            layer = int(proj[1])
            suffix = proj.split("_", 1)[1]
            pw = _find_projection(bundle, layer, suffix)
            specs.append(ImageSpec(image_id, pw, row))
        elif row["source"] == "independent_training_tinystories":
            seed = int(row["training_seed"])
            ckpt = _tinystories_checkpoint(seed)
            indep = CheckpointBundle.load(ckpt)
            pw = _find_projection(indep, 0, "q")
            meta = dict(row)
            meta["checkpoint_dir"] = str(ckpt.relative_to(ROOT))
            specs.append(ImageSpec(image_id, pw, meta))
        elif row["source"] == "constructed":
            transform = row["transform"]
            if transform == "global_histogram_preserving_shuffle":
                pw = global_histogram_preserving_shuffle(b0_q, seed=811)
            elif transform == "op_block_word_repeat":
                pw = op_block_word_repeat(b0_q)
            elif transform == "zero_dominant_resample":
                pw = zero_dominant_resample(b0_q, seed=903)
            else:
                raise ValueError(transform)
            specs.append(ImageSpec(image_id, pw, row))
        else:
            raise ValueError(row["source"])
    return specs


def manifest_for(spec: ImageSpec) -> dict[str, Any]:
    pw = spec.pw
    logical = row_major_codes(pw)
    by_p: dict[str, Any] = {}
    for p in WIDTHS:
        sched = op_scheduled_coefficients(pw, p)
        words = op_packed_words(pw, p)
        by_p[f"P{p}"] = {
            "p": p,
            "canonical_logical_trits_sha256": canonical_logical_trits_sha256(logical),
            "scheduled_op_codes_sha256": scheduled_op_codes_sha256(sched),
            "packed_words_op_payload_sha256": packed_words_op_payload_sha256(words, p),
            "trit_histogram_op_stream": trit_histogram_codes(sched),
            "init_payload_stats": distinct_init_payload_counts(sched, p, pw.n_trits),
        }
    return {
        "schema": "taalas-matched-v2-ext1-population-manifest-v1",
        "image_id": spec.image_id,
        "evidence_label": "derived",
        "geometry": {"n_trits": pw.n_trits, "i_dim": pw.i_dim, "j_dim": pw.j_dim},
        "projection": {"layer": pw.layer, "suffix": pw.suffix, "name": pw.name},
        "preregistration_row": spec.meta,
        "widths": by_p,
    }


def _archive_cor_corpus_specs(prereg: dict[str, Any]) -> list[ImageSpec]:
    """Rebuild archived short-corpus checkpoints for manifests/archive only."""
    specs: list[ImageSpec] = []
    for row in prereg.get("archived_images", []):
        image_id = row["image_id"]
        if not image_id.startswith("indep_ckpt_seed_"):
            continue
        seed = int(image_id.removeprefix("indep_ckpt_seed_").split("_", 1)[0])
        ckpt = INDEP_CKPT_ROOT / f"seed_{seed}"
        if not (ckpt / "model.safetensors").is_file():
            continue
        pw = _find_projection(CheckpointBundle.load(ckpt), 0, "q")
        meta = dict(row)
        meta["checkpoint_dir"] = str(ckpt.relative_to(ROOT))
        specs.append(ImageSpec(image_id, pw, meta))
    return specs


def write_all(*, include_archive: bool = True) -> Path:
    prereg = assert_prereg_frozen()
    specs = build_specs(prereg)
    MANIFEST_DIR.mkdir(parents=True, exist_ok=True)
    ARCHIVE_DIR.mkdir(parents=True, exist_ok=True)
    index: dict[str, Any] = {
        "schema": "taalas-matched-v2-ext1-population-index-v3",
        "preregistration_sha256": _sha256_file(PREG),
        "preregistration_version": prereg.get("version"),
        "role_counts": {},
        "images": [],
        "archived_images": [],
    }
    for spec in specs:
        doc = manifest_for(spec)
        role = str(spec.meta.get("role", "exploration"))
        doc["role"] = role
        out = MANIFEST_DIR / f"{spec.image_id}.json"
        out.write_text(json.dumps(doc, indent=2) + "\n")
        index["role_counts"][role] = index["role_counts"].get(role, 0) + 1
        index["images"].append(
            {
                "image_id": spec.image_id,
                "role": role,
                "manifest": str(out.relative_to(ROOT)),
                "canonical_logical_trits_sha256": doc["widths"]["P8"]["canonical_logical_trits_sha256"],
            }
        )
    if include_archive:
        for spec in _archive_cor_corpus_specs(prereg):
            doc = manifest_for(spec)
            role = str(spec.meta.get("role", "archived_exploration_only"))
            doc["role"] = role
            out = ARCHIVE_DIR / f"{spec.image_id}.json"
            out.write_text(json.dumps(doc, indent=2) + "\n")
            index["archived_images"].append(
                {
                    "image_id": spec.image_id,
                    "role": role,
                    "manifest": str(out.relative_to(ROOT)),
                }
            )
    INDEX_PATH.write_text(json.dumps(index, indent=2) + "\n")
    return INDEX_PATH


def main() -> None:
    path = write_all()
    print(path)


if __name__ == "__main__":
    main()