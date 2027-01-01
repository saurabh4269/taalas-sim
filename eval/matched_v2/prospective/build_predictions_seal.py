#!/usr/bin/env python3
"""Stage 2b: seal numerical predictions from corrected-source receipts only."""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Iterator

from eval.geometry_reuse_v1_lib import NON_LOGIC_STYLES, packed_triplet, prediction_key
from eval.matched_v2.prospective.source_closure import validate_bound_resolved_sources
from eval.matched_v2.prospective.geometry_reuse_protocol import (
    CORRECTED_COHORT,
    CORRECTED_REFERENCE_ATTEMPT_PLACEHOLDER,
    CORE_FAMILY_BY_STORAGE_STYLE,
    IMPLEMENTATION_SEEDS,
    PREDICTIONS_DRAFT_PATH,
    PREDICTIONS_PATH,
    PROTOCOL_PATH,
    REFERENCE_IMAGE_ID,
    ROOT,
    STORAGE_STYLES,
    WIDTHS_P_CORRECTED,
    canonical_json,
    core_receipt_dir,
    load_protocol,
    load_wp02_acceptance_record,
    sha256_bytes,
)

LOGIC_STYLE = "logic_inferred"


def iter_corrected_source_receipts(root: Path) -> Iterator[Path]:
    """Discover published p_storage receipts (flat under …/T16/p_storage_*.json)."""
    base = root / "results/matched_v2/core"
    if not base.is_dir():
        return
    for path in sorted(base.rglob("p_storage_P*_*.json")):
        if "_shadow" in path.name:
            continue
        rel = path.relative_to(base)
        if len(rel.parts) < 5 or rel.parts[-2] != REFERENCE_IMAGE_ID:
            continue
        yield path


def receipt_coordinates(path: Path, doc: dict[str, Any]) -> tuple[int, str, int] | None:
    p = doc.get("read_parallelism_p") or doc.get("p")
    seed = (doc.get("seed") or {}).get("implementation")
    style = doc.get("storage_style")
    if p is None or seed is None or style is None:
        return None
    return int(p), str(style), int(seed)


def receipt_matches_wp02(doc: dict[str, Any], wp02: dict[str, Any]) -> bool:
    if doc.get("image_id") != REFERENCE_IMAGE_ID:
        return False
    required_head = wp02["git_head"]
    inputs = doc.get("inputs") or {}
    git_head = inputs.get("git_head")
    if git_head == required_head:
        return True
    closure = inputs.get("matched_v2") or inputs.get("matched_v2_closure") or {}
    if closure.get("wp02_acceptance_git_head") == required_head:
        return True
    if closure.get("wp02_acceptance_commit") == required_head:
        return True
    return False


def index_corrected_sources(
    root: Path, wp02: dict[str, Any]
) -> dict[str, tuple[Path, dict[str, Any]]]:
    out: dict[str, tuple[Path, dict[str, Any]]] = {}
    for path in iter_corrected_source_receipts(root):
        doc = json.loads(path.read_text())
        if not receipt_matches_wp02(doc, wp02):
            continue
        if validate_bound_resolved_sources(doc):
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
    draft_row: dict[str, Any] | None = None,
) -> dict[str, Any]:
    key = prediction_key(p=p, style=style, seed=seed)
    entry: dict[str, Any] = {
        "key": key,
        "p": p,
        "storage_style": style,
        "implementation_seed": seed,
    }
    if draft_row:
        entry["core_family"] = draft_row.get("core_family")
        entry["expected_core_receipt_dir"] = draft_row.get("expected_core_receipt_dir")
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


def load_draft(path: Path = PREDICTIONS_DRAFT_PATH) -> dict[str, Any]:
    if not path.is_file():
        raise SystemExit(f"missing predictions draft {path}")
    doc = json.loads(path.read_text())
    allowed_draft_status = (
        "pending_source_observations",
        "held_pending_bound_rerun",
    )
    if doc.get("status") not in allowed_draft_status:
        raise SystemExit(
            f"draft status must be one of {allowed_draft_status} ({doc.get('status')!r})"
        )
    if doc.get("seal_held") is True and doc.get("status") == "held_pending_bound_rerun":
        pass  # finalize still refused until seal_held cleared by orchestrator / WP03 reruns
    expected = doc.get("draft_skeleton_sha256")
    skeleton = dict(doc)
    skeleton.pop("draft_skeleton_sha256", None)
    skeleton.pop("predictions_sha256", None)
    actual = sha256_bytes(canonical_json(skeleton).encode())
    if expected != actual:
        raise SystemExit("predictions draft skeleton hash mismatch (file edited after draft commit)")
    return doc


def draft_row_index(draft: dict[str, Any]) -> dict[str, dict[str, Any]]:
    return {str(r["key"]): r for r in draft["prediction_rows"]}


def build_predictions_document(
    root: Path,
    protocol: dict[str, Any],
    wp02: dict[str, Any],
    *,
    draft: dict[str, Any] | None = None,
) -> dict[str, Any]:
    indexed = index_corrected_sources(root, wp02)
    if not indexed:
        raise SystemExit(
            "no corrected-source T16 receipts under results/matched_v2/core "
            f"with wp02 git_head={wp02['git_head']!r}; refuse to mint predictions seal"
        )
    draft_rows = draft_row_index(draft) if draft else {}
    rows: list[dict[str, Any]] = []
    for p in WIDTHS_P_CORRECTED:
        for style in STORAGE_STYLES:
            for seed in IMPLEMENTATION_SEEDS:
                drow = draft_rows.get(prediction_key(p=p, style=style, seed=seed))
                rows.append(
                    resolve_row(
                        root,
                        indexed,
                        p=p,
                        style=style,
                        seed=seed,
                        draft_row=drow,
                    )
                )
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
        "wp02_acceptance": draft["wp02_acceptance"] if draft else {
            "acceptance_commit": wp02["git_head"],
            "required_inputs_git_head": wp02["git_head"],
            "artifact_sha256": wp02["artifact_sha256"],
        },
        "holdout_locked": draft["holdout_locked"] if draft else None,
        "source_population": "corrected_matched_v2_T16_only",
        "forbidden_sources": protocol["corrected_reference_rule"]["forbidden_sources"],
        "analysis_script_sha256": protocol["analysis_script_sha256"],
        "prediction_rows": rows,
    }
    if body.get("holdout_locked") is None:
        body.pop("holdout_locked", None)
    if draft:
        body["finalized_from_draft_skeleton_sha256"] = draft["draft_skeleton_sha256"]
    digest_body = dict(body)
    digest_body.pop("predictions_sha256", None)
    body["predictions_sha256"] = sha256_bytes(canonical_json(digest_body).encode())
    return body


def main() -> int:
    ap = argparse.ArgumentParser(description="Seal corrected-source numerical predictions")
    ap.add_argument("--protocol", type=Path, default=PROTOCOL_PATH)
    ap.add_argument("--out", type=Path, default=PREDICTIONS_PATH)
    ap.add_argument("--finalize-draft", action="store_true", help="require predictions draft skeleton")
    ap.add_argument("--allow-partial", action="store_true", help="unverified; not for prospective seal")
    args = ap.parse_args()
    if not args.protocol.is_file():
        print(f"missing protocol {args.protocol}", file=sys.stderr)
        return 2
    protocol = load_protocol()
    wp02 = load_wp02_acceptance_record()
    draft = load_draft() if args.finalize_draft else None
    if draft and draft.get("seal_held"):
        raise SystemExit(
            "predictions seal held: draft seal_held=true; rerun 30/30 T16 cells under "
            "WP03 bound runner and clear hold before finalize"
        )
    if draft and draft["protocol_sha256"] != protocol["protocol_sha256"]:
        raise SystemExit("draft protocol_sha256 does not match frozen protocol seal")
    try:
        doc = build_predictions_document(ROOT, protocol, wp02, draft=draft)
    except SystemExit as e:
        if args.allow_partial:
            print(e, file=sys.stderr)
            return 2
        raise
    missing = [r for r in doc["prediction_rows"] if "predicted" not in r]
    if missing and not args.allow_partial:
        print(
            f"refuse seal: {len(missing)} rows lack predictions "
            f"(corrected reference incomplete; indexed "
            f"{len(index_corrected_sources(ROOT, wp02))} wp02 receipts)",
            file=sys.stderr,
        )
        for row in missing[:5]:
            p, style, seed = row["p"], row["storage_style"], row["implementation_seed"]
            fam = CORE_FAMILY_BY_STORAGE_STYLE[style]
            expect = core_receipt_dir(ROOT, family=fam, p=p, seed=seed)
            print(f"  missing {row['key']}: expect json under {expect}/", file=sys.stderr)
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