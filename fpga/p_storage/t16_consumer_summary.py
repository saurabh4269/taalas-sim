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
T16_CLEAN_ATTEMPT = "t16_clean_v1"
T2_ATTEMPT = "t2_clean_v1"


def _cp_summary(cp: dict) -> str:
    """Human-readable critical-path owner from nextpnr startpoint/endpoint."""
    sp = cp.get("startpoint") or ""
    ep = cp.get("endpoint") or ""
    if not sp and not ep:
        return "unverified"
    if "u_mac" in ep or "ternary_mac" in ep:
        # Routed T16 OOC: unit internal flop → MAC input (not probe wrapper).
        tail = ep.split(".")[-1] if ep else "u_mac"
        return f"compute ({sp.split('.')[-1] if sp else '?'}→{tail})"
    if any(x in ep.lower() for x in ("probe", "iopad")):
        return "wrapper/probe"
    if any(x in sp.lower() for x in ("u_rom", "weight_storage", "ramb", "ramd")):
        return "storage"
    return "mixed"


def _load_receipt(root: Path, *, p: int, style: str, attempt: str) -> dict | None:
    path = receipt_path(root, p=p, style=style, seed=SEED, attempt=attempt)
    if not path.is_file():
        return None
    return json.loads(path.read_text())


def _closure_key(r: dict | None) -> list[str] | None:
    if not r:
        return None
    closure = (r.get("configuration") or {}).get("source_closure") or []
    return [x.get("sha256") for x in closure if x.get("sha256")]


def _mac_per_s(fmax_mhz: float | None, p: int) -> float | None:
    if fmax_mhz is None:
        return None
    return float(fmax_mhz) * 1e6 * p


def build_table(
    root: Path,
    *,
    attempt: str,
    t16_clean_attempt: str,
    t2_attempt: str,
) -> list[dict]:
    rows: list[dict] = []
    for p in P_CALIB:
        for fam in FAMILIES:
            r = _load_receipt(root, p=p, style=fam, attempt=attempt)
            if r is None:
                rows.append({"p": p, "family": fam, "status": "missing"})
                continue
            res = r.get("resources") or {}
            fmax = res.get("routed_fmax_mhz")
            lutx = res.get("slice_lutx")
            cp = res.get("critical_path_breakdown") or {}
            t16c = _load_receipt(root, p=p, style=fam, attempt=t16_clean_attempt)
            t16_lutx = (t16c or {}).get("resources", {}).get("slice_lutx")
            t16_fmax = (t16c or {}).get("resources", {}).get("routed_fmax_mhz")
            delta_t16 = None
            if lutx is not None and t16_lutx is not None:
                delta_t16 = int(lutx) - int(t16_lutx)
            metrics_match_t16_clean = None
            if t16c and r.get("route_completed"):
                metrics_match_t16_clean = (fmax == t16_fmax and lutx == t16_lutx)
            t2 = _load_receipt(root, p=p, style=fam, attempt=t2_attempt)
            t2_lutx = (t2 or {}).get("resources", {}).get("slice_lutx")
            delta_t2 = None
            if lutx is not None and t2_lutx is not None:
                delta_t2 = int(lutx) - int(t2_lutx)
            cfg = r.get("configuration") or {}
            rows.append(
                {
                    "p": p,
                    "family": fam,
                    "partition": r.get("partition"),
                    "fit_eligible": r.get("fit_eligible"),
                    "top_module": cfg.get("top"),
                    "attempt_id": r.get("attempt_id"),
                    "config_digest": r.get("config_digest"),
                    "synthesis_manifest_sha256": (r.get("synthesis_manifest") or {}).get("sha256"),
                    "source_closure_match_t16_clean": _closure_key(r) == _closure_key(t16c),
                    "fmax_mhz_nextpnr": fmax,
                    "fmax_label": res.get("routed_fmax_mhz_label"),
                    "useful_mac_per_s": _mac_per_s(fmax, p),
                    "slice_lutx": lutx,
                    "delta_lutx_vs_t16_clean": delta_t16,
                    "t16_clean_slice_lutx": t16_lutx,
                    "t16_clean_fmax_mhz": t16_fmax,
                    "metrics_match_t16_clean_routed": metrics_match_t16_clean,
                    "delta_lutx_vs_t2_depth": delta_t2,
                    "t2_slice_lutx": t2_lutx,
                    "ramb36_equiv": res.get("ramb36_equiv"),
                    "cp_summary": _cp_summary(cp),
                    "cp_logic_ns": cp.get("logic_delay_ns"),
                    "cp_routing_ns": cp.get("routing_delay_ns"),
                    "cp_routing_pct": cp.get("routing_share_pct"),
                    "cp_start": cp.get("startpoint"),
                    "cp_end": cp.get("endpoint"),
                    "datapath_gate_ok": res.get("datapath_gate_ok"),
                    "wire_overuse": res.get("wire_overuse"),
                    "route_completed": r.get("route_completed"),
                    "timing_met": r.get("timing_met"),
                }
            )
    return rows


def _markdown_table(rows: list[dict]) -> str:
    hdr = (
        "| P | Family | fmax (MHz) | MAC/s | SLICE_LUTX | Δ vs T16 clean | Δ vs T2 depth | CP (nextpnr) | route |"
    )
    sep = "|---:|---|---:|---:|---:|---:|---:|---|---|"
    lines = [hdr, sep]
    for row in rows:
        if row.get("status") == "missing":
            lines.append(f"| {row['p']} | {row['family']} | — | — | — | — | — | — | missing |")
            continue
        fmax = row.get("fmax_mhz_nextpnr")
        fmax_s = f"{fmax:.2f}" if isinstance(fmax, (int, float)) else "—"
        macs = row.get("useful_mac_per_s")
        mac_s = f"{macs:.3e}" if isinstance(macs, (int, float)) else "—"
        lutx = row.get("slice_lutx")
        lut_s = str(lutx) if lutx is not None else "—"
        d16 = row.get("delta_lutx_vs_t16_clean")
        d16_s = str(d16) if d16 is not None else ("0" if row.get("metrics_match_t16_clean_routed") else "—")
        d2 = row.get("delta_lutx_vs_t2_depth")
        d2_s = str(d2) if d2 is not None else "—"
        ok = "ok" if row.get("route_completed") and row.get("timing_met") else "fail"
        lines.append(
            f"| {row['p']} | {row['family']} | {fmax_s} | {mac_s} | {lut_s} | {d16_s} | {d2_s} | {row.get('cp_summary')} | {ok} |"
        )
    return "\n".join(lines)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", type=Path, default=ROOT)
    ap.add_argument("--attempt", default=ATTEMPT)
    ap.add_argument("--t16-clean-attempt", default=T16_CLEAN_ATTEMPT)
    ap.add_argument("--t2-attempt", default=T2_ATTEMPT)
    ap.add_argument("--json-out", type=Path, default=None)
    ap.add_argument("--md-out", type=Path, default=None)
    args = ap.parse_args()
    rows = build_table(
        args.root,
        attempt=args.attempt,
        t16_clean_attempt=args.t16_clean_attempt,
        t2_attempt=args.t2_attempt,
    )
    digest = t16_digest()
    bundle = {
        "image_id": T16_IMAGE_ID,
        "logical_trits_sha256": digest,
        "attempt": args.attempt,
        "seed": SEED,
        "p_values": list(P_CALIB),
        "families": list(FAMILIES),
        "baseline_attempts": {
            "t16_clean": args.t16_clean_attempt,
            "t2_clean_depth": args.t2_attempt,
        },
        "netlist_note": (
            "OOC tops are emit._ooc_top_sv → weight_unit_p + ternary_mac_p + storage (top p_storage_{family}_P{p}); "
            "not storage-only. t16_consumer_v1 and t16_clean_v1 share the same configuration.source_closure "
            "sha256 list at matched P/family/seed; successful routes match t16_clean fmax/LUTX (separate attempt dirs)."
        ),
        "throughput_note": "useful_mac_per_s = routed_fmax_mhz * 1e6 * P at II=1; fmax is nextpnr-timed, not board-measured.",
        "incremental_note": (
            "delta_lutx_vs_t16_clean compares E06 calibration receipts to E01 holdout_size t16_clean_v1 at same closure; "
            "expect 0 on routed successes. delta_lutx_vs_t2_depth is shallow-vs-deep image scaling (informational)."
        ),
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
            f"T16 E06 calibration cohort (`{args.attempt}`, seed {SEED}, digest `{digest[:16]}…`). "
            "RTL: **live** `weight_unit_p` OOC probe top (`p_storage_*_P*`), not storage-only. "
            "Timing: **measured_eda** nextpnr-timed. Stream checks: **simulated** (`eval/test_t16_consumer.py`).\n\n"
        )
        args.md_out.write_text(header + md + "\n")
    missing = sum(1 for r in rows if r.get("status") == "missing")
    if missing:
        print(f"\n# {missing} receipt(s) missing", file=sys.stderr)
        sys.exit(2)


if __name__ == "__main__":
    main()