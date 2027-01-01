#!/usr/bin/env python3
"""Record git-history search: target images not previously routed."""

from __future__ import annotations

import json
import subprocess
from datetime import datetime, timezone
from pathlib import Path

from eval.matched_v2.prospective_v2.constants import PRIOR_ROUTED_PROJECTIONS, ROOT
from eval.matched_v2.prospective_v2.images import HOLDOUT_IMAGE_SPECS


def git_pickaxe(query: str, *, paths: list[str], max_count: int = 8) -> list[dict]:
    cmd = [
        "git",
        "log",
        f"-S{query}",
        f"--max-count={max_count}",
        "--format=%H %ci %s",
        "--",
        *paths,
    ]
    try:
        proc = subprocess.run(
            cmd, cwd=ROOT, capture_output=True, text=True, check=False, timeout=45
        )
    except subprocess.TimeoutExpired:
        return [{"query": query, "note": "git_pickaxe_timeout", "commit": None, "subject": None}]
    rows = []
    for line in (proc.stdout or "").splitlines():
        parts = line.split(" ", 2)
        if len(parts) < 3:
            continue
        sha, _date, subj = parts[0], parts[1], parts[2]
        rows.append({"commit": sha, "subject": subj, "query": query})
    return rows


def build_prior_routing_audit() -> dict:
    search_paths = [
        "results/matched_v2",
        "results/p_storage",
        "fpga/matched_v2/runner",
        "sealed",
    ]
    holdout_hits: dict[str, list[dict]] = {}
    for spec in HOLDOUT_IMAGE_SPECS:
        queries = {spec.image_id, spec.projection}
        merged: list[dict] = []
        seen: set[str] = set()
        for q in queries:
            for row in git_pickaxe(q, paths=search_paths):
                key = row["commit"] + row["query"]
                if key in seen:
                    continue
                seen.add(key)
                merged.append(row)
        holdout_hits[spec.image_id] = merged

    prior_routed: dict[str, list[dict]] = {}
    for proj in PRIOR_ROUTED_PROJECTIONS:
        prior_routed[proj] = git_pickaxe(proj, paths=search_paths, max_count=50)

    return {
        "schema": "prospective-multi-image-v2-prior-routing-audit",
        "created_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "git_head": subprocess.check_output(
            ["git", "rev-parse", "HEAD"], cwd=ROOT, text=True
        ).strip(),
        "search_paths": search_paths,
        "prior_routed_single_image_holdouts": {
            proj: {
                "note": "Used in geometry-reuse v1 / Track C; excluded from v2 holdout slots.",
                "pickaxe_hits": prior_routed[proj],
            }
            for proj in PRIOR_ROUTED_PROJECTIONS
        },
        "v2_holdout_images": {
            spec.image_id: {
                "projection": spec.projection,
                "pickaxe_hits": holdout_hits[spec.image_id],
                "declared_unrouted_prior_to_v2": len(holdout_hits[spec.image_id]) == 0,
            }
            for spec in HOLDOUT_IMAGE_SPECS
        },
        "second_checkpoint": {
            "status": "absent_in_repo",
            "note": "No alternate HF checkpoint beyond model/checkpoint and model/checkpoint_sparse.",
            "hf_lookup_performed": False,
        },
    }


def write_prior_routing_audit(path: Path) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    doc = build_prior_routing_audit()
    path.write_text(json.dumps(doc, indent=2) + "\n")
    return path


if __name__ == "__main__":
    from eval.matched_v2.prospective_v2.constants import PRIOR_ROUTING_PATH

    out = write_prior_routing_audit(PRIOR_ROUTING_PATH)
    print(f"wrote {out}")