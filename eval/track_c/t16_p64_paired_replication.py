#!/usr/bin/env python3
"""Paired ten-seed INIT-S vs BRAM replication at T16 P=64 (ADR-115)."""

from __future__ import annotations

import argparse
import json
import math
import random
import statistics
from pathlib import Path
from typing import Any, Sequence

from eval.track_c.seed_replication_report import ALL_SEEDS, _fmax, _load_receipt, _wire_overuse

ROOT = Path(__file__).resolve().parents[2]
ATTEMPT = "t16_clean_v1"
P = 64
STYLES = ("init_s", "bram")
STYLE_LABEL = {"init_s": "INIT-S", "bram": "BRAM"}
EXPECTED_IMAGE_SHA = "858d7fd5bbef96270e688bb53be153532d349f553fc7bb5b826a4118522cc2b8"
EXPECTED_CONFIG = {
    "init_s": "3ca2a31f17f640bd5324b9148ee2414bd0c86d774251785a7972f2f85dc9337d",
    "bram": "bdf3a78232f4cfb7f537bcce5ab5ba58251f0dffe58cac98a28791867b83225b",
}


def _resources_row(doc: dict[str, Any]) -> dict[str, Any]:
    res = doc.get("resources") or {}
    routed = res.get("routed_physical_bels") or {}
    bels = res.get("cells_by_type") or {}
    lutx = res.get("slice_lutx") or routed.get("slice_lutx")
    ff = routed.get("slice_ffx") or res.get("ff")
    ramb36 = routed.get("ramb36e1")
    if ramb36 is None:
        ramb36 = bels.get("RAMB36E1", 0) + bels.get("RAMB36E2", 0)
    ramb18 = routed.get("ramb18e1")
    if ramb18 is None:
        ramb18 = bels.get("RAMB18E1", 0) + bels.get("RAMB18E2", 0)
    return {
        "routed_fmax_mhz": _fmax(doc),
        "slice_lutx": lutx,
        "slice_ff": ff,
        "ramb36": ramb36,
        "ramb18": ramb18,
        "wire_overuse": _wire_overuse(doc),
    }


def _verify_inputs(docs: dict[str, dict[str, Any]]) -> dict[str, Any]:
    notes: list[str] = []
    ok = True
    for style, doc in docs.items():
        img = doc.get("image_sha256") or doc.get("logical_trits_sha256")
        if img != EXPECTED_IMAGE_SHA:
            ok = False
            notes.append(f"{style}: image_sha256 mismatch {img}")
        cfg = doc.get("configuration_sha256") or doc.get("config_digest")
        exp = EXPECTED_CONFIG.get(style)
        if exp and cfg != exp:
            notes.append(f"{style}: configuration_sha256 {cfg} (seed-7 baseline {exp})")
    seed7_init = _load_receipt(ATTEMPT, P, "init_s", 7)
    seed7_bram = _load_receipt(ATTEMPT, P, "bram", 7)
    if seed7_init and seed7_bram:
        d_init = round(_fmax(seed7_init), 2)
        d_bram = round(_fmax(seed7_bram), 2)
        notes.append(f"seed7 snapshot init_s={d_init} bram={d_bram} MHz (measured_eda)")
    return {"inputs_ok": ok, "expected_image_sha256": EXPECTED_IMAGE_SHA, "notes": notes}


def _wilcoxon_signed_rank(diffs: Sequence[float]) -> dict[str, Any]:
    """Two-sided Wilcoxon signed-rank on paired differences (normal approx, tie correction)."""
    n = len(diffs)
    if n < 6:
        return {"n": n, "statistic": None, "p_value_two_sided": None, "note": "n too small"}
    work = [(abs(d), 0 if d == 0 else (1 if d > 0 else -1)) for d in diffs]
    work.sort(key=lambda x: x[0])
    ranks: list[tuple[float, int]] = []
    i = 0
    while i < n:
        j = i
        while j + 1 < n and math.isclose(work[j + 1][0], work[i][0], abs_tol=1e-9):
            j += 1
        avg_rank = (i + 1 + j + 1) / 2.0
        for k in range(i, j + 1):
            ranks.append((avg_rank, work[k][1]))
        i = j + 1
    w_plus = sum(r for r, s in ranks if s > 0)
    w_minus = sum(r for r, s in ranks if s < 0)
    w_stat = min(w_plus, w_minus)
    if w_plus == 0 and w_minus == 0:
        return {"n": n, "statistic": 0.0, "p_value_two_sided": 1.0, "w_plus": 0.0, "w_minus": 0.0}
    # Tie correction on |diff| ranks (grouped above)
    tie_term = 0.0
    i = 0
    while i < n:
        j = i
        while j + 1 < n and math.isclose(work[j + 1][0], work[i][0], abs_tol=1e-9):
            j += 1
        cnt = j - i + 1
        if cnt > 1:
            tie_term += cnt**3 - cnt
        i = j + 1
    mu = n * (n + 1) / 4.0
    sigma = math.sqrt(n * (n + 1) * (2 * n + 1) / 24.0 - tie_term / 48.0)
    if sigma <= 0:
        p = 1.0
    else:
        z = (w_stat - mu) / sigma
        p = 2.0 * (0.5 * math.erfc(abs(z) / math.sqrt(2.0)))
    return {
        "n": n,
        "w_plus": round(w_plus, 2),
        "w_minus": round(w_minus, 2),
        "statistic": round(w_stat, 2),
        "p_value_two_sided": round(p, 6),
        "null": "median paired diff (INIT-S minus BRAM fmax) == 0",
    }


def _bootstrap_median_ci(
    diffs: Sequence[float],
    *,
    n_boot: int = 10000,
    alpha: float = 0.05,
    seed: int = 103,
) -> dict[str, float]:
    if len(diffs) < 2:
        m = diffs[0] if diffs else 0.0
        return {"median_diff_mhz": m, "ci_low_mhz": m, "ci_high_mhz": m, "n_boot": 0}
    rng = random.Random(seed)
    n = len(diffs)
    medians: list[float] = []
    for _ in range(n_boot):
        sample = [diffs[rng.randrange(n)] for _ in range(n)]
        medians.append(statistics.median(sample))
    medians.sort()
    lo = medians[int((alpha / 2) * n_boot)]
    hi = medians[int((1 - alpha / 2) * n_boot) - 1]
    return {
        "median_diff_mhz": round(statistics.median(diffs), 2),
        "ci_low_mhz": round(lo, 2),
        "ci_high_mhz": round(hi, 2),
        "n_boot": n_boot,
        "alpha": alpha,
    }


def build_report(seeds: Sequence[int] = ALL_SEEDS) -> dict[str, Any]:
    paired: list[dict[str, Any]] = []
    missing: list[dict[str, Any]] = []
    for s in seeds:
        init_doc = _load_receipt(ATTEMPT, P, "init_s", s)
        bram_doc = _load_receipt(ATTEMPT, P, "bram", s)
        if init_doc is None or bram_doc is None:
            missing.append({"seed": s, "init_s": init_doc is not None, "bram": bram_doc is not None})
            continue
        fi = _fmax(init_doc)
        fb = _fmax(bram_doc)
        paired.append(
            {
                "seed": s,
                "init_s_mhz": round(fi, 2),
                "bram_mhz": round(fb, 2),
                "diff_init_s_minus_bram_mhz": round(fi - fb, 2),
                "init_s_wins": fi > fb,
                "init_s": _resources_row(init_doc),
                "bram": _resources_row(bram_doc),
            }
        )
    if len(paired) < len(seeds):
        have = {row["seed"] for row in paired}
        need = [s for s in seeds if s not in have]
        raise SystemExit(f"missing paired receipts for seeds {need}")
    for row in paired:
        for style in STYLES:
            wo = row[style].get("wire_overuse")
            if wo not in (None, 0):
                raise SystemExit(f"wire_overuse={wo} seed={row['seed']} {style}")
    diffs = [r["diff_init_s_minus_bram_mhz"] for r in paired]
    verify_docs = {STYLES[i]: _load_receipt(ATTEMPT, P, STYLES[i], 7) for i in range(2)}
    verify_docs = {k: v for k, v in verify_docs.items() if v}
    wins = sum(1 for r in paired if r["init_s_wins"])
    return {
        "schema": "t16_p64_paired_replication/1",
        "label": "measured_eda",
        "fmax_label": "nextpnr_timed",
        "attempt": ATTEMPT,
        "image_id": "T16",
        "read_parallelism_p": P,
        "seeds": list(seeds),
        "n_paired": len(paired),
        "seed7_reference": {"init_s_mhz": 152.18, "bram_mhz": 116.1, "diff_mhz": 36.08},
        "input_verification": _verify_inputs(verify_docs),
        "per_seed": paired,
        "summary": {
            "median_diff_init_s_minus_bram_mhz": round(statistics.median(diffs), 2),
            "mean_diff_mhz": round(statistics.fmean(diffs), 2),
            "min_diff_mhz": round(min(diffs), 2),
            "max_diff_mhz": round(max(diffs), 2),
            "init_s_wins": wins,
            "bram_wins": len(paired) - wins,
            "init_s_win_fraction": round(wins / len(paired), 3),
        },
        "wilcoxon_signed_rank": _wilcoxon_signed_rank(diffs),
        "bootstrap_median_diff": _bootstrap_median_ci(diffs),
        "missing_pairs": missing,
    }


def _fmt_mhz(x: float, decimals: int = 2) -> str:
    return f"{x:.{decimals}f}"


def p64_paired_replication_macros_tex(report: dict[str, Any]) -> str:
    """LaTeX macros from committed paired-replication JSON (ADR-115)."""
    s7 = report["seed7_reference"]
    s = report["summary"]
    w = report["wilcoxon_signed_rank"]
    b = report["bootstrap_median_diff"]
    n = int(report["n_paired"])
    wins = int(s["init_s_wins"])
    p_raw = float(w["p_value_two_sided"])
    p_tex = f"{p_raw:.2f}" if p_raw >= 0.01 else f"{p_raw:.3f}"
    diff7 = float(s7["diff_mhz"])
    return (
        "% auto-generated from t16_p64_init_s_bram_paired_seed10.json; evidence: measured_eda\n"
        f"\\newcommand{{\\TrackCTSixtyFourSeedSevenInitSMhz}}{{{_fmt_mhz(float(s7['init_s_mhz']), 1)}}}\n"
        f"\\newcommand{{\\TrackCTSixtyFourSeedSevenBramMHz}}{{{_fmt_mhz(float(s7['bram_mhz']), 1)}}}\n"
        f"\\newcommand{{\\TrackCTSixtyFourSeedSevenDiffMHz}}{{{diff7:+.1f}}}\n"
        f"\\newcommand{{\\TrackCTSixtyFourPairedMedianDiffMHz}}{{{_fmt_mhz(float(s['median_diff_init_s_minus_bram_mhz']))}}}\n"
        f"\\newcommand{{\\TrackCTSixtyFourInitSWins}}{{{wins}}}\n"
        f"\\newcommand{{\\TrackCTSixtyFourPairedN}}{{{n}}}\n"
        f"\\newcommand{{\\TrackCTSixtyFourWilcoxonP}}{{{p_tex}}}\n"
        f"\\newcommand{{\\TrackCTSixtyFourBootstrapCILowMHz}}{{{_fmt_mhz(float(b['ci_low_mhz']))}}}\n"
        f"\\newcommand{{\\TrackCTSixtyFourBootstrapCIHighMHz}}{{{_fmt_mhz(float(b['ci_high_mhz']))}}}\n"
    )


def write_p64_paired_replication_macros(
    *,
    out_dir: Path | None = None,
    json_path: Path | None = None,
) -> Path:
    json_path = json_path or (ROOT / "results" / "t16_p64_init_s_bram_paired_seed10.json")
    if json_path.is_file():
        report = json.loads(json_path.read_text())
    else:
        report = build_report()
    if report.get("missing_pairs"):
        raise SystemExit(f"incomplete paired replication: {report['missing_pairs']}")
    out = out_dir or (ROOT / "paper" / "track_c" / "generated")
    out.mkdir(parents=True, exist_ok=True)
    path = out / "p64_paired_replication_macros.tex"
    path.write_text(p64_paired_replication_macros_tex(report))
    return path


def markdown_table(report: dict[str, Any]) -> str:
    lines = [
        "# T16 P=64 INIT-S vs BRAM — ten-seed paired replication (ADR-115)",
        "",
        "Paired differences are **INIT-S minus BRAM** routed fmax (MHz, nextpnr-timed, measured_eda).",
        "",
        "| Seed | INIT-S MHz | BRAM MHz | Δ (I−B) | INIT-S LUTX | BRAM LUTX | INIT-S FF | BRAM FF | INIT-S RAMB36 | BRAM RAMB36 |",
        "|-----:|-----------:|---------:|--------:|------------:|----------:|----------:|--------:|--------------:|------------:|",
    ]
    for row in report["per_seed"]:
        ri, rb = row["init_s"], row["bram"]
        lines.append(
            f"| {row['seed']} | {row['init_s_mhz']:.2f} | {row['bram_mhz']:.2f} | "
            f"{row['diff_init_s_minus_bram_mhz']:+.2f} | {ri.get('slice_lutx')} | {rb.get('slice_lutx')} | "
            f"{ri.get('slice_ff')} | {rb.get('slice_ff')} | {ri.get('ramb36')} | {rb.get('ramb36')} |"
        )
    s = report["summary"]
    w = report["wilcoxon_signed_rank"]
    b = report["bootstrap_median_diff"]
    lines.extend(
        [
            "",
            f"**Median Δ:** {s['median_diff_init_s_minus_bram_mhz']:.2f} MHz; "
            f"INIT-S wins **{s['init_s_wins']}/{report['n_paired']}** seeds.",
            "",
            f"Wilcoxon signed-rank (H0: median Δ=0): W={w.get('statistic')}, "
            f"p={w.get('p_value_two_sided')}.",
            "",
            f"Bootstrap 95% CI for median Δ: [{b['ci_low_mhz']:.2f}, {b['ci_high_mhz']:.2f}] MHz "
            f"(n_boot={b['n_boot']}).",
            "",
            f"Seed-7 reference (single-seed paper row): INIT-S **152.2** vs BRAM **116.1** MHz "
            f"(Δ **+36.1**).",
            "",
        ]
    )
    return "\n".join(lines) + "\n"


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--out-json",
        type=Path,
        default=ROOT / "results" / "t16_p64_init_s_bram_paired_seed10.json",
    )
    ap.add_argument(
        "--out-md",
        type=Path,
        default=ROOT / "results" / "t16_p64_init_s_bram_paired_seed10.md",
    )
    args = ap.parse_args()
    report = build_report()
    args.out_json.parent.mkdir(parents=True, exist_ok=True)
    args.out_json.write_text(json.dumps(report, indent=2) + "\n")
    args.out_md.write_text(markdown_table(report))
    print(args.out_json)
    print(args.out_md)


if __name__ == "__main__":
    main()