#!/usr/bin/env python3
"""Stage 2: seal numerical predictions from corrected-source receipts only."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Iterator

from eval.geometry_reuse_v1_lib import NON_LOGIC_STYLES, packed_triplet, prediction_key
from eval.matched_v2.prospective.geometry_reuse_protocol import (
    CORRECTED_COHORT,
    CORRECTED_REFERENCE_ATTEMPT_PLACEHOLDER,
    IMPLEMENTATION_SEEDS,
    PREDICTIONS_PATH,
    PROTOCOL_PATH,
    ROOT,
    STORAGE_STYLES,
    WIDTHS_P_CORRECTED,
    canonical_json,
    load_protocol,
    sha256_bytes,
)

LOGIC_STYLE = "logic_inferred"


def iter_corrected_source_receipts(root: Path) -> Iterator[Path]:
    """Discover corrected T16 receipts under matched_v2 layout."""
    base = root / "results/matched_v2/core"
    if not base.is_dir():
        return
    for path in sorted(base.rglob("T16/*.json")):
        if path.suffix == ".json":
            yield path


def receipt_coordinates(path: Path, doc: dict[str, Any]) -> tuple[int, str, int] | None:
    p = doc.get("read_parallelism_p") or doc.get("p")
    seed = (doc.get("seed") or {}).get("implementation")
    style = doc.get("storage_style")
    if p is None or seed is None or style is None:
        return None
    return int(p), str(style), int(seed)


def index_corrected_sources(root: Path) -> dict[str, tuple[Path, dict[str, Any]]]:
    out: dict[str, tuple[Path, dict[str, Any]]] = {}
    for path in iter_corrected_source_receipts(root):
        doc = json.loads(path.read_text())
        if doc.get("image_id") != "T16":
            continue
        coords = receipt_coordinates(path, doc)
        if coords is None:
            continue
        p, style, seed = coords
        key = prediction_key(p=p, style=style, seed=seed)
        out[key] = (path, doc)
    return out


def resolve_row(
    root: Path,
    indexed: dict[str, tuple[Path, dict[str, Any]]],
    *,
    p: int,
    style: str,
    seed: int,
) -> dict[str, Any]:
    key = prediction_key(p=p, style=style, seed=seed)
    entry: dict[str, Any] = {
        "key": key,
        "p": p,
        "storage_style": style,
        "implementation_seed": seed,
    }
    direct = indexed.get(key)
    if direct is None and style in NON_LOGIC_STYLES:
        fb_key = prediction_key(p=p, style=style, seed=7)
        direct = indexed.get(fb_key)
        if direct is not None:
            entry["reference_resolution"] = "corrected_seed7_packed_fallback"
        else:
            entry["reference_resolution"] = "missing_corrected_source"
    elif direct is not None:
        entry["reference_resolution"] = "direct_corrected_receipt"
    else:
        entry["reference_resolution"] = "missing_corrected_source"

    if direct is None:
        return entry
    ref_path, ref_doc = direct
    entry["reference_receipt"] = str(ref_path.relative_to(root))
    entry["reference_attempt"] = ref_doc.get("attempt_id") or CORRECTED_REFERENCE_ATTEMPT_PLACEHOLDER
    trip = packed_triplet(ref_doc)
    if trip is None:
        entry["prediction_status"] = "reference_missing_packed_metrics"
        return entry
    lutx, ffx, bram = trip
    entry["predicted"] = {
        "slice_lutx": lutx,
        "slice_ffx": ffx,
        "ramb36_equiv": bram,
    }
    res = ref_doc.get("resources") or {}
    entry["reference_routed_fmax_mhz"] = res.get("routed_fmax_mhz")
    return entry


def build_predictions_document(root: Path, protocol: dict[str, Any]) -> dict[str, Any]:
    indexed = index_corrected_sources(root)
    if not indexed:
        raise SystemExit(
            "no corrected-source T16 receipts under results/matched_v2/core; "
            "refuse to mint predictions seal"
        )
    rows: list[dict[str, Any]] = []
    for p in WIDTHS_P_CORRECTED:
        for style in STORAGE_STYLES:
            for seed in IMPLEMENTATION_SEEDS:
                rows.append(resolve_row(root, indexed, p=p, style=style, seed=seed))
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    body: dict[str, Any] = {
        "schema": "taalas-matched-v2-prospective-predictions-v1",
        "phase": "predictions",
        "status": "frozen",
        "cohort": CORRECTED_COHORT,
        "created_at_utc": now,
        "created_before_target_eda": True,
        "protocol_sha256": protocol["protocol_sha256"],
        "protocol_path": str(PROTOCOL_PATH.relative_to(root)),
        "source_population": "corrected_matched_v2_T16_only",
        "forbidden_sources": protocol["corrected_reference_rule"]["forbidden_sources"],
        "analysis_script_sha256": protocol["analysis_script_sha256"],
        "prediction_rows": rows,
    }
    body["predictions_sha256"] = sha256_bytes(canonical_json(body).encode())
    return body


def main() -> int:
    ap = argparse.ArgumentParser(description="Seal corrected-source numerical predictions")
    ap.add_argument("--protocol", type=Path, default=PROTOCOL_PATH)
    ap.add_argument("--out", type=Path, default=PREDICTIONS_PATH)
    ap.add_argument("--allow-partial", action="store_true", help="unverified; not for prospective seal")
    args = ap.parse_args()
    if not args.protocol.is_file():
        print(f"missing protocol {args.protocol}", file=sys.stderr)
        return 2
    protocol = load_protocol()
    try:
        doc = build_predictions_document(ROOT, protocol)
    except SystemExit as e:
        if args.allow_partial:
            print(e, file=sys.stderr)
            return 2
        raise
    missing = [r for r in doc["prediction_rows"] if "predicted" not in r]
    if missing and not args.allow_partial:
        print(
            f"refuse seal: {len(missing)} rows lack predictions "
            f"(corrected reference incomplete)",
            file=sys.stderr,
        )
        return 2
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2) + "\n")
    (args.out.parent / f"{args.out.stem}.sha256").write_text(
        doc["predictions_sha256"] + "\n"
    )
    print(f"wrote {args.out} rows={len(doc['prediction_rows'])} missing={len(missing)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())