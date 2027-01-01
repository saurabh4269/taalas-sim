#!/usr/bin/env python3
"""Markdown table from committed root_cause grid JSON."""

from __future__ import annotations

import argparse
import json
from pathlib import Path


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--in", dest="inp", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    doc = json.loads(args.inp.read_text())
    lines = [
        "# Bound WP02 root-cause grid (`measured_eda`)",
        "",
        f"Acceptance SHA `{doc.get('acceptance_sha', '')[:12]}…`; "
        f"chipdb prefix `{doc.get('chipdb_sha256_prefix', 'unverified')}`.",
        "",
        "| P | seed | family | target | BEL J | PIP J | noninit symdiff | trit mm /16384 | synth match | status |",
        "|---:|---:|---|---|---:|---:|---:|---:|---|---|",
    ]
    for r in doc.get("rows", []):
        if r.get("parent_missing") or r.get("donor_missing"):
            lines.append(
                f"| {r['p']} | {r['seed']} | {r['family']} | {r['target']} | "
                f"| | | | | | missing parent/donor |"
            )
            continue
        def _cell(v: object) -> str:
            if v is None:
                return "n/a"
            return str(v)

        lines.append(
            f"| {r['p']} | {r['seed']} | {r['family']} | {r['target']} | "
            f"{_cell(r.get('bel_jaccard'))} | {_cell(r.get('pip_jaccard'))} | "
            f"{_cell(r.get('noninit_fasm_symdiff_parent_vs_patched'))} | "
            f"{_cell(r.get('trit_mismatch_16384_fasm_decode'))} | "
            f"{_cell(r.get('synth_fingerprint_match_excl_init'))} | {r.get('status', '')} |"
        )
    args.out.write_text("\n".join(lines) + "\n")
    print(f"wrote {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())