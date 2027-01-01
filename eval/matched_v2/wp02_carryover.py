#!/usr/bin/env python3
"""Verify WP02 acceptance carry-over: candidate gen vs 0a5d430 emit_one_cell."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
import tempfile
from pathlib import Path
from typing import Any

DEFAULT_ACCEPT_SHA = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
DEFAULT_ACCEPT_ROOT = Path("/agent/repos/taalas-sim-wp02-0a5d430")
SHADOW_ROOT = Path("/agent/repos/taalas-sim")


def sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def emit_acceptance_cell(
    accept_root: Path,
    accept_sha: str,
    *,
    image: str,
    p: int,
    family: str,
    out_dir: Path,
) -> dict[str, Any]:
    sys.path.insert(0, str(accept_root.resolve()))
    from fpga.matched_v2.generator.emit_cell import emit_one_cell  # noqa: WPS433

    meta = emit_one_cell(
        image=image.lower(),
        p=p,
        family=family,
        out_dir=out_dir,
        source_commit=accept_sha,
    )
    man = json.loads((out_dir / "synthesis_manifest.json").read_text())
    files: list[Path] = [Path(p) for p in man["generated"]]
    for extra in ("weight_words.hex", f"weight_words_P{p}.hex", "cell_meta.json"):
        ep = out_dir / extra
        if ep.is_file():
            files.append(ep)
    digests = {f.name if f.parent == out_dir else f.relative_to(out_dir).as_posix(): sha256_file(f) for f in files}
    return {"manifest": man, "file_sha256": digests, "cell_meta": meta}


def compare_dirs(accept_dir: Path, candidate_dir: Path, p: int) -> dict[str, Any]:
    man = json.loads((accept_dir / "synthesis_manifest.json").read_text())
    paths: list[Path] = [Path(x) for x in man["generated"]]
    for extra in ("weight_words.hex", f"weight_words_P{p}.hex"):
        ep = accept_dir / extra
        if ep.is_file():
            paths.append(ep)
    mismatches: list[dict[str, str]] = []
    digests_accept: dict[str, str] = {}
    digests_candidate: dict[str, str] = {}
    for ap in paths:
        key = ap.name
        digests_accept[key] = sha256_file(ap)
        cp = candidate_dir / ap.name
        if not cp.is_file():
            mismatches.append({"file": key, "reason": "missing_in_candidate"})
            continue
        digests_candidate[key] = sha256_file(cp)
        if digests_accept[key] != digests_candidate[key]:
            mismatches.append(
                {
                    "file": key,
                    "reason": "sha256_mismatch",
                    "acceptance": digests_accept[key],
                    "candidate": digests_candidate[key],
                }
            )
    return {
        "byte_identical": len(mismatches) == 0,
        "mismatches": mismatches,
        "acceptance_file_sha256": digests_accept,
        "candidate_file_sha256": digests_candidate,
    }


def parse_cell_from_receipt(receipt: dict) -> tuple[str, int, str]:
    sci = receipt.get("scientific_inputs") or {}
    image = (sci.get("image_id") or receipt.get("cell_id", "").split("_")[0]).lower()
    p = int(sci.get("read_parallelism_p") or 8)
    family = sci.get("storage_family") or "lutram"
    return image, p, family


def candidate_gen_dir(status_summary: dict) -> Path | None:
    paths = status_summary.get("paths") or {}
    attempt = paths.get("attempt_dir")
    if not attempt:
        return None
    gen = Path(attempt) / "gen"
    if gen.is_dir():
        return gen
    wt_gen = Path(attempt) / "worktree" / "gen"
    return wt_gen if wt_gen.is_dir() else None


def audit_terminal(
    terminal_path: Path,
    accept_root: Path,
    accept_sha: str,
) -> dict[str, Any]:
    term = json.loads(terminal_path.read_text())
    status_path = terminal_path.parent / "status_summary.json"
    status = json.loads(status_path.read_text()) if status_path.is_file() else {}
    image, p, family = parse_cell_from_receipt(term)
    cand = candidate_gen_dir(status)
    with tempfile.TemporaryDirectory(prefix="wp02_accept_") as td:
        accept_dir = Path(td)
        accept_emit = emit_acceptance_cell(accept_root, accept_sha, image=image, p=p, family=family, out_dir=accept_dir)
        if cand is None or not cand.is_dir():
            cmp_result = {"byte_identical": False, "mismatches": [{"file": "*", "reason": "missing_candidate_gen_dir"}]}
        else:
            cmp_result = compare_dirs(accept_dir, cand, p)
    out: dict[str, Any] = {
        "terminal_receipt": str(terminal_path.relative_to(SHADOW_ROOT)),
        "shadow_label": term.get("shadow_label"),
        "candidate_rtl": (term.get("implementation_closure") or {}).get("rtl_commit"),
        "cell": {"image": image, "p": p, "family": family},
        "wp02_acceptance_git_head": accept_sha,
        "carry_over_eligible": cmp_result["byte_identical"],
        "comparison": cmp_result,
        "wp02_acceptance_codegen": accept_emit["file_sha256"],
    }
    if cmp_result["byte_identical"]:
        out["relabel"] = {
            "shadow_label": "matched_v2_accepted",
            "rtl_commit": accept_sha,
        }
    else:
        out["relabel"] = None
        out["required_action"] = "rerun measured_eda at acceptance git_head with acceptance generator"
    return out


def discover_terminals() -> list[Path]:
    roots = [
        SHADOW_ROOT / "results/matched_v2/core/lutram",
        SHADOW_ROOT / "results/matched_v2/replication",
        SHADOW_ROOT / "results/matched_v2/intervention_runs/lutram",
    ]
    paths: list[Path] = []
    for root in roots:
        if not root.is_dir():
            continue
        paths.extend(sorted(root.rglob("terminal_receipt.json")))
    return paths


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--accept-root", type=Path, default=DEFAULT_ACCEPT_ROOT)
    parser.add_argument("--accept-sha", default=DEFAULT_ACCEPT_SHA)
    parser.add_argument("--terminal", type=Path, action="append", help="Single terminal_receipt.json")
    parser.add_argument("--out", type=Path, help="Write JSON array report")
    parser.add_argument(
        "--all-labels",
        action="store_true",
        help="Include receipts without shadow_label single_slot_shadow",
    )
    args = parser.parse_args()

    terminals = args.terminal or discover_terminals()
    rows: list[dict[str, Any]] = []
    for tp in terminals:
        term = json.loads(tp.read_text())
        if not args.all_labels and term.get("shadow_label") != "single_slot_shadow":
            continue
        rows.append(audit_terminal(tp.resolve(), args.accept_root, args.accept_sha))

    summary = {
        "audited": len(rows),
        "carry_over_eligible": sum(1 for r in rows if r["carry_over_eligible"]),
        "require_rerun": sum(1 for r in rows if not r["carry_over_eligible"]),
        "acceptance_sha": args.accept_sha,
        "rows": rows,
    }
    text = json.dumps(summary, indent=2) + "\n"
    if args.out:
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(text)
    else:
        print(text)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())