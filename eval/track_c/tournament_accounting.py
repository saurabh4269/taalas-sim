#!/usr/bin/env python3
"""Document tournament scorer receipt arithmetic (ADR-119); no receipt synthesis."""

from __future__ import annotations

import hashlib
import json
import subprocess
from pathlib import Path
from typing import Any

from eval.receipts import load_receipt
from eval.track_c.analysis import load_t32_holdout_pool, load_tournament_scorer_receipts
from eval.track_c.population_manifest import receipt_row_key
from eval.track_c.tournament import _cohort_clean_v1, load_tournament_holdout_pool
from eval.track_c.receipt_gate import blind_validation_eligible
from eval.experiment_integrity import apply_integrity_fields

ROOT = Path(__file__).resolve().parents[2]
COMMIT_REF = "41811b1c6ae56d1486fa785552e7a0892d4f1a2e"


def _sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def _old_seed_ok(receipt: dict[str, Any]) -> bool:
    from eval.track_c.tournament import TOURNAMENT_MATCHED_SEEDS

    image = str(receipt.get("image_id") or "").upper()
    impl = int((receipt.get("seed") or {}).get("implementation") or 0)
    if image in ("T2", "T32"):
        return impl in TOURNAMENT_MATCHED_SEEDS
    return True


def _storage_receipt_paths_at_commit(commit: str) -> list[str]:
    """Receipt paths under ``results/``; falls back to workspace glob when ``commit`` is unavailable (shallow CI)."""
    try:
        names = subprocess.check_output(
            ["git", "ls-tree", "-r", "--name-only", commit, "results/"],
            cwd=ROOT,
            text=True,
            stderr=subprocess.DEVNULL,
        ).splitlines()
        return [p for p in names if "p_storage_" in p and p.endswith(".json")]
    except (subprocess.CalledProcessError, FileNotFoundError):
        if not (ROOT / "results").is_dir():
            return []
        return sorted(
            str(p.relative_to(ROOT)).replace("\\", "/")
            for p in (ROOT / "results").rglob("p_storage_*.json")
        )


def _load_holdout_old_policy_at_commit(commit: str = COMMIT_REF) -> list[dict[str, Any]]:
    rel_paths = _storage_receipt_paths_at_commit(commit)
    out: list[dict[str, Any]] = []
    seen: set[str] = set()
    for rel in sorted(rel_paths):
        path = ROOT / rel
        if not path.is_file():
            continue
        try:
            doc = apply_integrity_fields(load_receipt(path))
        except (json.JSONDecodeError, ValueError):
            continue
        if not _cohort_clean_v1(doc):
            continue
        ok, _ = blind_validation_eligible(doc)
        if not ok:
            continue
        if not _old_seed_ok(doc):
            continue
        if str(doc.get("storage_style") or "").lower() == "free":
            continue
        doc["_path"] = rel
        key = receipt_row_key(doc)
        if key in seen:
            continue
        seen.add(key)
        out.append(doc)
    return out


def _row_record(doc: dict[str, Any]) -> dict[str, Any]:
    rel = str(doc.get("_path") or "").lstrip("/")
    if rel.startswith("agent/"):
        rel = rel.split("taalas-sim/", 1)[-1] if "taalas-sim/" in rel else rel
    path = ROOT / rel if rel else None
    sha = _sha256_file(path) if path and path.is_file() else None
    return {
        "row_key": receipt_row_key(doc),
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
    old_holdout = _load_holdout_old_policy_at_commit()
    old_keys = {receipt_row_key(d) for d in old_holdout}
    new_keys = {receipt_row_key(d) for d in results_holdout}
    excluded = [d for d in old_holdout if receipt_row_key(d) not in new_keys]
    added = [d for d in results_holdout if receipt_row_key(d) not in old_keys]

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