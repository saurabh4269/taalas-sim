#!/usr/bin/env python3
"""Let fit-anchor snapshot eval accept mask-experiment-v2 (export re-seal) alongside taalas."""

from __future__ import annotations

import argparse
import re
from pathlib import Path

RECEIPTS_MARKER = 'SCHEMA_V2 = "taalas-experiment-v2"'
RECEIPTS_PATCH = '''SCHEMA_V2 = "taalas-experiment-v2"
SCHEMA_V2_ANON = "mask-experiment-v2"
SCHEMA_V2_ALIASES = frozenset({SCHEMA_V2, SCHEMA_V2_ANON})'''

INTEGRITY_OLD = 'if receipt.get("schema_version") != "taalas-experiment-v2":'
INTEGRITY_NEW = "if receipt.get(\"schema_version\") not in SCHEMA_V2_ALIASES:"

RECEIPTS_CHECK_OLD = "return doc.get(\"schema_version\") == SCHEMA_V2"
RECEIPTS_CHECK_NEW = "return doc.get(\"schema_version\") in SCHEMA_V2_ALIASES"

GATE_OLD = "if receipt.get(\"schema_version\") != SCHEMA_V2:"
GATE_NEW = "if receipt.get(\"schema_version\") not in SCHEMA_V2_ALIASES:"
GATE_IMPORT_OLD = "from eval.receipts import SCHEMA_V2\n"
GATE_IMPORT_NEW = "from eval.receipts import SCHEMA_V2, SCHEMA_V2_ALIASES\n"


def patch_snapshot(snapshot_root: Path) -> None:
    eval_root = snapshot_root / "eval"
    receipts = eval_root / "receipts.py"
    integrity = eval_root / "experiment_integrity.py"
    if not receipts.is_file() or not integrity.is_file():
        raise SystemExit(f"missing fit-anchor eval under {snapshot_root}")

    rt = receipts.read_text()
    if RECEIPTS_MARKER not in rt:
        raise SystemExit(f"unexpected {receipts} layout")
    rt = rt.replace(RECEIPTS_MARKER, RECEIPTS_PATCH, 1)
    rt = rt.replace(RECEIPTS_CHECK_OLD, RECEIPTS_CHECK_NEW)
    receipts.write_text(rt)

    it = integrity.read_text()
    if INTEGRITY_OLD not in it:
        raise SystemExit(f"unexpected {integrity} layout")
    if "SCHEMA_V2_ALIASES" not in it:
        it = it.replace(
            "from typing import Any\n",
            "from typing import Any\n\nfrom eval.receipts import SCHEMA_V2_ALIASES\n",
            1,
        )
    it = it.replace(INTEGRITY_OLD, INTEGRITY_NEW)
    integrity.write_text(it)

    gate = eval_root / "track_c" / "receipt_gate.py"
    if gate.is_file():
        gt = gate.read_text()
        if GATE_IMPORT_OLD in gt:
            gt = gt.replace(GATE_IMPORT_OLD, GATE_IMPORT_NEW, 1)
        if GATE_OLD in gt:
            gt = gt.replace(GATE_OLD, GATE_NEW, 1)
            gate.write_text(gt)

    analysis = eval_root / "track_c" / "analysis.py"
    if analysis.is_file():
        at = analysis.read_text()
        at = at.replace(
            "from eval.receipts import SCHEMA_V2, load_receipt",
            "from eval.receipts import SCHEMA_V2, SCHEMA_V2_ALIASES, load_receipt",
            1,
        )
        at = at.replace('doc.get("schema_version") != SCHEMA_V2', 'doc.get("schema_version") not in SCHEMA_V2_ALIASES')
        analysis.write_text(at)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("snapshot_root", type=Path)
    args = ap.parse_args()
    patch_snapshot(args.snapshot_root.resolve())


if __name__ == "__main__":
    main()