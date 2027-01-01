#!/usr/bin/env python3
"""Build matched_v2 evidence summaries from immutable historical receipts."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from eval.receipts import validate_receipt
from fpga.matched_v2.runner.cell import STYLE_TO_FAMILY, CellSpec
from fpga.matched_v2.runner.evidence import finalize_evidence, SCHEMA

ROOT = Path(__file__).resolve().parents[3]


def receipt_to_cell(receipt: dict[str, Any]) -> CellSpec | None:
    image = str(receipt.get("image_id", "")).upper()
    if image not in ("T16", "PR16", "PILOT7", "T2"):
        return None
    style = str(receipt.get("storage_style", "")).lower()
    family = STYLE_TO_FAMILY.get(style)
    if not family:
        return None
    p = int(receipt.get("read_parallelism_p", 0))
    seed = int(receipt.get("seed", {}).get("implementation", 0))
    attempt = receipt.get("attempt_id") or receipt.get("source", "historical")
    if isinstance(attempt, str) and "/" in attempt:
        attempt = Path(attempt).stem
    return CellSpec(
        image_id=image,
        family=family,
        p=p,
        implementation_seed=seed,
        series="historical_replay",
        attempt_label=str(attempt),
    )


def ingest_historical_receipt(
    receipt_path: Path,
    *,
    out_dir: Path,
) -> dict[str, Any]:
    data = json.loads(receipt_path.read_text())
    validate_receipt(data)
    cell = receipt_to_cell(data)
    if cell is None:
        raise ValueError(f"cannot map receipt to cell: {receipt_path}")

    stages: list[dict[str, Any]] = []
    timing = data.get("timing", {}) or {}
    receipt_stages = data.get("stages", {}) or {}
    if isinstance(receipt_stages, dict):
        mapping = (("yosys", "synthesis"), ("nextpnr", "routing"))
        for out_name, receipt_key in mapping:
            block = receipt_stages.get(receipt_key) or {}
            if isinstance(block, dict):
                stages.append(
                    {
                        "name": out_name,
                        "exit_code": block.get("exit_code"),
                        "wall_s": block.get("wall_s"),
                        "peak_rss_kib": block.get("peak_rss_kib"),
                    }
                )

    terminal = "qualified"
    classification = None
    exit_code = data.get("exit_code", 0)
    if isinstance(exit_code, dict):
        npr = exit_code.get("nextpnr", exit_code.get("place_route"))
        if npr not in (0, None):
            terminal = "failed"
            classification = f"nextpnr_exit_{npr}"
    elif int(exit_code) != 0:
        terminal = "failed"
        classification = f"exit_{exit_code}"
    if terminal == "qualified" and data.get("wire_overuse") not in (0, None):
        terminal = "invalid"
        classification = "wire_overuse"
    elif data.get("failure_class"):
        terminal = "failed"
        classification = str(data.get("failure_class"))

    evidence: dict[str, Any] = {
        "schema_version": SCHEMA,
        "series": "historical_replay",
        "cell_id": cell.cell_id,
        "attempt_id": str(data.get("attempt_id", receipt_path.stem)),
        "source_git_sha": data.get("inputs", {}).get("git_head"),
        "scientific_inputs": cell.to_dict(),
        "receipt_path": str(receipt_path),
        "receipt_sha256": None,
        "stages": stages,
        "timing_reported": timing,
        "resources": data.get("resources"),
        "synthesis_manifest": data.get("synthesis_manifest"),
    }
    checks = [
        {"check": "schema_v2", "ok": data.get("schema_version") == "taalas-experiment-v2"},
        {
            "check": "timing_met_or_reported",
            "ok": timing.get("timing_met") is True or timing.get("fmax_mhz") is not None,
        },
    ]
    evidence = finalize_evidence(
        evidence,
        terminal_status=terminal,
        terminal_classification=classification,
        integrity_checks=checks,
        artifact_index={"historical_receipt_only": True},
        receipt_path=receipt_path,
    )
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / "status_summary.json"
    out_path.write_text(json.dumps(evidence, indent=2) + "\n")
    return evidence


def main() -> None:
    import argparse

    ap = argparse.ArgumentParser()
    ap.add_argument("receipt", type=Path)
    ap.add_argument("--out-dir", type=Path, required=True)
    args = ap.parse_args()
    doc = ingest_historical_receipt(args.receipt, out_dir=args.out_dir)
    print(json.dumps(doc, indent=2))


if __name__ == "__main__":
    main()