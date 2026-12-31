#!/usr/bin/env python3
"""Strip maintainer-only metadata from export tree before tarball (maintainer repo)."""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path


def _sanitize_reseal_mapping(export_root: Path) -> None:
    path = export_root / "anon" / "RESEAL_MAPPING.json"
    if not path.is_file():
        return
    doc = json.loads(path.read_text())
    files_out = []
    for entry in doc.get("files") or []:
        files_out.append(
            {
                "path": entry.get("path"),
                "new_sha256": entry.get("new_sha256"),
            }
        )
    public = {
        "schema_version": doc.get("schema_version"),
        "prospective_bundle_sha256_export": doc.get("prospective_bundle_sha256_export"),
        "calibration_pool_bytes_sha256_export": doc.get("calibration_pool_bytes_sha256_export"),
        "files_resealed": doc.get("files_resealed"),
        "files": files_out,
    }
    for key in (
        "export_t32_reseal_prediction_max_abs_diff",
        "export_t32_predictions_sha256",
    ):
        if key in doc:
            public[key] = doc[key]
    path.write_text(json.dumps(public, indent=2) + "\n")


def _sanitize_eval_receipts(export_root: Path) -> None:
    path = export_root / "eval" / "receipts.py"
    if not path.is_file():
        return
    text = path.read_text()
    text = text.replace("taalas-experiment-v2", "mask-experiment-v2")
    text = re.sub(
        r'"""Load and validate experiment receipts \(legacy v1 and [^"]+\)\."""',
        '"""Load and validate experiment receipts (legacy v1 and mask-experiment-v2)."""',
        text,
        count=1,
    )
    path.write_text(text)


def sanitize(export_root: Path) -> None:
    export_root = export_root.resolve()
    _sanitize_reseal_mapping(export_root)
    _sanitize_eval_receipts(export_root)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("export_root", type=Path)
    args = parser.parse_args(argv)
    sanitize(args.export_root)
    print(f"export submission sanitize ok: {args.export_root.resolve()}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())