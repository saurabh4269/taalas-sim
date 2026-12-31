#!/usr/bin/env python3
"""Geometry-vs-content invariance (T16 vs PR16) and post-hoc copy baseline (Codex N5/N8)."""

from __future__ import annotations

import json
from collections import defaultdict
from pathlib import Path
from typing import Any, Sequence

from eval.receipts import load_receipt
from eval.track_c.attribution import explicit_init_attribution
from eval.track_c.model import _mae_summary
from eval.track_c.prospective_v1 import (
    ATTEMPT_TAG,
    IMPLEMENTATION_SEEDS,
    WIDTHS_P,
)
from eval.score_prospective_v1 import (
    frozen_prediction_lookup,
    load_frozen_artifacts,
    load_prospective_receipts,
    measured_row,
)
from eval.track_c.tournament import SELECT_FAMILIES

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUT = ROOT / "paper" / "track_c" / "generated"
RESULTS = ROOT / "results"
SEALED_PR16 = ROOT / "sealed" / "prospective_v1"

T16_ATTEMPT = "t16_clean_v1"
T16_CAL_WIDTHS = (8, 32, 64)

ROUTED_COORDS = (
    "slice_lutx",
    "slice_ffx",
    "ramb36e1",
    "ramb18e1",
    "occupied_lut_positions",
    "routed_fmax_mhz",
    "routing_share_pct",
)


def _style_slug(style: str) -> str:
    s = str(style).lower()
    if s == "logic_inferred":
        return "logic_inferred"
    return s


def t16_receipt_path(p: int, style: str, seed: int) -> Path:
    return RESULTS / f"p_storage_P{p}_{_style_slug(style)}_s{seed}_{T16_ATTEMPT}.json"


def pr16_receipt_path(p: int, style: str, seed: int) -> Path:
    return SEALED_PR16 / f"seed{seed}" / f"p_storage_P{p}_{_style_slug(style)}_s{seed}_{ATTEMPT_TAG}.json"


def load_t16_receipt(p: int, style: str, seed: int) -> dict[str, Any] | None:
    path = t16_receipt_path(p, style, seed)
    if not path.is_file():
        return None
    doc = load_receipt(path)
    doc["_path"] = str(path)
    return doc


def load_pr16_receipt(p: int, style: str, seed: int) -> dict[str, Any] | None:
    path = pr16_receipt_path(p, style, seed)
    if not path.is_file():
        return None
    doc = load_receipt(path)
    doc["_path"] = str(path)
    return doc


def _coord_bundle(receipt: dict[str, Any]) -> dict[str, Any]:
    res = receipt.get("resources") or {}
    bel = res.get("routed_physical_bels") or {}
    cp = res.get("critical_path_breakdown") or {}
    r18 = bel.get("ramb18e1")
    r36 = bel.get("ramb36e1")
    if r18 is None and r36 is None:
        yosys = res.get("yosys_synth_cells") or {}
        r18 = yosys.get("ramb18e1") or 0
        r36 = yosys.get("ramb36e1") or 0
    return {
        "slice_lutx": float(bel.get("slice_lutx") or res.get("slice_lutx") or 0),
        "slice_ffx": float(bel.get("slice_ffx") or res.get("ff") or 0),
        "ramb36e1": float(r36 or 0),
        "ramb18e1": float(r18 or 0),
        "occupied_lut_positions": bel.get("occupied_lut_positions"),
        "routed_fmax_mhz": float(res.get("routed_fmax_mhz") or 0),
        "routing_share_pct": cp.get("routing_share_pct"),
        "label": "measured_eda",
    }


def _coords_match(a: dict[str, Any], b: dict[str, Any], *, rtol_fmax: float = 1e-6) -> tuple[bool, dict[str, bool]]:
    per: dict[str, bool] = {}
    for key in ROUTED_COORDS:
        va, vb = a.get(key), b.get(key)
        if va is None and vb is None:
            per[key] = True
            continue
        if va is None or vb is None:
            per[key] = False
            continue
        if key == "routed_fmax_mhz":
            per[key] = abs(float(va) - float(vb)) <= rtol_fmax
        elif isinstance(va, float):
            per[key] = abs(float(va) - float(vb)) < 0.5
        else:
            per[key] = int(va) == int(vb)
    return all(per.values()), per


def _yosys_cell_fingerprint(receipt: dict[str, Any]) -> dict[str, int]:
    res = receipt.get("resources") or {}
    cells = (res.get("yosys_synth_cells") or {}).get("cells_by_type") or res.get("cells_by_type") or {}
    return {str(k): int(v) for k, v in sorted(cells.items())}


def compare_matched_pair(
    t16: dict[str, Any],
    pr16: dict[str, Any],
) -> dict[str, Any]:
    coords_t16 = _coord_bundle(t16)
    coords_pr16 = _coord_bundle(pr16)
    exact, per_coord = _coords_match(coords_t16, coords_pr16)
    style = str(t16.get("storage_style") or "").lower()
    return {
        "read_parallelism_p": int(t16.get("read_parallelism_p") or 0),
        "storage_style": style,
        "implementation_seed": (t16.get("seed") or {}).get("implementation"),
        "coordinates_match_exactly": exact,
        "per_coordinate_match": per_coord,
        "t16": coords_t16,
        "pr16": coords_pr16,
        "t16_configuration_sha256": t16.get("configuration_sha256"),
        "pr16_configuration_sha256": pr16.get("configuration_sha256"),
        "configuration_sha256_match": t16.get("configuration_sha256") == pr16.get("configuration_sha256"),
        "t16_logical_trits_sha256": t16.get("logical_trits_sha256"),
        "pr16_logical_trits_sha256": pr16.get("logical_trits_sha256"),
        "yosys_cells_match": _yosys_cell_fingerprint(t16) == _yosys_cell_fingerprint(pr16),
        "yosys_cells_t16": _yosys_cell_fingerprint(t16),
        "yosys_cells_pr16": _yosys_cell_fingerprint(pr16),
        "t16_synth_script_sha256": (t16.get("synthesis_manifest") or {}).get("synth_script_sha256"),
        "pr16_synth_script_sha256": (pr16.get("synthesis_manifest") or {}).get("synth_script_sha256"),
        "evidence_label": "measured_eda",
    }


def exhaustive_geometry_comparison(
    *,
    widths: Sequence[int] = WIDTHS_P,
    seeds: Sequence[int] = IMPLEMENTATION_SEEDS,
    families: Sequence[str] = SELECT_FAMILIES,
) -> dict[str, Any]:
    pairs: list[dict[str, Any]] = []
    missing: list[dict[str, Any]] = []
    by_family: dict[str, dict[str, Any]] = defaultdict(
        lambda: {"matched": 0, "exact": 0, "non_exact": 0}
    )

    for seed in seeds:
        for p in widths:
            for fam in families:
                t16 = load_t16_receipt(p, fam, seed)
                pr16 = load_pr16_receipt(p, fam, seed)
                if t16 is None or pr16 is None:
                    missing.append(
                        {
                            "p": p,
                            "storage_style": fam,
                            "seed": seed,
                            "t16_present": t16 is not None,
                            "pr16_present": pr16 is not None,
                        }
                    )
                    continue
                row = compare_matched_pair(t16, pr16)
                pairs.append(row)
                bucket = by_family[fam]
                bucket["matched"] += 1
                if row["coordinates_match_exactly"]:
                    bucket["exact"] += 1
                else:
                    bucket["non_exact"] += 1

    non_logic = [r for r in pairs if r["storage_style"] != "logic_inferred"]
    logic = [r for r in pairs if r["storage_style"] == "logic_inferred"]

    def _summarize(rows: list[dict[str, Any]]) -> dict[str, Any]:
        if not rows:
            return {"n": 0}
        return {
            "n": len(rows),
            "exact_coordinate_matches": sum(1 for r in rows if r["coordinates_match_exactly"]),
            "yosys_cell_inventory_matches": sum(1 for r in rows if r["yosys_cells_match"]),
            "configuration_sha256_matches": sum(1 for r in rows if r["configuration_sha256_match"]),
        }

    logic_deltas: list[dict[str, Any]] = []
    for r in logic:
        d_lut = r["pr16"]["slice_lutx"] - r["t16"]["slice_lutx"]
        d_fmax = r["pr16"]["routed_fmax_mhz"] - r["t16"]["routed_fmax_mhz"]
        logic_deltas.append(
            {
                **{k: r[k] for k in ("read_parallelism_p", "implementation_seed")},
                "delta_lutx": d_lut,
                "delta_fmax_mhz": d_fmax,
                "delta_occupied_lut_positions": (
                    (r["pr16"]["occupied_lut_positions"] or 0)
                    - (r["t16"]["occupied_lut_positions"] or 0)
                ),
            }
        )

    return {
        "label": "measured_eda",
        "analysis": "geometry_vs_content_invariance",
        "sources": {
            "t16_glob": f"results/p_storage_P{{P}}_{{family}}_s{{seed}}_{T16_ATTEMPT}.json",
            "pr16_glob": f"sealed/prospective_v1/seed{{seed}}/p_storage_P{{P}}_{{family}}_s{{seed}}_{ATTEMPT_TAG}.json",
        },
        "pair_count": len(pairs),
        "missing_pair_count": len(missing),
        "missing_pairs": missing,
        "pairs": pairs,
        "per_family_summary": dict(by_family),
        "non_logic_inferred": _summarize(non_logic),
        "logic_inferred": _summarize(logic),
        "logic_inferred_deltas": logic_deltas,
        "mechanism_note": (
            "Identical routed coordinates with differing configuration_sha256 and logical_trits "
            "indicate content-independent placement/routing for fixed (P, family, implementation_seed) "
            "when synthesis preserves macro topology and INIT families only retarget LUT INIT constants."
        ),
    }


def _scoring_exclusion(
    receipt: dict[str, Any],
    *,
    init_inclusive: bool,
) -> str | None:
    from eval.score_prospective_v1 import _primary_scoring_exclusion

    reason = _primary_scoring_exclusion(receipt)
    if init_inclusive and reason in ("datapath_gate_failed", "init_gate_failed"):
        return None
    return reason


def _score_rows(
    receipts: Sequence[dict[str, Any]],
    *,
    production: dict[str, Any],
    predictor: str,
    width_filter: Sequence[int] | None,
    init_inclusive: bool,
    t16_copy_seed: int = 7,
) -> list[dict[str, Any]]:
    frozen_full = frozen_prediction_lookup(production, include_seed=True)
    frozen_by_family = frozen_prediction_lookup(production, include_seed=False)
    rows: list[dict[str, Any]] = []

    for rec in receipts:
        p = int(rec.get("read_parallelism_p") or 0)
        if width_filter is not None and p not in width_filter:
            continue
        seed = int((rec.get("seed") or {}).get("implementation") or 0)
        style = str(rec.get("storage_style") or "").lower()
        if _scoring_exclusion(rec, init_inclusive=init_inclusive):
            continue

        obs = measured_row(rec)

        if predictor == "ridge_production":
            pred_row = frozen_full.get(("PR16", p, style, seed)) or frozen_by_family.get(
                ("PR16", p, style)
            )
            if not pred_row:
                continue
            pred_lut = float(pred_row.get("slice_lutx") or 0)
            pred_fmax = float(pred_row.get("routed_fmax_mhz") or 0)
        elif predictor == "copy_t16_seed7":
            t16 = load_t16_receipt(p, style, t16_copy_seed)
            if t16 is None:
                continue
            obs_t16 = measured_row(t16)
            pred_lut = float(obs_t16["slice_lutx"])
            pred_fmax = float(obs_t16["routed_fmax_mhz"])
        else:
            raise ValueError(predictor)

        rows.append(
            {
                "read_parallelism_p": p,
                "storage_style": style,
                "implementation_seed": seed,
                "observed": {"slice_lutx": obs["slice_lutx"], "routed_fmax_mhz": obs["routed_fmax_mhz"]},
                "predicted": {"slice_lutx": pred_lut, "routed_fmax_mhz": pred_fmax},
                "abs_error": {
                    "slice_lutx": abs(pred_lut - float(obs["slice_lutx"])),
                    "routed_fmax_mhz": abs(pred_fmax - float(obs["routed_fmax_mhz"])),
                },
                "predictor": predictor,
                "evidence_label": "post_hoc" if predictor == "copy_t16_seed7" else "frozen_preregistered",
            }
        )
    return rows


def copy_baseline_report(
    *,
    prereg_dir: Path | None = None,
    sealed_dir: Path | None = None,
) -> dict[str, Any]:
    prereg_dir = prereg_dir or (ROOT / "paper" / "track_c" / "preregistered" / "prospective_v1")
    _manifest, production, _mapper = load_frozen_artifacts(prereg_dir)
    receipts = load_prospective_receipts(
        None,
        sealed_cohort_dir=sealed_dir or SEALED_PR16,
    )

    scenarios = [
        {
            "id": "calibration_widths_primary_rules",
            "width_filter": T16_CAL_WIDTHS,
            "init_inclusive": False,
        },
        {
            "id": "calibration_widths_init_inclusive",
            "width_filter": T16_CAL_WIDTHS,
            "init_inclusive": True,
        },
        {
            "id": "all_widths_primary_rules",
            "width_filter": None,
            "init_inclusive": False,
        },
        {
            "id": "all_widths_init_inclusive",
            "width_filter": None,
            "init_inclusive": True,
        },
    ]

    out_scenarios: list[dict[str, Any]] = []
    for sc in scenarios:
        ridge_rows = _score_rows(
            receipts,
            production=production,
            predictor="ridge_production",
            width_filter=sc["width_filter"],
            init_inclusive=sc["init_inclusive"],
        )
        copy_rows = _score_rows(
            receipts,
            production=production,
            predictor="copy_t16_seed7",
            width_filter=sc["width_filter"],
            init_inclusive=sc["init_inclusive"],
        )
        out_scenarios.append(
            {
                "scenario_id": sc["id"],
                "width_filter": list(sc["width_filter"]) if sc["width_filter"] else list(WIDTHS_P),
                "init_inclusive": sc["init_inclusive"],
                "ridge_production": _mae_summary(ridge_rows),
                "copy_t16_seed7_measurement": _mae_summary(copy_rows),
                "copy_predictor_note": (
                    "Post-hoc: predict PR16 by copying T16 t16_clean_v1 seed-7 measured_eda "
                    "coordinates at the same (P, storage_style). Not preregistered."
                ),
            }
        )

    return {
        "label": "post_hoc_copy_baseline",
        "t16_copy_seed": 7,
        "t16_calibration_widths": list(T16_CAL_WIDTHS),
        "scenarios": out_scenarios,
        "codex_reference_rows_27": {
            "ridge_lutx_mae": 503.46,
            "ridge_fmax_mae_mhz": 22.06,
            "copy_lutx_mae": 19.11,
            "copy_fmax_mae_mhz": 10.20,
        },
        "codex_reference_rows_45_init_inclusive": {
            "ridge_lutx_mae": 499.50,
            "ridge_fmax_mae_mhz": 23.34,
            "copy_lutx_mae": 11.47,
            "copy_fmax_mae_mhz": 9.55,
        },
    }


def init_mechanism_table(
    *,
    seeds: Sequence[int] = (7, 13, 29),
    widths: Sequence[int] = WIDTHS_P,
) -> dict[str, Any]:
    rows: list[dict[str, Any]] = []
    for p in widths:
        for seed in seeds:
            for style in ("init_p", "init_s"):
                rec = load_t16_receipt(p, style, seed)
                if rec is None:
                    continue
                attr = explicit_init_attribution(rec)
                rows.append(
                    {
                        "image_id": "T16",
                        "attempt": T16_ATTEMPT,
                        "implementation_seed": seed,
                        **attr,
                    }
                )
    return {
        "label": "measured_eda",
        "analysis": "init_p_vs_init_s_explicit_geometry",
        "geometry_source": "fpga/p_storage/explicit_init.py",
        "rows": rows,
        "interpretation": {
            "init_p": "P x ceil(Dw/32) LUT6_2 leaves; 32 trits per 64-bit INIT (two outputs).",
            "init_s": "2 x P x ceil(Dw/64) LUT6 leaves; one bit plane per 64-bit INIT.",
            "attribution": "Use explicit_init_attribution(); avoid subtraction-based common_compute proxy.",
        },
    }


def _tex_escape(s: str) -> str:
    return (
        s.replace("\\", "\\textbackslash{}")
        .replace("_", "\\_")
        .replace("%", "\\%")
        .replace("&", "\\&")
    )


def write_table_geometry_invariance(doc: dict[str, Any], path: Path) -> None:
    by_fam = doc.get("per_family_summary") or {}
    lines = [
        "% auto-generated; evidence: measured_eda; post-hoc geometry audit (ADR-121)",
        "\\begin{tabular}{@{}l r r r@{}}",
        "\\toprule",
        "Family & Matched pairs & Exact coord.\\ match & Non-exact \\\\",
        "\\midrule",
    ]
    for fam in SELECT_FAMILIES:
        b = by_fam.get(fam) or {}
        if not b.get("matched"):
            continue
        lines.append(
            f"{_tex_escape(fam)} & {b['matched']} & {b['exact']} & {b['non_exact']} \\\\"
        )
    nl = doc.get("non_logic_inferred") or {}
    lines += [
        "\\midrule",
        f"Non-logic total & {nl.get('n', 0)} & {nl.get('exact_coordinate_matches', 0)} & "
        f"{int(nl.get('n', 0)) - int(nl.get('exact_coordinate_matches', 0))} \\\\",
        "\\bottomrule",
        "\\end{tabular}",
        "",
    ]
    path.write_text("\n".join(lines))


def write_table_copy_baseline(doc: dict[str, Any], path: Path) -> None:
    lines = [
        "% auto-generated; evidence: post-hoc (copy baseline) vs frozen ridge",
        "\\begin{tabular}{@{}l r r r r@{}}",
        "\\toprule",
        "Scenario & Rows & Predictor & LUTX MAE & Fmax MAE (MHz) \\\\",
        "\\midrule",
    ]
    for sc in doc.get("scenarios") or []:
        sid = _tex_escape(str(sc.get("scenario_id") or ""))
        for tag, key in (("Ridge", "ridge_production"), ("Copy T16 s7", "copy_t16_seed7_measurement")):
            mae = sc.get(key) or {}
            n = mae.get("n") or 0
            lut = mae.get("slice_lutx_mae")
            fmax = mae.get("routed_fmax_mhz_mae")
            lut_s = f"{lut:.2f}" if lut is not None else "---"
            fmax_s = f"{fmax:.2f}" if fmax is not None else "---"
            lines.append(f"{sid} & {n} & {tag} & {lut_s} & {fmax_s} \\\\")
    lines += ["\\bottomrule", "\\end{tabular}", ""]
    path.write_text("\n".join(lines))


def write_table_init_mechanism(doc: dict[str, Any], path: Path) -> None:
    lines = [
        "% auto-generated; evidence: measured_eda nextpnr-timed; explicit_init.py geometry",
        "\\begin{tabular}{@{}r r l r r r r r@{}}",
        "\\toprule",
        "$P$ & Seed & Style & Wt.\\ leaves & LUTX & Occ.\\ LUT & Rtg.\\ \\% & Fmax \\\\",
        "\\midrule",
    ]
    for row in doc.get("rows") or []:
        if int(row.get("implementation_seed") or 0) != 7:
            continue
        p = row.get("read_parallelism_p")
        style = row.get("storage_style")
        leaves = row.get("weight_init_leaves_measured") or row.get("explicit_weight_leaves_projected")
        lutx = row.get("packed_slice_lutx")
        occ = row.get("occupied_lut_positions")
        rtg = row.get("routing_share_pct")
        fmax = row.get("routed_fmax_mhz")
        rtg_s = f"{float(rtg):.2f}" if rtg is not None else "---"
        fmax_s = f"{float(fmax):.2f}" if fmax is not None else "---"
        lines.append(
            f"{p} & 7 & {_tex_escape(str(style))} & {leaves} & {lutx} & {occ} & {rtg_s} & {fmax_s} \\\\"
        )
    lines += ["\\bottomrule", "\\end{tabular}", ""]
    path.write_text("\n".join(lines))


def write_geometry_proposal(path: Path) -> None:
    text = """# Geometry invariance framing (paper contribution sketch)

**Evidence labels:** Routed LUTX, occupied LUT positions, RAMB36E1, FFX, and **nextpnr-timed** fmax are **measured_eda**. The copy-T16-seed-7 PR16 predictor is **post-hoc** (Codex N5), not preregistered.

## Claim shape

1. **Geometry-controlled families** (INIT-P, INIT-S, BRAM, LUTRAM/distributed, FREE): For a fixed read width `P`, storage family, and implementation seed, changing only the coefficient tensor (T16 vs PR16 holdout) leaves the routed resource and timing coordinates invariant. Placement seed ties the physical solution; INIT retargeting does not alter macro topology.

2. **Content-controlled family** (LOGIC / inferred LUTROM): Synthesis expands different coefficient patterns into different LUT/FF inventories, so coordinates **differ** across images even at the same seed. This is the empirical boundary between "storage geometry" and "coefficient content" in the cost model.

3. **Predictive consequence:** A naive **copy** of T16 seed-7 measurements at the same `(P, family)` beats the preregistered ridge model on PR16 holdout rows restricted to T16 calibration widths — because ridge extrapolates cross-image size/content whereas geometry is already determined at implementation time.

4. **Placement variability:** Apparent timing advantages (e.g. T16 INIT-S +36 MHz vs BRAM at P=64 on seed 7) are not stable across implementation seeds; ten-seed evidence is required before claiming robust winner margins (PR #126).

## Suggested paragraph placement

- **Abstract / characterization:** One sentence on geometry invariance vs LOGIC content dependence.
- **Methods:** Cite `explicit_init.py` leaf formulas and `explicit_init_attribution()` instead of subtractive "common compute" proxies.
- **Results:** Table from `table_geometry_invariance.tex`; copy baseline in limitations or predictor audit (post-hoc).
- **Mechanism:** INIT-P vs INIT-S table (`table_init_mechanism.tex`) — same explicit weight leaves, different packing/routing overhead.

## Sources

- `eval/track_c/geometry_invariance.py`
- `paper/track_c/generated/geometry_invariance.json`
- Codex review N5/N8 (`codex_review_2026-12-31b.md`)
"""
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)


def write_geometry_bundle(out_dir: Path | None = None) -> dict[str, str]:
    out_dir = out_dir or DEFAULT_OUT
    out_dir.mkdir(parents=True, exist_ok=True)

    geom = exhaustive_geometry_comparison()
    copy_doc = copy_baseline_report()
    mech = init_mechanism_table()

    bundle = {
        "geometry_invariance": geom,
        "copy_baseline": copy_doc,
        "init_mechanism": mech,
    }

    json_path = out_dir / "geometry_invariance.json"
    json_path.write_text(json.dumps(bundle, indent=2) + "\n")

    seed7 = exhaustive_geometry_comparison(seeds=(7,))
    md_lines = [
        "# Geometry invariance and copy baseline (generated)",
        "",
        "## Non-LOGIC coordinate identity",
        "",
        f"- Seed 7 only: **{(seed7.get('non_logic_inferred') or {}).get('exact_coordinate_matches')}** / "
        f"**{(seed7.get('non_logic_inferred') or {}).get('n')}** exact (logic differs on all "
        f"{(seed7.get('logic_inferred') or {}).get('n')} pairs)",
        f"- Seeds 7/13/29 (pairs where both receipts exist): **{(geom.get('non_logic_inferred') or {}).get('exact_coordinate_matches')}** / "
        f"**{(geom.get('non_logic_inferred') or {}).get('n')}** exact; missing T16 beyond seed 7 "
        f"except T16 P16 bram/dist replications",
        "",
        "## Copy baseline MAE (post-hoc)",
        "",
    ]

    def _md_mae_line(scenario_id: str, label: str) -> None:
        for sc in copy_doc.get("scenarios") or []:
            if sc.get("scenario_id") != scenario_id:
                continue
            r = sc.get("ridge_production") or {}
            c = sc.get("copy_t16_seed7_measurement") or {}
            rl, rf = r.get("slice_lutx_mae"), r.get("routed_fmax_mhz_mae")
            cl, cf = c.get("slice_lutx_mae"), c.get("routed_fmax_mhz_mae")
            if rl is None or cl is None:
                return
            md_lines.append(
                f"- {label}: ridge LUTX **{rl:.2f}**, fmax **{rf:.2f}** MHz vs copy "
                f"**{cl:.2f}** / **{cf:.2f}** (n={c.get('n')})"
            )

    _md_mae_line("calibration_widths_primary_rules", "T16 cal widths P∈{8,32,64}, primary rules (n=27)")
    _md_mae_line(
        "calibration_widths_init_inclusive",
        "T16 cal widths, INIT-inclusive scorer (n=45)",
    )
    _md_mae_line("all_widths_primary_rules", "All widths, primary rules (full-width, n=45)")
    _md_mae_line("all_widths_init_inclusive", "All widths, INIT-inclusive (n=75 incl. FREE)")

    md_path = out_dir / "geometry_invariance.md"
    md_path.write_text("\n".join(md_lines) + "\n")

    tex_geom = out_dir / "table_geometry_invariance.tex"
    tex_copy = out_dir / "table_copy_baseline.tex"
    tex_mech = out_dir / "table_init_mechanism.tex"
    write_table_geometry_invariance(geom, tex_geom)
    write_table_copy_baseline(copy_doc, tex_copy)
    write_table_init_mechanism(mech, tex_mech)

    proposal = ROOT / "docs" / "paper_proposals" / "geometry_invariance_paragraph.md"
    write_geometry_proposal(proposal)

    return {
        "json": str(json_path.relative_to(ROOT)),
        "markdown": str(md_path.relative_to(ROOT)),
        "table_geometry_invariance": str(tex_geom.relative_to(ROOT)),
        "table_copy_baseline": str(tex_copy.relative_to(ROOT)),
        "table_init_mechanism": str(tex_mech.relative_to(ROOT)),
        "proposal": str(proposal.relative_to(ROOT)),
    }


def main() -> None:
    import argparse

    ap = argparse.ArgumentParser(description="Generate geometry invariance / copy baseline artifacts")
    ap.add_argument("--out", type=Path, default=DEFAULT_OUT)
    args = ap.parse_args()
    paths = write_geometry_bundle(args.out)
    print(json.dumps(paths, indent=2))


if __name__ == "__main__":
    main()