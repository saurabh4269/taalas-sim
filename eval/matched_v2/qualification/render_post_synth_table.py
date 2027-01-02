#!/usr/bin/env python3
"""Render markdown table from post_synth_matrix_summary.json."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]


def main() -> int:
    summary_path = ROOT / "results/matched_v2/qualification/post_synth_matrix_summary.json"
    if not summary_path.is_file():
        print(f"missing {summary_path}", file=sys.stderr)
        return 2
    doc = json.loads(summary_path.read_text())
    lines = [
        "# WP05 post-synthesis netlist matrix (simulated post-synthesis)",
        "",
        f"Passed **{doc.get('passed', 0)}/{doc.get('total', 0)}** "
        f"(wall {doc.get('wall_s', '?')} s).",
        "",
        "| image | P | family | verdict | detail |",
        "|-------|---|--------|---------|--------|",
    ]
    for row in doc.get("cells", []):
        v = "pass" if row.get("post_synth_pass") else "fail"
        det = (row.get("detail") or "").replace("|", "\\|")[:80]
        lines.append(
            f"| {row['image']} | {row['p']} | {row['family']} | {v} | {det} |"
        )
    out = ROOT / "results/matched_v2/qualification/post_synth_matrix_table.md"
    out.write_text("\n".join(lines) + "\n")
    print(out)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())