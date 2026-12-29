#!/usr/bin/env python3
"""Aggregate T16 consumer integration receipts into a paper-ready table."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from fpga.p_storage.experiment_paths import receipt_path  # noqa: E402
from fpga.p_storage.memory import T16_IMAGE_ID, t16_digest  # noqa: E402

FAMILIES = ("init_p", "init_s", "logic_inferred", "dist", "bram", "free")
P_CALIB = (8, 32, 64)
SEED = 7
ATTEMPT = "t16_consumer_v1"
T2_ATTEMPT = "t2_clean_v1"


def _owner(cp: dict) -> str:
    """Classify critical-path startpoint into storage / compute / other."""
    sp = (cp.get("startpoint") or "").lower()
    if not sp:
        return "unverified"
    if any(x in sp for x in ("u_rom", "weight_init", "weight_logic", "weight_storage", "ramb", "ramd", "ram64")):
        return "storage"
    if any(x in sp for x in ("u_mac", "ternary_mac", "partial", "carry")):
        return "compute"
    if "u_unit" in sp or "probe" in sp:
        return "wrapper"
    if "routing" in sp or cp.get("routing_share_pct", 0) or 0 > 55:
        return "routing-heavy"
    return "mixed"


def _load_receipt(root: Path, *, p: int, style: str, attempt: str) -> dict | None:
    path = receipt_path(root, p=p, style=style, seed=SEED, attempt=attempt)
    if not path.is_file():
        return None
    return json.loads(path.read_text())


def _mac_per_s(fmax_mhz: float | None, p: int) -> float | None:
    """S0 OP stream at II=1: P useful MACs per clock."""
    if fmax_mhz is None:
        return None
    return float(fmax_mhz) * 1e6 * p


def build_table(root: Path, *, attempt: str, t2_attempt: str) -> list[dict]:
    rows: list[dict] = []
    for p in P_CALIB:
        for fam in FAMILIES:
            r = _load_receipt(root, p=p, style=fam, attempt=attempt)
            if r is None:
                rows.append(
                    {
                        "p": p,
                        "family": fam,
                        "status": "missing",
                    }
                )
                continue
            res = r.get("resources") or {}
            fmax = res.get("routed_fmax_mhz")
            lutx = res.get("slice_lutx")
            cp = res.get("critical_path_breakdown") or {}
            t2 = _load_receipt(root, p=p, style=fam, attempt=t2_attempt)
            t2_lutx = (t2 or {}).get("resources", {}).get("slice_lutx")
            delta_lutx = None
            if lutx is not None and t2_lutx is not None:
                delta_lutx = int(lutx) - int(t2_lutx)
            rows.append(
                {
                    "p": p,
                    "family": fam,
                    "partition": r.get("partition"),
                    "fit_eligible": r.get("fit_eligible"),
                    "fmax_mhz_nextpnr": fmax,
                    "fmax_label": res.get("routed_fmax_mhz_label"),
                    "useful_mac_per_s": _mac_per_s(fmax, p),
                    "slice_lutx": lutx,
                    "delta_lutx_vs_t2_ooc": delta_lutx,
                    "t2_slice_lutx": t2_lutx,
                    "ramb36_equiv": res.get("ramb36_equiv"),
                    "dist_ram": (res.get("dist_ram_cells") or res.get("distributed_ram_cells")),
                    "cp_owner": _owner(cp),
                    "cp_logic_ns": cp.get("logic_delay_ns"),
                    "cp_routing_ns": cp.get("routing_delay_ns"),
                    "cp_routing_pct": cp.get("routing_share_pct"),
                    "cp_start": cp.get("startpoint"),
                    "datapath_gate_ok": res.get("datapath_gate_ok"),
                    "wire_overuse": res.get("wire_overuse"),
                    "route_completed": r.get("route_completed"),
                    "timing_met": r.get("timing_met"),
                }
            )
    return rows


def _markdown_table(rows: list[dict]) -> str:
    hdr = (
        "| P | Family | fmax (MHz) | MAC/s | SLICE_LUTX | Δ vs T2 | CP owner | route |"
    )
    sep = "|---:|---|---:|---:|---:|---:|---|---|"
    lines = [hdr, sep]
    for row in rows:
        if row.get("status") == "missing":
            lines.append(f"| {row['p']} | {row['family']} | — | — | — | — | — | missing |")
            continue
        fmax = row.get("fmax_mhz_nextpnr")
        fmax_s = f"{fmax:.2f}" if isinstance(fmax, (int, float)) else "—"
        macs = row.get("useful_mac_per_s")
        mac_s = f"{macs:.3e}" if isinstance(macs, (int, float)) else "—"
        lutx = row.get("slice_lutx")
        lut_s = str(lutx) if lutx is not None else "—"
        d = row.get("delta_lutx_vs_t2_ooc")
        d_s = str(d) if d is not None else "—"
        ok = "ok" if row.get("route_completed") and row.get("timing_met") else "fail"
        lines.append(
            f"| {row['p']} | {row['family']} | {fmax_s} | {mac_s} | {lut_s} | {d_s} | {row.get('cp_owner')} | {ok} |"
        )
    return "\n".join(lines)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", type=Path, default=ROOT)
    ap.add_argument("--attempt", default=ATTEMPT)
    ap.add_argument("--t2-attempt", default=T2_ATTEMPT)
    ap.add_argument("--json-out", type=Path, default=None)
    ap.add_argument("--md-out", type=Path, default=None)
    args = ap.parse_args()
    rows = build_table(args.root, attempt=args.attempt, t2_attempt=args.t2_attempt)
    digest = t16_digest()
    bundle = {
        "image_id": T16_IMAGE_ID,
        "logical_trits_sha256": digest,
        "attempt": args.attempt,
        "seed": SEED,
        "p_values": list(P_CALIB),
        "families": list(FAMILIES),
        "baseline_attempt": args.t2_attempt,
        "throughput_note": "useful_mac_per_s = routed_fmax_mhz * 1e6 * P at II=1 (simulated stream contract); fmax is nextpnr-timed, not board-measured.",
        "incremental_note": "delta_lutx_vs_t2_ooc = T16 SLICE_LUTX minus T2 t2_clean_v1 at same P/family (depth 8×; same weight_unit_p consumer closure).",
        "rows": rows,
    }
    if args.json_out:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(json.dumps(bundle, indent=2) + "\n")
    md = _markdown_table(rows)
    print(md)
    if args.md_out:
        args.md_out.parent.mkdir(parents=True, exist_ok=True)
        header = (
            f"T16 consumer integration (`{args.attempt}`, seed {SEED}, digest `{digest[:16]}…`). "
            "Timing: **measured_eda** nextpnr-timed. Simulation: **simulated** bit-exact stream checks.\n\n"
        )
        args.md_out.write_text(header + md + "\n")
    missing = sum(1 for r in rows if r.get("status") == "missing")
    if missing:
        print(f"\n# {missing} receipt(s) missing", file=sys.stderr)
        sys.exit(2)


if __name__ == "__main__":
    main()