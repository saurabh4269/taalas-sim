#!/usr/bin/env python3
"""Backfill hash ledger from published receipts on disk (idempotent)."""

from __future__ import annotations

import re
import sys
from pathlib import Path

from eval.matched_v2.prospective_v2.constants import ROOT, RUNS_ROOT, STYLE_TO_FAMILY
from eval.matched_v2.prospective_v2.hash_ledger import append_gated_hashes

_RECEIPT_RE = re.compile(
    r"p_storage_P(?P<p>\d+)_(?P<style>bram|dist|init_p|init_s|logic_inferred)_s(?P<seed>\d+)_prospective_multi_image_v2\.json$"
)


def main() -> int:
    added = 0
    for path in sorted(RUNS_ROOT.rglob("p_storage_*_prospective_multi_image_v2.json")):
        if "_attempts" in path.parts:
            continue
        m = _RECEIPT_RE.search(path.name)
        if not m:
            continue
        p = int(m.group("p"))
        style = m.group("style")
        seed = int(m.group("seed"))
        parts = path.relative_to(RUNS_ROOT).parts
        if len(parts) < 4:
            continue
        image_id = parts[0]
        log_path = path.parent / f"{path.stem}.nextpnr.log"
        if not log_path.is_file():
            print(f"skip missing log {log_path}", file=sys.stderr)
            continue
        new, key = append_gated_hashes(
            image_id=image_id,
            p=p,
            seed=seed,
            style=style,
            receipt_path=path,
            nextpnr_log_path=log_path,
        )
        if new:
            added += 1
            print(f"added {key}")
    print(f"sync complete added={added} root={ROOT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())