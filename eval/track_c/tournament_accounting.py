#!/usr/bin/env python3
"""Document tournament scorer receipt arithmetic (ADR-119); no receipt synthesis.

Historical holdout at 41811b1 comes from a committed snapshot only (no git).
"""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Any

from eval.track_c.analysis import load_t32_holdout_pool, load_tournament_scorer_receipts
from eval.track_c.population_manifest import receipt_row_key
from eval.track_c.tournament import load_tournament_holdout_pool

ROOT = Path(__file__).resolve().parents[2]
COMMIT_REF = "41811b1c6ae56d1486fa785552e7a0892d4f1a2e"
SNAPSHOT_PATH = (
    ROOT / "paper" / "track_c" / "preregistered" / "tournament_holdout_41811b1_snapshot.json"
)
EXPECTED_SNAPSHOT_HOLDOUT_COUNT = 73


def _sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def _parse_row_key(raw: Any) -> str:
    if raw is None:
        raise ValueError("missing row_key in snapshot row")
    return str(raw)


def _load_holdout_snapshot() -> dict[str, Any]:
    if not SNAPSHOT_PATH.is_file():
        raise FileNotFoundError(
            f"missing tournament holdout snapshot (no git lookup): {SNAPSHOT_PATH}"
        )
    doc = json.loads(SNAPSHOT_PATH.read_text())
    if str(doc.get("git_commit") or "") != COMMIT_REF:
        raise ValueError(
            f"snapshot git_commit {doc.get('git_commit')!r} != expected {COMMIT_REF}"
        )
    rows = doc.get("holdout_rows")
    if not isinstance(rows, list) or len(rows) != EXPECTED_SNAPSHOT_HOLDOUT_COUNT:
        raise ValueError(
            f"snapshot holdout_rows count {len(rows) if isinstance(rows, list) else '—'} "
            f"!= expected {EXPECTED_SNAPSHOT_HOLDOUT_COUNT}"
        )
    return doc


def _holdout_docs_from_snapshot() -> list[dict[str, Any]]:
    snap = _load_holdout_snapshot()
    out: list[dict[str, Any]] = []
    for row in snap["holdout_rows"]:
        doc: dict[str, Any] = {
            "_path": row["path"],
            "image_id": row["image_id"],
            "read_parallelism_p": row["read_parallelism_p"],
            "storage_style": row["storage_style"],
            "seed": {"implementation": row.get("implementation_seed")},
            "_snapshot_sha256": row.get("sha256"),
            "_snapshot_row_key": _parse_row_key(row["row_key"]),
        }
        out.append(doc)
    return out


def _row_key_from_doc(doc: dict[str, Any]) -> str:
    if "_snapshot_row_key" in doc:
        return str(doc["_snapshot_row_key"])
    return receipt_row_key(doc)


def _row_record(doc: dict[str, Any]) -> dict[str, Any]:
    rel = str(doc.get("_path") or "").lstrip("/")
    if rel.startswith("agent/"):
        rel = rel.split("taalas-sim/", 1)[-1] if "taalas-sim/" in rel else rel
    path = ROOT / rel if rel else None
    snap_sha = doc.get("_snapshot_sha256")
    sha = str(snap_sha) if snap_sha else None
    if sha is None and path and path.is_file():
        sha = _sha256_file(path)
    return {
        "row_key": _row_key_from_doc(doc),
        "path": rel,
        "sha256": sha,
        "image_id": doc.get("image_id"),
        "read_parallelism_p": doc.get("read_parallelism_p"),
        "storage_style": doc.get("storage_style"),
        "implementation_seed": (doc.get("seed") or {}).get("implementation"),
    }


def build_tournament_holdout_accounting() -> dict[str, Any]:
    results_holdout = load_tournament_holdout_pool()
    t32 = load_t32_holdout_pool()
    scorer = load_tournament_scorer_receipts()
    old_holdout = _holdout_docs_from_snapshot()
    old_keys = {_row_key_from_doc(d) for d in old_holdout}
    new_keys = {receipt_row_key(d) for d in results_holdout}
    excluded = [d for d in old_holdout if _row_key_from_doc(d) not in new_keys]
    added = [d for d in results_holdout if receipt_row_key(d) not in old_keys]

    snap = _load_holdout_snapshot()

    return {
        "schema": "tournament_holdout_accounting/1",
        "label": "measured_eda receipt membership (static loaders)",
        "authority": {
            "scorer_receipt_count": len(scorer),
            "results_holdout_count": len(results_holdout),
            "t32_scored_count": len(t32),
            "formula": f"{len(results_holdout)} results_holdout + {len(t32)} t32_scored = {len(scorer)}",
            "manuscript_must_use": len(scorer),
        },
        "stale_manuscript_figure": {
            "count": len(old_holdout) + len(t32),
            "note": (
                f"At git {COMMIT_REF[:7]}, holdout loader allowed all T16 implementation seeds "
                f"({len(old_holdout)} results rows). Stale tournament_report.json labeled "
                "holdout_receipt_count after T32 concat; 133 = 73 + 60."
            ),
        },
        "gap_vs_commit_41811b1": {
            "commit": COMMIT_REF,
            "snapshot_path": str(SNAPSHOT_PATH.relative_to(ROOT)),
            "snapshot_provenance": snap.get("provenance"),
            "old_results_holdout_count": len(old_holdout),
            "current_results_holdout_count": len(results_holdout),
            "net_delta": len(results_holdout) - len(old_holdout),
            "excluded_row_count": len(excluded),
            "added_row_count": len(added),
            "excluded_rows_still_on_disk": [_row_record(d) for d in excluded],
            "added_rows": [_row_record(d) for d in added],
            "net_minus_three_explanation": (
                "No files absent from git: net −3 is 14 T16 P16 ten-seed replication rows "
                "dropped by matched-seed policy (−14) plus 11 rows added (7 T2 P16 BRAM extras, "
                "4 T16 P64 @ seeds 13/29)."
            ),
        },
        "huggingface_dataset": {
            "repo_id": "saurabh4269/taalas-sim-runs",
            "visibility": "private",
            "consulted": False,
            "note": "Anonymous HF API access denied; receipts not restored from HF.",
        },
    }


def tournament_accounting_prose_tex(doc: dict[str, Any]) -> str:
    auth = doc.get("authority") or {}
    n = auth.get("scorer_receipt_count")
    h = auth.get("results_holdout_count")
    t32 = auth.get("t32_scored_count")
    formula = auth.get("formula") or ""
    return (
        "% auto-generated from tournament_holdout_accounting.json; evidence: measured_eda\n"
        f"\\newcommand{{\\TrackCTournamentScorerN}}{{{n}}}\n"
        f"\\newcommand{{\\TrackCTournamentResultsHoldoutN}}{{{h}}}\n"
        f"\\newcommand{{\\TrackCTournamentThirtyTwoScoredN}}{{{t32}}}\n"
        f"\\newcommand{{\\TrackCTournamentScorerFormula}}{{{formula.replace('_', '\\_')}}}\n"
    )


def write_tournament_holdout_accounting(out_dir: Path | None = None) -> Path:
    from eval.track_c.repo_paths import write_generated_json

    doc = build_tournament_holdout_accounting()
    out_dir = out_dir or (ROOT / "paper" / "track_c" / "generated")
    path = out_dir / "tournament_holdout_accounting.json"
    write_generated_json(path, doc)
    prose = out_dir / "tournament_accounting_macros.tex"
    prose.write_text(tournament_accounting_prose_tex(doc))
    return path