#!/usr/bin/env python3
"""Regenerate docs/matched_v2/patched_implementation_sim_table.md from receipt JSON."""

from __future__ import annotations

import argparse
import json
from pathlib import Path

from fpga.matched_v2.reuse.patched_implementation_receipt import (
    CALIBRATION_ARM_KEYS,
    calibration_all_arms_pass,
    negative_control_mac_mismatches,
)


def _yn(ok: bool | None) -> str:
    if ok is None:
        return "—"
    return "pass" if ok else "**fail**"


def _stall_cal(row: dict) -> str:
    cal = row.get("stall_calibration") or {}
    arms: list[str] = []
    for key in CALIBRATION_ARM_KEYS:
        sub = cal.get(key)
        if isinstance(sub, dict):
            arms.append("pass" if sub.get("pass") else "fail")
        else:
            arms.append("missing")
    all_ok, _ = calibration_all_arms_pass(cal)
    label = "pass" if all_ok else "**fail**"
    return f"{label} ({'/'.join(arms)})"


def _exhaustive(row: dict) -> str:
    pos = row.get("positive_simulation") or {}
    ex = pos.get("exhaustive_mac_scoreboard")
    if ex:
        lanes = ex.get("mac_lanes_checked", row.get("p"))
        mac_mm = ex.get("mac_mismatches", 0)
        resets = ex.get("mid_stream_reset_events", 0)
        return f"{_yn(ex.get('pass'))} simulated P={lanes} mac_mm={mac_mm} resets={resets}"
    sm = pos.get("smoke_32_vectors")
    if sm:
        return f"{_yn(sm.get('pass'))} smoke"
    return "—"


def _neg_dut(row: dict, key: str) -> str:
    nc = (row.get("negative_controls") or {}).get(key) or {}
    dut = nc.get("dut_cosim") or {}
    if dut.get("status") == "skipped":
        eda = (nc.get("eda_patch_lhs_swap") or {}).get("status")
        return f"eda {eda or '—'} / dut skip"
    det = dut.get("detected", nc.get("detected"))
    if det is not None:
        mm = negative_control_mac_mismatches(nc)
        sb = dut.get("mismatch_count", nc.get("mismatch_count", 0))
        eda = (nc.get("eda_patch_lhs_swap") or {}).get("status")
        eda_s = f" eda={eda}" if eda else ""
        tri = (nc.get("dut_corruption") or {}).get("trit_mismatch_16384")
        tri_s = f" corr_tri={tri}" if tri is not None else ""
        return f"{_yn(det)} simulated{tri_s}{eda_s} mac_mm={mm} sb_mm={sb}"
    return _yn(nc.get("negative_control_pass"))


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
        default=Path("docs/matched_v2/patched_implementation_sim_table.md"),
    )
    args = ap.parse_args()
    doc = json.loads(args.inp.read_text())
    lines = [
        "# Patched implementation simulation (Task A)",
        "",
        f"Receipt: `{args.inp}` (auto-rendered).",
        "",
        "**DUT mode:** `decoded_content_rtl_cosimulation` — simulated Verilator cosim; "
        "numbers labeled simulated / measured_eda / measured_wall-clock in JSON.",
        "",
        "| family | P | decode 16384 | exhaustive MAC (all lanes) | stall suite | "
        "stall cal (3-way) | neg flip DUT | neg swap | neg unpatched DUT | overall |",
        "|--------|--:|----------------|------------------------------|-------------|"
        "|-------------------|--------------|----------|---------------------|---------|",
    ]
    for row in sorted(doc.get("rows", []), key=lambda r: (r.get("family", ""), r.get("p", 0))):
        recon = row.get("reconstruction") or {}
        dec = recon.get("decode_trit_mismatch_16384")
        dec_s = (
            "reject"
            if recon.get("decode_rejected")
            else (f"{dec} mm" if dec not in (0, None) else "0")
        )
        lines.append(
            f"| {row.get('family')} | {row.get('p')} | "
            f"{_yn(recon.get('decode_ok'))} {dec_s} measured_eda | "
            f"{_exhaustive(row)} | "
            f"{_yn((row.get('positive_simulation') or {}).get('stall_backpressure_reset', {}).get('pass'))} simulated | "
            f"{_stall_cal(row)} | "
            f"{_neg_dut(row, 'neg_flip_coeff_bit')} | "
            f"{_neg_dut(row, 'neg_swapped_patch_sites')} | "
            f"{_neg_dut(row, 'neg_unpatched_template')} | "
            f"**{'pass' if row.get('overall_pass') else 'fail'}** |"
        )
    lines.extend(
        [
            "",
            "See `cosim_binary_sha256` in the JSON for per-storage-source Verilator binary digests.",
            "",
        ]
    )
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text("\n".join(lines))
    print(f"wrote {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())