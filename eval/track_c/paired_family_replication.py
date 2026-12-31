#!/usr/bin/env python3
"""Paired BRAM vs LUTRAM (dist) seed replication report (PILOT7 P=8)."""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import random
import statistics
from pathlib import Path
from typing import Any, Sequence

from eval.track_c.seed_replication_report import ALL_SEEDS, _fmax, _load_receipt, _wire_overuse

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_ATTEMPT = "pilot7_clean_v1"
DEFAULT_P = 8
STYLE_A = "bram"
STYLE_B = "dist"
LABEL_A = "BRAM"
LABEL_B = "LUTRAM"


def _shared_input_digest(doc: dict[str, Any]) -> str:
    """Digest of weight image + macro geometry shared across storage families (excludes family RTL)."""
    hasher = hashlib.sha256()
    cfg = doc.get("configuration") or {}
    hasher.update(
        f"image_id={doc.get('image_id')}\n"
        f"p={cfg.get('read_parallelism_p')}\n"
        f"macro_trits={cfg.get('macro_trits')}\n"
        f"seed={((doc.get('seed') or {}).get('implementation'))}\n".encode()
    )
    inp = doc.get("inputs") or {}
    for ent in sorted(inp.get("files") or [], key=lambda e: e.get("path") or ""):
        p = ent.get("path") or ""
        if not p.startswith("model/"):
            continue
        h = ent.get("sha256") or ""
        hasher.update(f"{p}\n{h}\n".encode())
    for ent in sorted(cfg.get("source_closure") or [], key=lambda e: e.get("path") or ""):
        p = ent.get("path") or ""
        if "weight_const_fold" not in p:
            continue
        hasher.update(f"{p}\n{ent.get('sha256')}\n".encode())
    w = inp.get("logical_trits_sha256") or doc.get("logical_trits_sha256")
    if w:
        hasher.update(f"logical_trits_sha256\n{w}\n".encode())
    return hasher.hexdigest()


def verify_matched_inputs(
    attempt: str,
    p: int,
    seeds: Sequence[int],
    style_a: str,
    style_b: str,
) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for s in seeds:
        da = _load_receipt(attempt, p, style_a, s)
        db = _load_receipt(attempt, p, style_b, s)
        if da is None or db is None:
            rows.append({"seed": s, "status": "missing_receipt", "bram": da is not None, "lutram": db is not None})
            continue
        dig_a = _shared_input_digest(da)
        dig_b = _shared_input_digest(db)
        lt_a = (da.get("inputs") or {}).get("logical_trits_sha256") or da.get("logical_trits_sha256")
        lt_b = (db.get("inputs") or {}).get("logical_trits_sha256") or db.get("logical_trits_sha256")
        ok = dig_a == dig_b and (lt_a is None or lt_b is None or lt_a == lt_b)
        rows.append(
            {
                "seed": s,
                "status": "ok" if ok else "mismatch",
                "input_digest_sha256": dig_a,
                "logical_trits_sha256": lt_a,
                "bram_configuration_sha256": da.get("configuration_sha256"),
                "lutram_configuration_sha256": db.get("configuration_sha256"),
            }
        )
    return rows


def _resource_row(doc: dict[str, Any]) -> dict[str, Any]:
    res = doc.get("resources") or {}
    return {
        "slice_lutx": res.get("slice_lutx"),
        "lut_cells_yosys": res.get("lut_cells_yosys"),
        "ff": res.get("ff"),
        "ramb36_equiv": res.get("ramb36_equiv"),
        "distributed_ram_cells": res.get("distributed_ram_cells"),
        "routed_fmax_mhz": res.get("routed_fmax_mhz"),
        "timing_met": doc.get("timing_met"),
        "wire_overuse": _wire_overuse(doc),
    }


def paired_rows(
    attempt: str,
    p: int,
    seeds: Sequence[int],
    style_a: str,
    style_b: str,
) -> list[dict[str, Any]]:
    out: list[dict[str, Any]] = []
    for s in seeds:
        da = _load_receipt(attempt, p, style_a, s)
        db = _load_receipt(attempt, p, style_b, s)
        if da is None or db is None:
            continue
        fa, fb = _fmax(da), _fmax(db)
        wo_a, wo_b = _wire_overuse(da), _wire_overuse(db)
        if wo_a not in (None, 0) or wo_b not in (None, 0):
            raise SystemExit(f"wire_overuse != 0 seed={s}")
        ra, rb = _resource_row(da), _resource_row(db)
        out.append(
            {
                "seed": s,
                "fmax_mhz_bram": round(fa, 2),
                "fmax_mhz_lutram": round(fb, 2),
                "delta_mhz_lutram_minus_bram": round(fb - fa, 2),
                "bram": ra,
                "lutram": rb,
            }
        )
    if len(out) < 2:
        raise SystemExit(f"need >=2 paired seeds, got {len(out)}")
    return sorted(out, key=lambda r: r["seed"])


def _wilcoxon_signed_rank(diffs: Sequence[float]) -> dict[str, Any]:
    nonzero = [(i, d) for i, d in enumerate(diffs) if d != 0]
    n = len(nonzero)
    if n < 1:
        return {"n": 0, "statistic_w_plus": 0.0, "p_value_two_sided": 1.0, "method": "wilcoxon_signed_rank"}
    ranked: list[tuple[float, int]] = []
    abs_vals = sorted({abs(d) for _, d in nonzero})
    tie_groups: dict[float, list[int]] = {}
    for idx, d in nonzero:
        tie_groups.setdefault(abs(d), []).append(idx)
    rank_map: dict[int, float] = {}
    r = 1.0
    for av in abs_vals:
        idxs = tie_groups[av]
        avg_rank = r + (len(idxs) - 1) / 2.0
        for idx in idxs:
            rank_map[idx] = avg_rank
        r += len(idxs)
    w_plus = 0.0
    for idx, d in nonzero:
        rk = rank_map[idx]
        if d > 0:
            w_plus += rk
    # Normal approximation for n >= 10
    mu = n * (n + 1) / 4.0
    sigma = math.sqrt(n * (n + 1) * (2 * n + 1) / 24.0)
    if sigma == 0:
        p_two = 1.0
    else:
        z = (w_plus - mu) / sigma
        p_two = 2.0 * (1.0 - 0.5 * (1.0 + math.erf(abs(z) / math.sqrt(2.0))))
    return {
        "n_nonzero": n,
        "statistic_w_plus": round(w_plus, 4),
        "p_value_two_sided": round(min(1.0, max(0.0, p_two)), 6),
        "method": "wilcoxon_signed_rank_normal_approx",
    }


def _bootstrap_median_ci(diffs: Sequence[float], *, reps: int = 20000, alpha: float = 0.05) -> dict[str, Any]:
    rng = random.Random(0)
    n = len(diffs)
    if n < 2:
        med = statistics.median(diffs) if diffs else 0.0
        return {"median_delta_mhz": round(med, 2), "ci95_low": med, "ci95_high": med, "bootstrap_reps": reps}
    samples = []
    for _ in range(reps):
        draw = [diffs[rng.randrange(n)] for _ in range(n)]
        samples.append(statistics.median(draw))
    samples.sort()
    lo = samples[int((alpha / 2) * reps)]
    hi = samples[int((1 - alpha / 2) * reps) - 1]
    return {
        "median_delta_mhz": round(statistics.median(diffs), 2),
        "ci95_low": round(lo, 2),
        "ci95_high": round(hi, 2),
        "bootstrap_reps": reps,
        "method": "bootstrap_percentile_median",
    }


def build_paired_report(
    attempt: str = DEFAULT_ATTEMPT,
    p: int = DEFAULT_P,
    seeds: Sequence[int] = ALL_SEEDS,
) -> dict[str, Any]:
    pairs = paired_rows(attempt, p, seeds, STYLE_A, STYLE_B)
    diffs = [r["delta_mhz_lutram_minus_bram"] for r in pairs]
    used_seeds = [r["seed"] for r in pairs]
    input_check = verify_matched_inputs(attempt, p, used_seeds, STYLE_A, STYLE_B)
    if any(r["status"] == "mismatch" for r in input_check):
        raise SystemExit("input manifest mismatch between BRAM and LUTRAM")
    if any(r["status"] != "ok" for r in input_check):
        raise SystemExit(f"incomplete input verification: {input_check}")

    bram_f = [r["fmax_mhz_bram"] for r in pairs]
    lut_f = [r["fmax_mhz_lutram"] for r in pairs]

    lutram_wins = sum(1 for d in diffs if d > 0)
    bram_wins = sum(1 for d in diffs if d < 0)
    ties = sum(1 for d in diffs if d == 0)

    def _median_resource(key: str, side: str) -> float | None:
        vals = [r[side][key] for r in pairs if r[side].get(key) is not None]
        return round(statistics.median(vals), 2) if vals else None

    return {
        "schema": "paired_family_replication/1",
        "label": "measured_eda",
        "fmax_label": "nextpnr_timed",
        "clock_cohort": "OOC_100MHz",
        "image_id": "PILOT7",
        "attempt": attempt,
        "read_parallelism_p": p,
        "family_a": {"label": LABEL_A, "storage_style": STYLE_A},
        "family_b": {"label": LABEL_B, "storage_style": STYLE_B},
        "seeds": used_seeds,
        "n_pairs": len(pairs),
        "per_seed": pairs,
        "input_verification": input_check,
        "summary": {
            "median_fmax_mhz_bram": round(statistics.median(bram_f), 2),
            "median_fmax_mhz_lutram": round(statistics.median(lut_f), 2),
            "median_delta_mhz_lutram_minus_bram": round(statistics.median(diffs), 2),
            "lutram_faster_seed_count": lutram_wins,
            "bram_faster_seed_count": bram_wins,
            "tie_count": ties,
            "wilcoxon": _wilcoxon_signed_rank(diffs),
            "bootstrap_median_delta": _bootstrap_median_ci(diffs),
            "median_resources": {
                "bram": {
                    "slice_lutx": _median_resource("slice_lutx", "bram"),
                    "ff": _median_resource("ff", "bram"),
                    "ramb36_equiv": _median_resource("ramb36_equiv", "bram"),
                },
                "lutram": {
                    "slice_lutx": _median_resource("slice_lutx", "lutram"),
                    "ff": _median_resource("ff", "lutram"),
                    "distributed_ram_cells": _median_resource("distributed_ram_cells", "lutram"),
                },
            },
        },
        "driver": "fpga/p_storage/run_pilot7_p8_bram_lutram_paired.sh",
        "note": "Positive delta = LUTRAM faster (higher nextpnr-timed fmax) than BRAM on same implementation seed.",
    }


def markdown_report(report: dict[str, Any]) -> str:
    s = report["summary"]
    boot = s["bootstrap_median_delta"]
    wx = s["wilcoxon"]
    lines = [
        "# PILOT7 P=8 BRAM vs LUTRAM paired replication (10 seeds)",
        "",
        f"Measured EDA, {report['fmax_label']}, {report['clock_cohort']}.",
        "",
        "| Seed | BRAM MHz | LUTRAM MHz | Δ (LUTRAM−BRAM) |",
        "|-----:|---------:|-----------:|----------------:|",
    ]
    for row in report["per_seed"]:
        lines.append(
            f"| {row['seed']} | {row['fmax_mhz_bram']:.2f} | {row['fmax_mhz_lutram']:.2f} | "
            f"{row['delta_mhz_lutram_minus_bram']:+.2f} |"
        )
    lines.extend(
        [
            "",
            f"- Median BRAM: **{s['median_fmax_mhz_bram']:.2f}** MHz; median LUTRAM: **{s['median_fmax_mhz_lutram']:.2f}** MHz.",
            f"- Median paired Δ (LUTRAM−BRAM): **{s['median_delta_mhz_lutram_minus_bram']:+.2f}** MHz "
            f"(bootstrap 95% CI [{boot['ci95_low']:+.2f}, {boot['ci95_high']:+.2f}] MHz).",
            f"- Wilcoxon signed-rank (LUTRAM vs BRAM, two-sided): W+={wx['statistic_w_plus']}, "
            f"p≈{wx['p_value_two_sided']:.4g} ({wx['method']}, n_nonzero={wx['n_nonzero']}).",
            f"- Seed wins: LUTRAM **{s['lutram_faster_seed_count']}**, BRAM **{s['bram_faster_seed_count']}**, ties **{s['tie_count']}**.",
            "",
            "**Median routed resources:**",
            f"- BRAM: LUTX={s['median_resources']['bram']['slice_lutx']}, FF={s['median_resources']['bram']['ff']}, "
            f"RAMB36eq={s['median_resources']['bram']['ramb36_equiv']}",
            f"- LUTRAM: LUTX={s['median_resources']['lutram']['slice_lutx']}, FF={s['median_resources']['lutram']['ff']}, "
            f"dist_RAM_cells={s['median_resources']['lutram']['distributed_ram_cells']}",
            "",
        ]
    )
    return "\n".join(lines)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--attempt", default=DEFAULT_ATTEMPT)
    ap.add_argument("--p", type=int, default=DEFAULT_P)
    ap.add_argument("--write-report", action="store_true")
    ap.add_argument("--out-json", type=Path, default=ROOT / "results" / "pilot7_p8_bram_lutram_paired.json")
    ap.add_argument("--out-md", type=Path, default=ROOT / "results" / "pilot7_p8_bram_lutram_paired.md")
    args = ap.parse_args()
    report = build_paired_report(args.attempt, args.p)
    if args.write_report:
        args.out_json.parent.mkdir(parents=True, exist_ok=True)
        args.out_json.write_text(json.dumps(report, indent=2) + "\n")
        args.out_md.write_text(markdown_report(report))
        print(args.out_json)
        print(args.out_md)
    else:
        print(json.dumps(report["summary"], indent=2))


if __name__ == "__main__":
    main()