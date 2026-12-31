#!/usr/bin/env python3
"""Re-evaluate datapath_gate_ok INIT leaf census using each receipt's macro_trits (ADR-118).

Does not mutate committed receipt JSON; writes ``results/datapath_reeval_v1.json``.
"""

from __future__ import annotations

import argparse
import copy
import json
from collections import defaultdict
from pathlib import Path
from typing import Any, Iterable

from eval.receipts import load_receipt
from eval.track_c.prospective_v1 import sha256_file
from fpga.p_storage.verify_ooc_datapath import expected_weight_leaves

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_OUT = ROOT / "results" / "datapath_reeval_v1.json"

INIT_STYLES = frozenset({"init_p", "init_s", "lut"})


def cohort_label(path: Path) -> str:
    s = str(path).replace("\\", "/")
    if "sealed/prospective_v1/" in s:
        return "prospective_v1"
    if "sealed/t32_clean_v1/" in s:
        return "t32_clean_v1"
    if "t16_clean_v1" in s:
        return "t16_clean_v1"
    if "t2_clean_v1" in s:
        return "t2_clean_v1"
    if "pilot7_clean_v1" in s:
        return "pilot7_clean_v1"
    return "other"


def iter_cohort_receipt_paths() -> list[Path]:
    paths: list[Path] = []
    for pattern in (
        "results/p_storage_*_pilot7_clean_v1.json",
        "results/p_storage_*_t2_clean_v1.json",
        "results/p_storage_*_t16_clean_v1.json",
    ):
        paths.extend(sorted(ROOT.glob(pattern)))
    t32_root = ROOT / "sealed" / "t32_clean_v1"
    if t32_root.is_dir():
        for seed in sorted(t32_root.glob("seed*")):
            paths.extend(sorted(seed.glob("p_storage_*.json")))
    pr_root = ROOT / "sealed" / "prospective_v1"
    if pr_root.is_dir():
        for seed in ("seed7", "seed13", "seed29"):
            sub = pr_root / seed
            if sub.is_dir():
                paths.extend(sorted(sub.glob("p_storage_*.json")))
    return paths


def corrected_datapath_gate_ok(receipt: dict[str, Any]) -> tuple[bool | None, dict[str, Any]]:
    """Infer corrected gate from stored census + macro_trits (INIT leaf sub-check only)."""
    res = receipt.get("resources") or {}
    stored = res.get("datapath_gate_ok")
    style = str(receipt.get("storage_style") or "").lower()
    p = int(receipt.get("read_parallelism_p") or 0)
    n_trits = int(receipt.get("macro_trits") or 2048)
    weight_init = res.get("weight_init_leaves")
    expected_stored = res.get("expected_weight_init_leaves")
    expected_correct = expected_weight_leaves(style, p, n_trits)

    meta = {
        "macro_trits": n_trits,
        "weight_init_leaves": weight_init,
        "expected_weight_init_leaves_stored": expected_stored,
        "expected_weight_init_leaves_correct": expected_correct,
    }

    if stored is True:
        return True, meta

    if style not in INIT_STYLES or expected_correct is None:
        return stored if isinstance(stored, bool) else None, meta

    leaf_ok_correct = weight_init == expected_correct
    wrong_expected_stamp = (
        expected_stored is not None
        and expected_correct != expected_stored
        and leaf_ok_correct
    )
    if stored is False and wrong_expected_stamp:
        return True, meta
    if stored is False:
        return False, meta
    return stored if isinstance(stored, bool) else None, meta


def reeval_receipt(path: Path) -> dict[str, Any]:
    doc = load_receipt(path)
    digest = sha256_file(path)
    corrected, leaf_meta = corrected_datapath_gate_ok(doc)
    stored = (doc.get("resources") or {}).get("datapath_gate_ok")
    flipped = (
        isinstance(stored, bool)
        and isinstance(corrected, bool)
        and stored != corrected
    )
    rel = str(path.relative_to(ROOT)) if path.is_relative_to(ROOT) else str(path)
    return {
        "path": rel,
        "sha256": digest,
        "cohort": cohort_label(path),
        "image_id": doc.get("image_id"),
        "storage_style": doc.get("storage_style"),
        "read_parallelism_p": doc.get("read_parallelism_p"),
        "datapath_gate_ok_stored": stored,
        "datapath_gate_ok_corrected": corrected,
        "flag_flipped": flipped,
        **leaf_meta,
    }


def summarize(rows: Iterable[dict[str, Any]]) -> dict[str, Any]:
    rows = list(rows)
    flips = [r for r in rows if r.get("flag_flipped")]
    by_cohort: dict[str, dict[str, int]] = defaultdict(lambda: {"total": 0, "flipped": 0})
    by_cohort_family: dict[str, dict[str, int]] = defaultdict(lambda: defaultdict(int))
    for r in rows:
        c = str(r.get("cohort") or "other")
        by_cohort[c]["total"] += 1
        fam = str(r.get("storage_style") or "unknown")
        if r.get("flag_flipped"):
            by_cohort[c]["flipped"] += 1
            by_cohort_family[c][fam] += 1
    return {
        "receipt_count": len(rows),
        "flip_count": len(flips),
        "by_cohort": dict(by_cohort),
        "flip_by_cohort_family": {
            c: dict(sorted(fams.items())) for c, fams in sorted(by_cohort_family.items())
        },
    }


def run_reeval(*, out_path: Path | None = None) -> dict[str, Any]:
    paths = iter_cohort_receipt_paths()
    rows = [reeval_receipt(p) for p in paths]
    summary = summarize(rows)
    doc = {
        "schema": "taalas-datapath-reeval-v1",
        "adr": "ADR-118",
        "note": (
            "Corrected datapath_gate_ok flips INIT families when weight_init_leaves "
            "matches macro_trits-based expected but stored expected used N=2048 default."
        ),
        "summary": summary,
        "receipts": rows,
    }
    out = out_path or DEFAULT_OUT
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(doc, indent=2) + "\n")
    doc["output_path"] = str(out)
    return doc


def apply_corrected_datapath_flags(
    receipts: list[dict[str, Any]],
    corrected: dict[str, bool],
) -> list[dict[str, Any]]:
    out: list[dict[str, Any]] = []
    for rec in receipts:
        doc = copy.deepcopy(rec)
        path = str(doc.get("_path") or "")
        rel = ""
        try:
            rel = str(Path(path).relative_to(ROOT))
        except ValueError:
            rel = path
        flag = corrected.get(rel)
        if flag is None and path:
            flag = corrected.get(path)
        if flag is not None:
            res = dict(doc.get("resources") or {})
            res["datapath_gate_ok"] = flag
            doc["resources"] = res
        out.append(doc)
    return out


def lookup_corrected_flags(rows: list[dict[str, Any]]) -> dict[str, bool]:
    out: dict[str, bool] = {}
    for row in rows:
        rel = str(row.get("path") or "")
        corr = row.get("datapath_gate_ok_corrected")
        if isinstance(corr, bool):
            out[rel] = corr
            sha = str(row.get("sha256") or "")
            if sha:
                out[sha] = corr
    return out


def main() -> None:
    ap = argparse.ArgumentParser(description="Datapath gate N-trits re-evaluation sidecar")
    ap.add_argument("--out", type=Path, default=DEFAULT_OUT)
    args = ap.parse_args()
    doc = run_reeval(out_path=args.out)
    print(json.dumps(doc["summary"], indent=2))


if __name__ == "__main__":
    main()