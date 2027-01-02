#!/usr/bin/env python3
"""Per-family functional evidence matrix for reviewers (from committed receipt)."""

from __future__ import annotations

import argparse
import json
from pathlib import Path

def _dut_counts(nc: dict) -> tuple[int, int, bool]:
    dut = nc.get("dut_cosim") or nc
    mac = int(dut.get("mac_mismatches") or 0)
    sb = int(dut.get("scoreboard_mismatches") or dut.get("mismatch_count") or 0)
    return mac, sb, bool(nc.get("negative_control_pass"))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--in",
        dest="inp",
        type=Path,
        default=Path("results/matched_v2/reuse/committed/patched_implementation_sim.json"),
    )
    ap.add_argument(
        "--out",
        type=Path,
        default=Path("docs/matched_v2/functional_evidence_matrix.md"),
    )
    args = ap.parse_args()
    doc = json.loads(args.inp.read_text())
    defs = doc.get("rows", [{}])[0].get("negative_control_definitions") or {}
    lines = [
        "# Functional evidence matrix (Task A patched impl sim)",
        "",
        f"Source: `{args.inp}` — labels **simulated** unless noted measured_eda.",
        "",
        "## MAC vs scoreboard (negative DUT cosim)",
        "",
        defs.get("mac_vs_scoreboard", "(see negative_control_definitions in JSON)"),
        "",
        defs.get("harness_note", ""),
        "",
        "| family | P | ex_mac_mm | stall cal (3-arm) | flip mac/sb/pass | "
        "swap eda / corr_tri / mac/sb/pass | unpatched mac/sb/pass | overall |",
        "|--------|--:|----------:|-------------------|------------------|"
        "--------------------------------|-----------------------|---------|",
    ]
    for row in sorted(doc.get("rows", []), key=lambda r: (r.get("family", ""), r.get("p", 0))):
        ex = (row.get("positive_simulation") or {}).get("exhaustive_mac_scoreboard") or {}
        cal = row.get("stall_calibration") or {}
        arms = [
            cal.get("patched_decode_b2q_golden", {}).get("pass"),
            cal.get("rtl_emit_b2q_no_patch", {}).get("pass"),
            cal.get("unpatched_parent_t16", {}).get("pass"),
        ]
        arm_s = "/".join("pass" if v else "fail" for v in arms)
        negs = row.get("negative_controls") or {}
        fmac, fsb, fp = _dut_counts(negs.get("neg_flip_coeff_bit") or {})
        swap = negs.get("neg_swapped_patch_sites") or {}
        corr = (swap.get("dut_corruption") or {}).get("trit_mismatch_16384", "—")
        eda = (swap.get("eda_patch_lhs_swap") or {}).get("status", "")
        smac, ssb, sp = _dut_counts(swap)
        umac, usb, up = _dut_counts(negs.get("neg_unpatched_template") or {})
        lines.append(
            f"| {row.get('family')} | {row.get('p')} | {ex.get('mac_mismatches', '—')} | "
            f"{arm_s} | {fmac}/{fsb}/{fp} | "
            f"{eda} / {corr} / {smac}/{ssb}/{sp} | {umac}/{usb}/{up} | "
            f"**{'pass' if row.get('overall_pass') else 'fail'}** |"
        )
    lines.extend(["", "swap `corr_tri` = trit_mismatch_16384 of applied DUT corruption; ", ""])
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text("\n".join(lines))
    print(f"wrote {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())