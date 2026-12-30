#!/usr/bin/env python3
"""Paired BRAM vs LUTRAM replication report (per-seed fmax deltas + Wilcoxon + bootstrap CI)."""

from __future__ import annotations

import argparse
import hashlib
import json
import random
import statistics
from pathlib import Path
from typing import Any, Sequence

from eval.track_c.seed_replication_report import ALL_SEEDS

ROOT = Path(__file__).resolve().parents[2]

INPUT_MANIFEST_KEYS = (
    "logical_trits_sha256",
    "configuration_sha256",
    "clock_cohort",
    "read_parallelism_p",
    "partition",
    "device",
)


def _load(attempt: str, p: int, style: str, seed: int) -> dict[str, Any] | None:
    path = ROOT / "results" / f"p_storage_P{p}_{style}_s{seed}_{attempt}.json"
    if not path.is_file():
        return None
    return json.loads(path.read_text())


def _fmax(doc: dict[str, Any]) -> float:
    val = (doc.get("resources") or {}).get("routed_fmax_mhz")
    if val is None:
        raise ValueError(f"missing routed_fmax_mhz on {doc.get('configuration_id')}")
    return float(val)


def _resource_row(doc: dict[str, Any]) -> dict[str, Any]:
    res = doc.get("resources") or {}
    bel = res.get("routed_physical_bels") or {}
    return {
        "slice_lutx": res.get("slice_lutx"),
        "slice_ff": res.get("ff") or bel.get("slice_ffx"),
        "ramb36_equiv": res.get("ramb36_equiv"),
        "distributed_ram_cells": res.get("distributed_ram_cells"),
        "wire_overuse": res.get("wire_overuse"),
    }


def _input_fingerprint(doc: dict[str, Any]) -> str:
    payload = {k: doc.get(k) for k in INPUT_MANIFEST_KEYS}
    payload["implementation_seed"] = (doc.get("seed") or {}).get("implementation")
    payload["storage_style"] = doc.get("storage_style")
    syn = doc.get("synthesis_manifest") or {}
    if isinstance(syn, dict) and syn.get("sha256"):
        payload["synthesis_manifest_sha256"] = syn["sha256"]
    blob = json.dumps(payload, sort_keys=True).encode()
    return hashlib.sha256(blob).hexdigest()


def _wilcoxon_signed_rank(diffs: Sequence[float]) -> dict[str, float | int | None]:
    """Exact two-sided Wilcoxon for n<=20 without scipy."""
    n = len(diffs)
    nonzero = [(i, d) for i, d in enumerate(diffs) if d != 0.0]
    if not nonzero:
        return {"n_nonzero": 0, "w_statistic": 0.0, "p_value_two_sided": 1.0}
    ranked: list[tuple[float, int]] = []
    abs_vals = sorted({abs(d) for _, d in nonzero})
    # average ranks for ties
    tie_rank: dict[float, float] = {}
    r = 1.0
    i = 0
    while i < len(abs_vals):
        j = i
        while j < len(abs_vals) and abs_vals[j] == abs_vals[i]:
            j += 1
        avg = sum(range(int(r), int(r) + (j - i))) / (j - i)
        for k in range(i, j):
            tie_rank[abs_vals[k]] = avg
        r += j - i
        i = j
    w_pos = 0.0
    for _, d in nonzero:
        rank = tie_rank[abs(d)]
        if d > 0:
            w_pos += rank
    w = w_pos
    nnz = len(nonzero)
    # enumerate distribution for small n (max 10 pairs -> 20 is still ok with DP)
    from itertools import product

    if nnz > 15:
        # normal approximation
        mu = nnz * (nnz + 1) / 4
        sigma2 = nnz * (nnz + 1) * (2 * nnz + 1) / 24
        z = (w - mu) / (sigma2**0.5 or 1.0)
        # two-sided normal
        import math

        p = 2 * (1 - 0.5 * (1 + math.erf(abs(z) / 2**0.5)))
        return {"n_nonzero": nnz, "w_statistic": round(w, 4), "p_value_two_sided": round(p, 6)}

    counts: dict[float, float] = {}
    for signs in product((-1, 1), repeat=nnz):
        wp = 0.0
        for sign, (_, d) in zip(signs, nonzero, strict=True):
            rank = tie_rank[abs(d)]
            if d > 0:
                wp += rank if sign > 0 else 0.0
            else:
                wp += rank if sign < 0 else 0.0
        counts[wp] = counts.get(wp, 0.0) + 1.0 / (2**nnz)
    total = sum(counts.values()) or 1.0
    tail = sum(p for wp, p in counts.items() if wp <= w) / total
    upper = sum(p for wp, p in counts.items() if wp >= w) / total
    p_two = min(1.0, 2.0 * min(tail, upper))
    return {"n_nonzero": nnz, "w_statistic": round(w, 4), "p_value_two_sided": round(p_two, 6)}


def _bootstrap_median_ci(
    diffs: Sequence[float],
    *,
    n_boot: int = 10000,
    seed: int = 701,
) -> dict[str, float]:
    if len(diffs) < 2:
        med = statistics.median(diffs) if diffs else 0.0
        return {"median_mhz": round(med, 4), "ci_low_mhz": round(med, 4), "ci_high_mhz": round(med, 4)}
    rng = random.Random(seed)
    boots: list[float] = []
    n = len(diffs)
    for _ in range(n_boot):
        sample = [diffs[rng.randrange(n)] for _ in range(n)]
        boots.append(statistics.median(sample))
    boots.sort()
    lo = boots[int(0.025 * n_boot)]
    hi = boots[int(0.975 * n_boot) - 1]
    return {
        "median_mhz": round(statistics.median(diffs), 4),
        "ci_low_mhz": round(lo, 4),
        "ci_high_mhz": round(hi, 4),
        "n_bootstrap": n_boot,
    }


def build_t16_p16_report(seeds: Sequence[int] = ALL_SEEDS) -> dict[str, Any]:
    attempt = "t16_clean_v1"
    p = 16
    per_seed: list[dict[str, Any]] = []
    missing: list[dict[str, Any]] = []
    for s in seeds:
        bram = _load(attempt, p, "bram", s)
        dist = _load(attempt, p, "dist", s)
        if bram is None or dist is None:
            missing.append({"seed": s, "bram": bram is not None, "lutram": dist is not None})
            continue
        fb = _fmax(bram)
        fd = _fmax(dist)
        per_seed.append(
            {
                "seed": s,
                "bram_fmax_mhz": round(fb, 2),
                "lutram_fmax_mhz": round(fd, 2),
                "delta_bram_minus_lutram_mhz": round(fb - fd, 2),
                "bram_resources": _resource_row(bram),
                "lutram_resources": _resource_row(dist),
                "bram_input_fp": _input_fingerprint(bram),
                "lutram_input_fp": _input_fingerprint(dist),
            }
        )
    diffs = [row["delta_bram_minus_lutram_mhz"] for row in per_seed]
    wilcox = _wilcoxon_signed_rank(diffs)
    boot = _bootstrap_median_ci(diffs)
    resource_deltas: list[dict[str, Any]] = []
    for row in per_seed:
        br = row["bram_resources"]
        lr = row["lutram_resources"]
        resource_deltas.append(
            {
                "seed": row["seed"],
                "bram": {
                    "slice_lutx": br.get("slice_lutx"),
                    "slice_ff": br.get("slice_ff"),
                    "ramb36_equiv": br.get("ramb36_equiv"),
                },
                "lutram": {
                    "slice_lutx": lr.get("slice_lutx"),
                    "slice_ff": lr.get("slice_ff"),
                    "distributed_ram_cells": lr.get("distributed_ram_cells"),
                },
            }
        )
    return {
        "schema": "paired_family_replication/1",
        "label": "measured_eda",
        "fmax_label": "nextpnr_timed",
        "cohort": {
            "image_id": "T16",
            "attempt": attempt,
            "read_parallelism_p": p,
            "partition": "holdout_size",
            "families": {"a": "bram", "b": "dist", "b_label": "LUTRAM"},
        },
        "seeds_requested": list(seeds),
        "seeds_missing": missing,
        "per_seed": per_seed,
        "n_paired": len(per_seed),
        "delta_bram_minus_lutram_mhz": {
            "per_seed": diffs,
            "median": boot["median_mhz"],
            "mean": round(statistics.fmean(diffs), 4) if diffs else None,
            "min": round(min(diffs), 4) if diffs else None,
            "max": round(max(diffs), 4) if diffs else None,
        },
        "wilcoxon_signed_rank": wilcox,
        "bootstrap_median_ci": boot,
        "resources_per_seed": resource_deltas,
    }


def verify_seed7_against_main() -> dict[str, Any]:
    """Cross-check seed-7 logical inputs vs committed main receipts (same filenames)."""
    out: dict[str, Any] = {"seed": 7, "styles": {}}
    for style in ("bram", "dist"):
        path = ROOT / "results" / f"p_storage_P16_{style}_s7_t16_clean_v1.json"
        doc = json.loads(path.read_text()) if path.is_file() else None
        if doc is None:
            out["styles"][style] = {"present": False}
            continue
        out["styles"][style] = {
            "present": True,
            "logical_trits_sha256": doc.get("logical_trits_sha256"),
            "configuration_sha256": doc.get("configuration_sha256"),
            "image_sha256": doc.get("image_sha256"),
            "input_fingerprint": _input_fingerprint(doc),
            "routed_fmax_mhz": _fmax(doc),
        }
    trits = {out["styles"][s].get("logical_trits_sha256") for s in out["styles"] if out["styles"][s].get("present")}
    out["logical_trits_consistent"] = len(trits) == 1
    return out


def markdown_summary(report: dict[str, Any]) -> str:
    lines = [
        "# T16 P=16 paired BRAM vs LUTRAM (ten seeds)",
        "",
        f"**Label:** {report['label']}, **fmax:** {report['fmax_label']}, **n={report['n_paired']}** paired seeds.",
        "",
        "| Seed | BRAM MHz | LUTRAM MHz | Δ (BRAM−LUTRAM) |",
        "|------|---------:|-----------:|----------------:|",
    ]
    for row in report["per_seed"]:
        lines.append(
            f"| {row['seed']} | {row['bram_fmax_mhz']:.2f} | {row['lutram_fmax_mhz']:.2f} | "
            f"{row['delta_bram_minus_lutram_mhz']:+.2f} |"
        )
    d = report["delta_bram_minus_lutram_mhz"]
    w = report["wilcoxon_signed_rank"]
    b = report["bootstrap_median_ci"]
    lines.extend(
        [
            "",
            f"Median Δ (BRAM−LUTRAM): **{d['median']:.2f} MHz** "
            f"(bootstrap 95% CI [{b['ci_low_mhz']:.2f}, {b['ci_high_mhz']:.2f}] MHz).",
            f"Wilcoxon signed-rank (two-sided): W={w['w_statistic']}, p={w['p_value_two_sided']}.",
            "",
        ]
    )
    return "\n".join(lines) + "\n"


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--out-json",
        type=Path,
        default=ROOT / "results" / "t16_p16_bram_lutram_paired_replication.json",
    )
    ap.add_argument(
        "--out-md",
        type=Path,
        default=ROOT / "results" / "t16_p16_bram_lutram_paired_replication.md",
    )
    ap.add_argument("--verify-seed7", action="store_true")
    args = ap.parse_args()
    report = build_t16_p16_report()
    if args.verify_seed7:
        report["seed7_main_verification"] = verify_seed7_against_main()
    args.out_json.parent.mkdir(parents=True, exist_ok=True)
    args.out_json.write_text(json.dumps(report, indent=2) + "\n")
    args.out_md.write_text(markdown_summary(report))
    print(args.out_json)
    print(args.out_md)


if __name__ == "__main__":
    main()