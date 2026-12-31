#!/usr/bin/env python3
"""Track C statistical rigor: prospective cluster inference, paired null replication, seal chronology.

Codex FCCM referee findings 13–15 (post-hoc analysis modules; labels in generated JSON/TeX).
"""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import random
import statistics
import subprocess
from dataclasses import dataclass
from datetime import datetime, timezone
from itertools import combinations
from pathlib import Path
from typing import Any, Callable, Sequence

from eval.bootstrap_track_c import (
    BOOTSTRAP_REPS,
    bootstrap_mean_ci_clustered,
    dual_bootstrap_mae_with_width_cluster,
    width_clusters_from_scored,
)
from eval.track_c.repo_paths import ROOT, write_generated_json
from eval.track_c.seed_replication_report import _fmax, _load_receipt

GENERATED = ROOT / "paper" / "track_c" / "generated"
PREREG_DIR = ROOT / "paper" / "track_c" / "preregistered" / "prospective_v1"
SEALED_DIR = ROOT / "sealed" / "prospective_v1"
DEFAULT_PROSPECTIVE_SCORE = GENERATED / "prospective_v1_score.json"

# Post-hoc equivalence margins for paired fmax (MHz, nextpnr-timed); not preregistered.
FMAX_EQUIVALENCE_MARGIN_MHZ = 10.0
FMAX_EQUIVALENCE_MARGIN_P64_MHZ = 15.0


def _utc_iso_from_git(date_str: str) -> str:
    """Normalize git %cI timestamp to UTC ISO-8601 Z."""
    if date_str.endswith("Z"):
        return date_str
    dt = datetime.fromisoformat(date_str.replace("Z", "+00:00"))
    return dt.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def _git_first_commit(path: str) -> dict[str, Any] | None:
    try:
        sha = subprocess.check_output(
            ["git", "log", "--reverse", "--format=%H", "--", path],
            cwd=ROOT,
            stderr=subprocess.DEVNULL,
            text=True,
        ).strip()
        if not sha:
            return None
        sha = sha.splitlines()[0].strip()
        meta = subprocess.check_output(
            ["git", "show", "-s", "--format=%cI", sha],
            cwd=ROOT,
            stderr=subprocess.DEVNULL,
            text=True,
        ).strip()
        return {"commit_sha256_prefix": sha[:7], "commit_sha256": sha, "commit_timestamp_utc": _utc_iso_from_git(meta)}
    except (subprocess.CalledProcessError, OSError):
        return None


def _sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    h.update(path.read_bytes())
    return h.hexdigest()


def wilcoxon_signed_rank_exact_with_ties(diffs: Sequence[float], *, exact_max_n: int = 25) -> dict[str, Any]:
    """Exact two-sided Wilcoxon on nonzero diffs; average ranks over all |diff| ties."""
    from itertools import product

    nonzero = [float(d) for d in diffs if d != 0.0]
    nnz = len(nonzero)
    if nnz < 1:
        return {
            "n_nonzero": 0,
            "statistic_w_plus": 0.0,
            "p_value_two_sided": 1.0,
            "method": "wilcoxon_signed_rank_exact_tie_ranks",
        }

    work = sorted((abs(d), 0 if d == 0 else (1 if d > 0 else -1)) for d in nonzero)
    ranks_signed: list[tuple[float, int]] = []
    i = 0
    while i < nnz:
        j = i
        while j + 1 < nnz and math.isclose(work[j + 1][0], work[i][0], abs_tol=1e-12):
            j += 1
        avg = (i + 1 + j + 1) / 2.0
        for k in range(i, j + 1):
            ranks_signed.append((avg, work[k][1]))
        i = j + 1

    w_pos = sum(r for r, s in ranks_signed if s > 0)

    if nnz <= exact_max_n:
        counts: dict[float, float] = {}
        for signs in product((-1, 1), repeat=nnz):
            wp = 0.0
            for sign, (rank, s) in zip(signs, ranks_signed, strict=True):
                if s > 0 and sign > 0:
                    wp += rank
                elif s < 0 and sign < 0:
                    wp += rank
            counts[wp] = counts.get(wp, 0.0) + 1.0 / (2**nnz)
        tail = sum(p for wp, p in counts.items() if wp <= w_pos)
        upper = sum(p for wp, p in counts.items() if wp >= w_pos)
        p_two = min(1.0, 2.0 * min(tail, upper))
        return {
            "n_nonzero": nnz,
            "statistic_w_plus": round(w_pos, 4),
            "p_value_two_sided": round(p_two, 6),
            "method": "wilcoxon_signed_rank_exact_tie_ranks",
        }

    mu = nnz * (nnz + 1) / 4.0
    sigma2 = nnz * (nnz + 1) * (2 * nnz + 1) / 24.0
    z = (w_pos - mu) / (math.sqrt(sigma2) if sigma2 > 0 else 1.0)
    p_two = 2.0 * (1.0 - 0.5 * (1.0 + math.erf(abs(z) / math.sqrt(2.0))))
    return {
        "n_nonzero": nnz,
        "statistic_w_plus": round(w_pos, 4),
        "p_value_two_sided": round(min(1.0, max(0.0, p_two)), 6),
        "method": "wilcoxon_signed_rank_normal_approx_tie_ranks",
    }


def hodges_lehmann_median(diffs: Sequence[float]) -> float:
    if not diffs:
        return 0.0
    vals = [(a + b) / 2.0 for a, b in combinations(diffs, 2)]
    vals.extend(diffs)
    return float(statistics.median(vals))


def cohens_d_paired(diffs: Sequence[float]) -> float | None:
    if len(diffs) < 2:
        return None
    sd = statistics.stdev(diffs)
    if sd <= 0:
        return None
    return float(statistics.fmean(diffs) / sd)


def _bootstrap_cohens_d(
    diffs: Sequence[float],
    *,
    reps: int = 10000,
    seed: int = 31,
) -> dict[str, Any]:
    vals = [float(d) for d in diffs]
    if len(vals) < 2:
        d = cohens_d_paired(vals)
        return {"cohens_d": d, "ci95_low": d, "ci95_high": d, "bootstrap_reps": 0}
    rng = random.Random(seed)
    n = len(vals)
    samples: list[float] = []
    for _ in range(reps):
        draw = [vals[rng.randrange(n)] for _ in range(n)]
        d = cohens_d_paired(draw)
        if d is not None:
            samples.append(d)
    if not samples:
        return {"cohens_d": None, "ci95_low": None, "ci95_high": None, "bootstrap_reps": reps}
    samples.sort()
    return {
        "cohens_d": round(cohens_d_paired(vals) or 0.0, 4),
        "ci95_low": round(samples[int(0.025 * reps)], 4),
        "ci95_high": round(samples[int(0.975 * reps) - 1], 4),
        "bootstrap_reps": reps,
        "label": "post-hoc bootstrap percentile",
    }


def tost_equivalence_paired(
    diffs: Sequence[float],
    *,
    margin: float,
    alpha: float = 0.05,
) -> dict[str, Any]:
    """TOST on paired differences: equivalence if both one-sided tests reject at alpha/2."""
    vals = [float(d) for d in diffs]
    n = len(vals)
    if n < 2:
        return {
            "n": n,
            "margin": margin,
            "equivalent_at_alpha": None,
            "p_lower": None,
            "p_upper": None,
            "method": "paired_t_tost",
        }
    mean = statistics.fmean(vals)
    sd = statistics.stdev(vals)
    se = sd / math.sqrt(n) if sd > 0 else float("inf")
    if se == float("inf") or se == 0:
        return {
            "n": n,
            "margin": margin,
            "mean_diff": mean,
            "equivalent_at_alpha": mean == 0.0,
            "p_lower": 1.0 if mean <= margin else 0.0,
            "p_upper": 1.0 if mean >= -margin else 0.0,
            "method": "paired_t_tost_degenerate",
        }
    t_lower = (mean - margin) / se
    t_upper = (mean + margin) / se
    df = n - 1
    def _student_cdf(t: float) -> float:
        # scipy not available — normal approximation (documented post-hoc).
        if n >= 6:
            z = t
            return 0.5 * (1.0 + math.erf(z / math.sqrt(2.0)))
        # Small n: use symmetric normal-ish adjustment (labeled approximate).
        z = t * (1.0 - 1.0 / (4.0 * df))
        return 0.5 * (1.0 + math.erf(z / math.sqrt(2.0)))

    p_lower = 1.0 - _student_cdf(t_lower)
    p_upper = 1.0 - _student_cdf(-t_upper)
    equiv = p_lower < alpha / 2.0 and p_upper < alpha / 2.0
    return {
        "n": n,
        "margin": margin,
        "mean_diff": round(mean, 4),
        "equivalent_at_alpha": equiv,
        "p_lower": round(p_lower, 6),
        "p_upper": round(p_upper, 6),
        "alpha": alpha,
        "method": "paired_t_tost_post_hoc",
        "evidence_label": "post-hoc equivalence test (margin not preregistered)",
    }


def paired_mde_mhz(
    diffs: Sequence[float],
    *,
    alpha: float = 0.05,
    power: float = 0.8,
) -> dict[str, Any]:
    """Approximate minimum detectable effect (MHz) for paired one-sample t setup."""
    n = len(diffs)
    if n < 2:
        return {"n_pairs": n, "mde_mhz": None, "method": "paired_t_approx"}
    sd = statistics.stdev([float(d) for d in diffs])
    z_alpha = 1.959963984540054  # two-sided 0.05
    z_beta = 0.8416212335748589  # power 0.8 one-sided cushion
    mde = (z_alpha + z_beta) * sd / math.sqrt(n)
    return {
        "n_pairs": n,
        "paired_sd_mhz": round(sd, 4),
        "mde_mhz": round(mde, 2),
        "alpha_two_sided": alpha,
        "target_power": power,
        "method": "paired_t_approx_post_hoc",
        "evidence_label": "projected (analytic; not simulated)",
    }


def holm_bonferroni(p_values: Sequence[tuple[str, float]]) -> list[dict[str, Any]]:
    m = len(p_values)
    ordered = sorted(p_values, key=lambda x: x[1])
    out: list[dict[str, Any]] = []
    for i, (name, p) in enumerate(ordered):
        adj = min(1.0, p * (m - i))
        out.append(
            {
                "comparison_id": name,
                "p_raw": round(p, 6),
                "p_holm": round(adj, 6),
                "rejected_at_005": adj < 0.05,
            }
        )
    return out


def design_effect_from_bootstrap(
    row_ci_width: float,
    cluster_ci_width: float,
    *,
    n_rows: int,
    n_clusters: int,
) -> dict[str, Any]:
    if cluster_ci_width <= 0 or row_ci_width <= 0:
        deff = None
    else:
        ratio = row_ci_width / cluster_ci_width
        deff = max(1.0, ratio**2)
    n_eff = (n_rows / deff) if deff else None
    return {
        "design_effect_approx": round(deff, 3) if deff else None,
        "n_rows": n_rows,
        "n_clusters": n_clusters,
        "effective_n_approx": round(n_eff, 2) if n_eff else None,
        "method": "ci_width_ratio_post_hoc",
        "note": "Conditional descriptive uncertainty; not independent replication across images.",
    }


def build_prospective_cluster_report(score_path: Path | None = None) -> dict[str, Any]:
    path = score_path or DEFAULT_PROSPECTIVE_SCORE
    if not path.is_file():
        raise FileNotFoundError(f"missing prospective score JSON: {path}")
    report = json.loads(path.read_text())
    scored = list(report.get("evaluations") or [])
    if not scored:
        raise ValueError("prospective score has no evaluations")

    dual = dual_bootstrap_mae_with_width_cluster(scored, seed=0)
    lut_w = dual["slice_lutx_mae"]
    fmax_w = dual["routed_fmax_mhz_mae"]

    lut_row = lut_w.get("secondary_row_bootstrap") or {}
    fmax_row = fmax_w.get("secondary_row_bootstrap") or {}
    lut_cl = lut_w.get("primary") or {}
    fmax_cl = fmax_w.get("primary") or {}
    lut_width = (lut_w.get("width_cluster_sensitivity") or {})
    fmax_width = (fmax_w.get("width_cluster_sensitivity") or {})

    def _width(vals_fn: Callable[[dict[str, Any]], float]) -> dict[str, Any]:
        return bootstrap_mean_ci_clustered(
            width_clusters_from_scored(scored, vals_fn),
            seed=10,
            method="bootstrap_percentile_mean_clustered_width",
        )

    # Ensure width-cluster block present even if score JSON predates it.
    if not lut_width.get("ci95_low"):
        lut_width = _width(lambda r: float(r["abs_error"]["slice_lutx"]))
        fmax_width = _width(lambda r: float(r["abs_error"]["routed_fmax_mhz"]))

    mae = report.get("pooled_holdout_mae") or {}
    win = report.get("winner_agreement") or {}
    workloads = win.get("workloads") or []
    n_bram_measured = sum(1 for w in workloads if w.get("measured_winner") == "bram")
    n_eval = len([w for w in workloads if w.get("measured_winner")])

    families = {str(r.get("storage_style")) for r in scored}
    seeds = {int(r.get("implementation_seed") or 0) for r in scored}
    widths = {int(r.get("read_parallelism_p") or 0) for r in scored}

    lut_lut_cl_w = float(lut_cl["ci95_high"]) - float(lut_cl["ci95_low"])
    lut_row_w = float(lut_row["ci95_high"]) - float(lut_row["ci95_low"])
    fmax_lut_cl_w = float(fmax_cl["ci95_high"]) - float(fmax_cl["ci95_low"])
    fmax_row_w = float(fmax_row["ci95_high"]) - float(fmax_row["ci95_low"])

    bounded = report.get("mapper_calibrated_bounded_regret") or {}
    bl = bounded.get("bounded_loss_values") or []

    return {
        "schema": "track_c_stats_rigor_prospective/1",
        "evidence_label": "measured_eda nextpnr-timed rows; projected frozen predictions; post-hoc cluster analysis",
        "cohort": report.get("cohort"),
        "image_id": report.get("image_id"),
        "distinct_coefficient_images": 1,
        "scored_rows": len(scored),
        "n_storage_families_scored": len(families),
        "n_implementation_seeds": len(seeds),
        "n_widths_p": len(widths),
        "pooled_mae": {
            "slice_lutx": round(float(mae.get("slice_lutx_mae") or 0), 2),
            "routed_fmax_mhz": round(float(mae.get("routed_fmax_mhz_mae") or 0), 2),
            "label": "measured software on nextpnr-timed receipts",
        },
        "cluster_bootstrap": {
            "workload_unit": "(read_parallelism_p, implementation_seed)",
            "width_sensitivity_unit": "read_parallelism_p",
            "slice_lutx_mae": {
                "workload_clustered_ci95": {
                    "low": round(float(lut_cl["ci95_low"]), 2),
                    "high": round(float(lut_cl["ci95_high"]), 2),
                },
                "width_clustered_ci95_post_hoc": {
                    "low": round(float(lut_width["ci95_low"]), 2),
                    "high": round(float(lut_width["ci95_high"]), 2),
                },
                "row_iid_ci95_secondary": {
                    "low": round(float(lut_row["ci95_low"]), 2),
                    "high": round(float(lut_row["ci95_high"]), 2),
                },
            },
            "routed_fmax_mhz_mae": {
                "workload_clustered_ci95": {
                    "low": round(float(fmax_cl["ci95_low"]), 2),
                    "high": round(float(fmax_cl["ci95_high"]), 2),
                },
                "width_clustered_ci95_post_hoc": {
                    "low": round(float(fmax_width["ci95_low"]), 2),
                    "high": round(float(fmax_width["ci95_high"]), 2),
                },
                "row_iid_ci95_secondary": {
                    "low": round(float(fmax_row["ci95_low"]), 2),
                    "high": round(float(fmax_row["ci95_high"]), 2),
                },
            },
            "bootstrap_reps": BOOTSTRAP_REPS,
        },
        "design_effect": {
            "slice_lutx": design_effect_from_bootstrap(
                lut_row_w,
                lut_lut_cl_w,
                n_rows=len(scored),
                n_clusters=int(lut_cl.get("n_clusters") or 0),
            ),
            "routed_fmax_mhz": design_effect_from_bootstrap(
                fmax_row_w,
                fmax_lut_cl_w,
                n_rows=len(scored),
                n_clusters=int(fmax_cl.get("n_clusters") or 0),
            ),
        },
        "winner_agreement_rigor": {
            "ridge_vs_measured_rate": win.get("pooled_rate"),
            "n_evaluable_workloads": n_eval,
            "always_bram_measured_count": n_bram_measured,
            "fixed_bram_baseline_agreement": (
                n_bram_measured / n_eval if n_eval else None
            ),
            "note": (
                "Mapper frozen to BRAM on all evaluable workloads; when measured oracle is "
                "also BRAM, agreement duplicates a fixed-BRAM policy (limited independent evidence)."
            ),
            "bounded_regret_mean": bounded.get("mean_bounded_loss"),
            "bounded_regret_bootstrap_ci95": bounded.get("bootstrap_ci95"),
            "bounded_loss_all_zero": all(float(x) == 0.0 for x in bl) if bl else None,
        },
        "interpretation": (
            "Intervals are conditional descriptive uncertainty for one holdout coefficient image "
            "(PR16); do not assert population generalization across unseen content."
        ),
    }


@dataclass(frozen=True)
class PairedComparisonSpec:
    comparison_id: str
    json_path: Path
    diff_field: str
    positive_label: str
    discovery_seed: int | None = None
    equivalence_margin_mhz: float = FMAX_EQUIVALENCE_MARGIN_MHZ
    exploratory_note: str | None = None


def _diffs_from_json(doc: dict[str, Any], field: str) -> list[float]:
    if field == "delta_mhz_lutram_minus_bram":
        return [float(r["delta_mhz_lutram_minus_bram"]) for r in doc.get("per_seed") or []]
    if field == "delta_bram_minus_lutram_mhz":
        block = doc.get("delta_bram_minus_lutram_mhz") or {}
        if block.get("per_seed"):
            return [float(x) for x in block["per_seed"]]
        return [float(r["delta_bram_minus_lutram_mhz"]) for r in doc.get("per_seed") or []]
    if field == "diff_init_s_minus_bram_mhz":
        return [float(r["diff_init_s_minus_bram_mhz"]) for r in doc.get("per_seed") or []]
    raise KeyError(field)


def _seed7_reference_from_receipts(
    attempt: str, p: int, style_a: str, style_b: str, seed: int = 7
) -> dict[str, Any]:
    da = _load_receipt(attempt, p, style_a, seed)
    db = _load_receipt(attempt, p, style_b, seed)
    if not da or not db:
        return {"status": "missing_receipts", "label": "measured_eda nextpnr-timed"}
    fa, fb = _fmax(da), _fmax(db)
    return {
        "status": "ok",
        "seed": seed,
        "style_a_mhz": round(fa, 2),
        "style_b_mhz": round(fb, 2),
        "diff_a_minus_b_mhz": round(fa - fb, 2),
        "label": "measured_eda nextpnr-timed",
    }


def build_paired_null_rigor_report() -> dict[str, Any]:
    specs = [
        PairedComparisonSpec(
            comparison_id="pilot7_p8_lutram_minus_bram",
            json_path=ROOT / "results" / "pilot7_p8_bram_lutram_paired.json",
            diff_field="delta_mhz_lutram_minus_bram",
            positive_label="LUTRAM faster than BRAM",
            exploratory_note="Exploratory pairing; multiplicity adjusted across three tests (post-hoc).",
        ),
        PairedComparisonSpec(
            comparison_id="t16_p16_bram_minus_lutram",
            json_path=ROOT / "results" / "t16_p16_bram_lutram_paired_replication.json",
            diff_field="delta_bram_minus_lutram_mhz",
            positive_label="BRAM faster than LUTRAM",
        ),
        PairedComparisonSpec(
            comparison_id="t16_p64_init_s_minus_bram",
            json_path=ROOT / "results" / "t16_p64_init_s_bram_paired_seed10.json",
            diff_field="diff_init_s_minus_bram_mhz",
            positive_label="INIT-S faster than BRAM",
            discovery_seed=7,
            equivalence_margin_mhz=FMAX_EQUIVALENCE_MARGIN_P64_MHZ,
            exploratory_note=(
                "Post-hoc replication motivated by seed-7 observation; discovery-seed exclusion "
                "reported separately (post-hoc)."
            ),
        ),
    ]

    comparisons: list[dict[str, Any]] = []
    raw_p: list[tuple[str, float]] = []

    for spec in specs:
        doc = json.loads(spec.json_path.read_text())
        diffs = _diffs_from_json(doc, spec.diff_field)
        med = statistics.median(diffs)
        w = wilcoxon_signed_rank_exact_with_ties(diffs)
        raw_p.append((spec.comparison_id, float(w["p_value_two_sided"])))
        wins_pos = sum(1 for d in diffs if d > 0)
        entry: dict[str, Any] = {
            "comparison_id": spec.comparison_id,
            "label": doc.get("label", "measured_eda"),
            "fmax_label": doc.get("fmax_label", "nextpnr_timed"),
            "n_pairs": len(diffs),
            "median_diff_mhz": round(med, 2),
            "wins_positive": wins_pos,
            "wins_negative": sum(1 for d in diffs if d < 0),
            "wilcoxon_exact": w,
            "hodges_lehmann_median_mhz": round(hodges_lehmann_median(diffs), 2),
            "cohens_d_paired": _bootstrap_cohens_d(diffs),
            "tost_equivalence": tost_equivalence_paired(diffs, margin=spec.equivalence_margin_mhz),
            "paired_mde": paired_mde_mhz(diffs),
            "equivalence_margin_mhz": spec.equivalence_margin_mhz,
            "positive_direction": spec.positive_label,
            "exploratory_note": spec.exploratory_note,
            "bootstrap_median_ci_mhz": _bootstrap_median_ci(diffs),
        }
        if spec.comparison_id == "t16_p64_init_s_minus_bram":
            entry["seed7_reference_measured"] = _seed7_reference_from_receipts(
                "t16_clean_v1", 64, "init_s", "bram", 7
            )
            excl = [d for i, d in enumerate(diffs) if (doc["per_seed"][i]["seed"] != spec.discovery_seed)]
            if excl:
                w_ex = wilcoxon_signed_rank_exact_with_ties(excl)
                entry["discovery_seed_excluded"] = {
                    "excluded_seed": spec.discovery_seed,
                    "n_pairs": len(excl),
                    "median_diff_mhz": round(statistics.median(excl), 2),
                    "wins_positive": sum(1 for d in excl if d > 0),
                    "wilcoxon_exact": w_ex,
                    "hodges_lehmann_median_mhz": round(hodges_lehmann_median(excl), 2),
                    "label": "post-hoc sensitivity",
                }
        comparisons.append(entry)

    return {
        "schema": "track_c_stats_rigor_paired_null/1",
        "evidence_label": "measured_eda nextpnr-timed paired fmax deltas",
        "multiple_comparison": {
            "method": "holm_bonferroni_post_hoc",
            "family": "three_ten_seed_paired_comparisons",
            "adjusted": holm_bonferroni(raw_p),
        },
        "comparisons": comparisons,
        "distinction": (
            "Wilcoxon failure to reject does not prove equivalence; TOST uses stated post-hoc margins."
        ),
    }


def _bootstrap_median_ci(
    diffs: Sequence[float],
    *,
    reps: int = 10000,
    seed: int = 88,
) -> dict[str, float]:
    if len(diffs) < 2:
        m = float(diffs[0]) if diffs else 0.0
        return {"median_mhz": m, "ci95_low_mhz": m, "ci95_high_mhz": m}
    rng = random.Random(seed)
    n = len(diffs)
    meds: list[float] = []
    for _ in range(reps):
        sample = [diffs[rng.randrange(n)] for _ in range(n)]
        meds.append(statistics.median(sample))
    meds.sort()
    return {
        "median_mhz": round(statistics.median(diffs), 2),
        "ci95_low_mhz": round(meds[int(0.025 * reps)], 2),
        "ci95_high_mhz": round(meds[int(0.975 * reps) - 1], 2),
        "bootstrap_reps": reps,
    }


def build_prospective_seal_chronology() -> dict[str, Any]:
    sums_path = PREREG_DIR / "SHA256SUMS.json"
    sums = json.loads(sums_path.read_text()) if sums_path.is_file() else {}
    file_hashes = sums.get("files") or {}

    receipt_paths = sorted(SEALED_DIR.rglob("p_storage_*.json"))
    receipt_times: list[str] = []
    receipt_hash_rows: list[dict[str, Any]] = []
    for p in receipt_paths:
        doc = json.loads(p.read_text())
        ts = doc.get("created_at_utc")
        if ts:
            receipt_times.append(ts)
        receipt_hash_rows.append(
            {
                "path": p.relative_to(ROOT).as_posix(),
                "sha256": _sha256_file(p),
                "created_at_utc": ts,
                }
        )

    rows: list[dict[str, Any]] = []
    for name, digest in sorted(file_hashes.items()):
        rel = f"paper/track_c/preregistered/prospective_v1/{name}"
        git_row = _git_first_commit(rel) or {}
        rows.append(
            {
                "artifact": rel,
                "sha256": digest,
                "git_first_commit": git_row,
                "class": "preregistered_phase1_post_hoc_git_order",
            }
        )

    chronology = [
        {
            "event": "phase1_preregistered_bundle_committed",
            "path_glob": "paper/track_c/preregistered/prospective_v1/*",
            "git": _git_first_commit("paper/track_c/preregistered/prospective_v1/predictions_production.json"),
            "bundle_sha256": sums.get("prospective_bundle_sha256"),
        },
        {
            "event": "phase2_scorer_first_committed",
            "path": "eval/score_prospective_v1.py",
            "git": _git_first_commit("eval/score_prospective_v1.py"),
        },
        {
            "event": "sealed_pr16_receipts_first_committed",
            "path_glob": "sealed/prospective_v1/**",
            "git": _git_first_commit("sealed/prospective_v1"),
        },
        {
            "event": "earliest_pr16_receipt_created_at_utc",
            "timestamp_utc": min(receipt_times) if receipt_times else None,
            "source": "receipt.created_at_utc (measured_eda run metadata)",
        },
        {
            "event": "latest_pr16_receipt_created_at_utc",
            "timestamp_utc": max(receipt_times) if receipt_times else None,
            "source": "receipt.created_at_utc",
        },
    ]

    protocol_rows = [
        ("T2 width holdout", "Retrospective, fit-disjoint"),
        ("T16 25-row T2-only fold", "Retrospective cross-image transfer"),
        ("T16 production calibration widths", "In training"),
        ("T32", "Retrospective, replay-verified frozen prediction"),
        ("PR16 primary score", "Prospectively frozen content predictions"),
        ("PR16 corrected-gate score", "Post-hoc sensitivity"),
        ("Banked T32 LOGIC", "Post-hoc implementation experiment"),
    ]

    return {
        "schema": "track_c_prospective_seal_chronology/1",
        "evidence_label": "git history on this clone + receipt metadata + preregistered digests (read-only)",
        "preregistered_files": rows,
        "timeline": chronology,
        "sealed_receipt_count": len(receipt_paths),
        "protocol_classification_post_hoc": [
            {"evaluation": a, "classification": b} for a, b in protocol_rows
        ],
        "note": (
            "Git first-commit times and receipt created_at_utc must be read together; sweeps can finish "
            "before bytes land on main. External review cited anchor d62bc3f; that commit is not in this "
            "clone (unverified here)."
        ),
    }


def _tex_num(x: Any, *, digits: int = 2) -> str:
    if x is None:
        return "NA"
    if isinstance(x, (int, float)):
        return f"{float(x):.{digits}f}"
    return str(x)


def write_macros_tex(path: Path, macros: dict[str, str]) -> None:
    lines = ["% Auto-generated by eval/track_c/stats_rigor.py — do not edit by hand.", ""]
    for name, val in macros.items():
        safe = val.replace("_", r"\_")
        lines.append(f"\\newcommand{{\\{name}}}{{{safe}}}")
    lines.append("")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines))


def render_prospective_cluster_table(doc: dict[str, Any]) -> str:
    lut = doc["cluster_bootstrap"]["slice_lutx_mae"]
    fmax = doc["cluster_bootstrap"]["routed_fmax_mhz_mae"]
    lines = [
        "% Auto-generated prospective cluster inference (post-hoc estimands).",
        "\\begin{tabular}{lrrrr}",
        "\\toprule",
        "Metric & MAE & Workload CI low & Workload CI high & Width CI low/high (post-hoc) \\\\",
        "\\midrule",
        (
            f"Slice LUTX & {_tex_num(doc['pooled_mae']['slice_lutx'], digits=2)} "
            f"& {_tex_num(lut['workload_clustered_ci95']['low'])} "
            f"& {_tex_num(lut['workload_clustered_ci95']['high'])} "
            f"& [{_tex_num(lut['width_clustered_ci95_post_hoc']['low'])}, "
            f"{_tex_num(lut['width_clustered_ci95_post_hoc']['high'])}] \\\\"
        ),
        (
            f"Routed fmax (MHz) & {_tex_num(doc['pooled_mae']['routed_fmax_mhz'])} "
            f"& {_tex_num(fmax['workload_clustered_ci95']['low'])} "
            f"& {_tex_num(fmax['workload_clustered_ci95']['high'])} "
            f"& [{_tex_num(fmax['width_clustered_ci95_post_hoc']['low'])}, "
            f"{_tex_num(fmax['width_clustered_ci95_post_hoc']['high'])}] \\\\"
        ),
        "\\bottomrule",
        "\\end{tabular}",
    ]
    return "\n".join(lines) + "\n"


def render_paired_null_table(doc: dict[str, Any]) -> str:
    lines = [
        "% Auto-generated paired null-replication rigor (measured_eda nextpnr-timed).",
        "\\begin{tabular}{lrrrrl}",
        "\\toprule",
        "Comparison & $n$ & Median $\\Delta$ MHz & HL MHz & Wilcoxon $p$ & TOST equiv. \\\\",
        "\\midrule",
    ]
    for row in doc["comparisons"]:
        w = row["wilcoxon_exact"]
        tost = row["tost_equivalence"]
        equiv = tost.get("equivalent_at_alpha")
        eq_s = "yes" if equiv else ("no" if equiv is False else "NA")
        lines.append(
            f"{row['comparison_id'].replace('_', r'\_')} & {row['n_pairs']} & "
            f"{_tex_num(row['median_diff_mhz'])} & {_tex_num(row['hodges_lehmann_median_mhz'])} & "
            f"{_tex_num(w.get('p_value_two_sided'), digits=4)} & {eq_s} \\\\"
        )
    lines.extend(["\\bottomrule", "\\end{tabular}"])
    return "\n".join(lines) + "\n"


def render_chronology_table(doc: dict[str, Any]) -> str:
    lines = [
        "% Prospective PR16 seal chronology (machine-generated).",
        "\\begin{tabular}{lll}",
        "\\toprule",
        "Stage & UTC timestamp / commit & Evidence \\\\",
        "\\midrule",
    ]
    for ev in doc["timeline"]:
        if ev.get("git"):
            g = ev["git"]
            ts = g.get("commit_timestamp_utc", "")
            sha = g.get("commit_sha256_prefix", "")
            lines.append(f"{ev['event'].replace('_', ' ')} & {ts} ({sha}) & git \\\\")
        else:
            lines.append(
                f"{ev['event'].replace('_', ' ')} & {ev.get('timestamp_utc', '')} & "
                f"{ev.get('source', 'metadata')} \\\\"
            )
    lines.extend(["\\bottomrule", "\\end{tabular}"])
    return "\n".join(lines) + "\n"


def macros_from_reports(
    prospective: dict[str, Any],
    paired: dict[str, Any],
    chronology: dict[str, Any],
) -> dict[str, str]:
    lut = prospective["cluster_bootstrap"]["slice_lutx_mae"]
    fmax = prospective["cluster_bootstrap"]["routed_fmax_mhz_mae"]
    deff_lut = prospective["design_effect"]["slice_lutx"]
    macros: dict[str, str] = {
        "StatrigPRdistinctImages": str(prospective["distinct_coefficient_images"]),
        "StatrigPRscoredRows": str(prospective["scored_rows"]),
        "StatrigPRlutxMAE": _tex_num(prospective["pooled_mae"]["slice_lutx"]),
        "StatrigPRfmaxMAE": _tex_num(prospective["pooled_mae"]["routed_fmax_mhz"]),
        "StatrigPRlutxCIworkloadLow": _tex_num(lut["workload_clustered_ci95"]["low"]),
        "StatrigPRlutxCIworkloadHigh": _tex_num(lut["workload_clustered_ci95"]["high"]),
        "StatrigPRlutxCIwidthLow": _tex_num(lut["width_clustered_ci95_post_hoc"]["low"]),
        "StatrigPRlutxCIwidthHigh": _tex_num(lut["width_clustered_ci95_post_hoc"]["high"]),
        "StatrigPRfmaxCIworkloadLow": _tex_num(fmax["workload_clustered_ci95"]["low"]),
        "StatrigPRfmaxCIworkloadHigh": _tex_num(fmax["workload_clustered_ci95"]["high"]),
        "StatrigPRfmaxCIwidthLow": _tex_num(fmax["width_clustered_ci95_post_hoc"]["low"]),
        "StatrigPRfmaxCIwidthHigh": _tex_num(fmax["width_clustered_ci95_post_hoc"]["high"]),
        "StatrigPRdesignEffectLUTX": _tex_num(deff_lut.get("design_effect_approx")),
        "StatrigPReffectiveNLUTX": _tex_num(deff_lut.get("effective_n_approx")),
        "StatrigPRwinnerAgree": _tex_num(prospective["winner_agreement_rigor"].get("ridge_vs_measured_rate")),
        "StatrigPRfixedBRAMagree": _tex_num(
            prospective["winner_agreement_rigor"].get("fixed_bram_baseline_agreement")
        ),
    }
    for row in paired["comparisons"]:
        cid = row["comparison_id"]
        key = "".join(p.capitalize() for p in cid.split("_")[:4])
        macros[f"StatrigPaired{key}P"] = _tex_num(row["wilcoxon_exact"]["p_value_two_sided"], digits=4)
        macros[f"StatrigPaired{key}Median"] = _tex_num(row["median_diff_mhz"])
    earliest = next(
        (e.get("timestamp_utc") for e in chronology["timeline"] if e.get("event") == "earliest_pr16_receipt_created_at_utc"),
        "",
    )
    macros["StatrigSealEarliestReceiptUTC"] = earliest or "unverified"
    return macros


def write_bundle(out_dir: Path | None = None) -> dict[str, str]:
    out = out_dir or GENERATED
    prospective = build_prospective_cluster_report()
    paired = build_paired_null_rigor_report()
    chronology = build_prospective_seal_chronology()

    paths = {
        "stats_rigor_prospective.json": out / "stats_rigor_prospective.json",
        "stats_rigor_paired_null.json": out / "stats_rigor_paired_null.json",
        "prospective_seal_chronology.json": out / "prospective_seal_chronology.json",
        "macros_stats_rigor.tex": out / "macros_stats_rigor.tex",
        "table_prospective_cluster_inference.tex": out / "table_prospective_cluster_inference.tex",
        "table_paired_null_rigor.tex": out / "table_paired_null_rigor.tex",
        "table_prospective_seal_chronology.tex": out / "table_prospective_seal_chronology.tex",
    }

    write_generated_json(paths["stats_rigor_prospective.json"], prospective)
    write_generated_json(paths["stats_rigor_paired_null.json"], paired)
    write_generated_json(paths["prospective_seal_chronology.json"], chronology)
    write_macros_tex(paths["macros_stats_rigor.tex"], macros_from_reports(prospective, paired, chronology))
    paths["table_prospective_cluster_inference.tex"].write_text(render_prospective_cluster_table(prospective))
    paths["table_paired_null_rigor.tex"].write_text(render_paired_null_table(paired))
    paths["table_prospective_seal_chronology.tex"].write_text(render_chronology_table(chronology))
    return {k: str(v.relative_to(ROOT)) for k, v in paths.items()}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--out-dir",
        type=Path,
        default=GENERATED,
        help="Output directory (default: paper/track_c/generated/)",
    )
    args = parser.parse_args()
    paths = write_bundle(args.out_dir)
    print(json.dumps(paths, indent=2))


if __name__ == "__main__":
    main()