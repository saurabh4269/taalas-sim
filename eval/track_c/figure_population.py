#!/usr/bin/env python3
"""Figure membership from frozen evaluation manifest (Codex review finding 11)."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Sequence

from eval.receipts import load_receipt
from eval.track_c.analysis import T2_PREREGISTERED_BLIND_SEEDS
from eval.track_c.calibration_pool import T16_CALIBRATION_WIDTHS
from eval.track_c.matrix import TRACK_C_EXECUTED_WIDTHS

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_MEMBERSHIP = ROOT / "paper" / "track_c" / "generated" / "evaluation_membership.json"

# Colorblind-safe (IBM Design Library inspired)
CB_PALETTE = (
    "#648fff",
    "#785ef0",
    "#dc267f",
    "#fe6100",
    "#ffb000",
    "#785ef0",
)


class FigurePopulationSpec:
    """Declared receipt population for one figure generator."""

    __slots__ = (
        "figure_id",
        "membership_pool",
        "image_id",
        "implementation_seeds",
        "widths",
        "exclude_free",
        "description",
    )

    def __init__(
        self,
        figure_id: str,
        membership_pool: str,
        *,
        image_id: str | None = None,
        implementation_seeds: Sequence[int] | None = None,
        widths: Sequence[int] | None = None,
        exclude_free: bool = True,
        description: str = "",
    ) -> None:
        self.figure_id = figure_id
        self.membership_pool = membership_pool
        self.image_id = image_id
        self.implementation_seeds = tuple(implementation_seeds) if implementation_seeds else None
        self.widths = tuple(widths) if widths else None
        self.exclude_free = exclude_free
        self.description = description

    def to_dict(self) -> dict[str, Any]:
        return {
            "figure_id": self.figure_id,
            "membership_pool": self.membership_pool,
            "image_id": self.image_id,
            "implementation_seeds": list(self.implementation_seeds) if self.implementation_seeds else None,
            "widths": list(self.widths) if self.widths else None,
            "exclude_free": self.exclude_free,
            "description": self.description,
        }


FIGURE_POPULATION_SPECS: dict[str, FigurePopulationSpec] = {
    "track_c_lut_vs_p": FigurePopulationSpec(
        "track_c_lut_vs_p",
        "t2_mapper_policy_seed7",
        image_id="T2",
        implementation_seeds=(7,),
        widths=TRACK_C_EXECUTED_WIDTHS,
        description="T2 mapper policy census, seed 7, executed calibration widths.",
    ),
    "track_c_fmax_vs_p": FigurePopulationSpec(
        "track_c_fmax_vs_p",
        "t2_mapper_policy_seed7",
        image_id="T2",
        implementation_seeds=(7,),
        widths=TRACK_C_EXECUTED_WIDTHS,
        description="T2 routed fmax vs P (nextpnr-timed), seed 7.",
    ),
    "track_c_pareto": FigurePopulationSpec(
        "track_c_pareto",
        "t2_mapper_policy_seed7",
        image_id="T2",
        implementation_seeds=(7,),
        widths=TRACK_C_EXECUTED_WIDTHS,
        description="LUTX vs fmax Pareto, T2 seed 7.",
    ),
    "track_c_winner_margin": FigurePopulationSpec(
        "track_c_winner_margin",
        "seed_replication_t2_diagnostic",
        image_id="T2",
        implementation_seeds=T2_PREREGISTERED_BLIND_SEEDS,
        widths=TRACK_C_EXECUTED_WIDTHS,
        description="T2 DF_max winner margin, seeds 7/13/29.",
    ),
    "track_c_t2_seed_fmax_variance": FigurePopulationSpec(
        "track_c_t2_seed_fmax_variance",
        "seed_replication_t2_diagnostic",
        image_id="T2",
        implementation_seeds=T2_PREREGISTERED_BLIND_SEEDS,
        widths=TRACK_C_EXECUTED_WIDTHS,
        description="T2 multi-seed fmax variance panel, seeds 7/13/29.",
    ),
    "track_c_seed_fmax_variance": FigurePopulationSpec(
        "track_c_seed_fmax_variance",
        "seed_replication_pilot7_diagnostic",
        image_id="PILOT7",
        implementation_seeds=T2_PREREGISTERED_BLIND_SEEDS,
        widths=(8, 16, 32),
        description="PILOT7 replication panel, seeds 7/13/29, P∈{8,16,32}.",
    ),
    "fig_geometry_vs_content": FigurePopulationSpec(
        "fig_geometry_vs_content",
        "loo_train_t2_test_t16",
        image_id="T16",
        implementation_seeds=(7,),
        widths=T16_CALIBRATION_WIDTHS,
        description="Geometry/copy baseline uses T16/PR16 pairing (not LOO receipts); manifest anchor.",
    ),
}


def load_membership_manifest(path: Path | None = None) -> dict[str, Any]:
    path = path or DEFAULT_MEMBERSHIP
    if not path.is_file():
        raise FileNotFoundError(f"missing evaluation membership manifest: {path}")
    return json.loads(path.read_text())


def load_receipts_for_spec(
    spec: FigurePopulationSpec,
    *,
    manifest_path: Path | None = None,
) -> list[dict[str, Any]]:
    manifest = load_membership_manifest(manifest_path)
    pop = (manifest.get("populations") or {}).get(spec.membership_pool)
    if not pop:
        raise KeyError(f"unknown pool {spec.membership_pool!r} in membership manifest")
    out: list[dict[str, Any]] = []
    for row in pop.get("receipts") or []:
        rpath = ROOT / row["path"]
        doc = load_receipt(rpath)
        doc["_path"] = str(rpath)
        if spec.exclude_free and str(doc.get("storage_style") or "").lower() == "free":
            continue
        if spec.image_id and str(doc.get("image_id") or "").upper() != spec.image_id.upper():
            continue
        seed = int((doc.get("seed") or {}).get("implementation") or 0)
        if spec.implementation_seeds and seed not in spec.implementation_seeds:
            continue
        p = int(doc.get("read_parallelism_p") or 0)
        if spec.widths and p not in spec.widths:
            continue
        out.append(doc)
    return out


def filter_receipts_for_spec(
    receipts: Sequence[dict[str, Any]],
    spec: FigurePopulationSpec,
) -> list[dict[str, Any]]:
    out: list[dict[str, Any]] = []
    for doc in receipts:
        if spec.exclude_free and str(doc.get("storage_style") or "").lower() == "free":
            continue
        if spec.image_id and str(doc.get("image_id") or "").upper() != spec.image_id.upper():
            continue
        seed = int((doc.get("seed") or {}).get("implementation") or 0)
        if spec.implementation_seeds and seed not in spec.implementation_seeds:
            continue
        p = int(doc.get("read_parallelism_p") or 0)
        if spec.widths and p not in spec.widths:
            continue
        out.append(doc)
    return out


def assert_figure_population(
    figure_id: str,
    used_receipts: Sequence[dict[str, Any]],
    *,
    manifest_path: Path | None = None,
    allow_empty: bool = False,
) -> dict[str, Any]:
    spec = FIGURE_POPULATION_SPECS.get(figure_id)
    if spec is None:
        raise KeyError(f"no FigurePopulationSpec for {figure_id!r}")
    if not used_receipts and not allow_empty:
        raise AssertionError(f"{figure_id}: no receipts after filtering (pending data)")
    canonical = load_receipts_for_spec(spec, manifest_path=manifest_path)
    used_keys = {
        (
            str(r.get("image_id") or ""),
            str(r.get("storage_style") or "").lower(),
            int(r.get("read_parallelism_p") or 0),
            int((r.get("seed") or {}).get("implementation") or 0),
            str(r.get("_path") or ""),
        )
        for r in used_receipts
    }
    canon_keys = {
        (
            str(r.get("image_id") or ""),
            str(r.get("storage_style") or "").lower(),
            int(r.get("read_parallelism_p") or 0),
            int((r.get("seed") or {}).get("implementation") or 0),
            str(r.get("_path") or ""),
        )
        for r in canonical
    }
    if used_keys != canon_keys:
        extra = used_keys - canon_keys
        missing = canon_keys - used_keys
        raise AssertionError(
            f"{figure_id}: population mismatch vs manifest {spec.membership_pool}: "
            f"extra={len(extra)} missing={len(missing)}"
        )
    return {
        "figure_id": figure_id,
        "membership_pool": spec.membership_pool,
        "n_receipts": len(used_receipts),
        "population_label": spec.description,
        "evidence_label": "measured_eda",
    }


def caption_macro_lines(figure_id: str, meta: dict[str, Any]) -> list[str]:
    pool = meta.get("membership_pool", "unknown")
    n = meta.get("n_receipts", 0)
    label = meta.get("population_label", "")
    safe_id = figure_id.replace("-", "_")
    lines = [
        f"% auto-generated figure population (evaluation_membership.json pool: {pool})",
        f"\\providecommand{{\\FigPop{safe_id}N}}{{{n}}}",
        f"\\providecommand{{\\FigPop{safe_id}Pool}}{{{_tex_escape(pool)}}}",
        (
            f"\\providecommand{{\\FigPop{safe_id}Note}}{{{_tex_escape(label)}; "
            f"$n={n}$; measured\\_eda nextpnr-timed.}}"
        ),
    ]
    return lines


def _tex_escape(s: str) -> str:
    return (
        s.replace("\\", "\\textbackslash{}")
        .replace("_", "\\_")
        .replace("%", "\\%")
        .replace("&", "\\&")
    )


def write_figure_population_bundle(
    *,
    out_dir: Path,
    manifest_path: Path | None = None,
    figure_runs: dict[str, Sequence[dict[str, Any]]] | None = None,
) -> dict[str, Path]:
    out_dir.mkdir(parents=True, exist_ok=True)
    manifest_path = manifest_path or DEFAULT_MEMBERSHIP
    records: list[dict[str, Any]] = []
    macro_lines: list[str] = ["% auto-generated; figure population caption macros (ADR-123)"]
    figure_runs = figure_runs or {}

    for figure_id in FIGURE_POPULATION_SPECS:
        used = figure_runs.get(figure_id)
        if used is None:
            spec = FIGURE_POPULATION_SPECS[figure_id]
            try:
                used = load_receipts_for_spec(spec, manifest_path=manifest_path)
            except FileNotFoundError:
                used = []
        allow_empty = figure_id == "fig_geometry_vs_content"
        if used:
            meta = assert_figure_population(
                figure_id, used, manifest_path=manifest_path, allow_empty=allow_empty
            )
        else:
            spec = FIGURE_POPULATION_SPECS[figure_id]
            meta = {
                "figure_id": figure_id,
                "membership_pool": spec.membership_pool,
                "n_receipts": 0,
                "population_label": spec.description,
                "status": "pending",
            }
        records.append(meta)
        if used or meta.get("n_receipts"):
            macro_lines.extend(caption_macro_lines(figure_id, meta))

    json_path = out_dir / "figure_populations.json"
    tex_path = out_dir / "macros_figure_populations.tex"
    from eval.track_c.repo_paths import write_generated_json

    try:
        manifest_rel = str(manifest_path.relative_to(ROOT))
    except ValueError:
        manifest_rel = str(manifest_path)
    write_generated_json(
        json_path,
        {
            "schema": "track_c_figure_populations/1",
            "membership_manifest": manifest_rel,
            "figures": records,
        },
    )
    tex_path.write_text("\n".join(macro_lines) + "\n")
    return {"json": json_path, "tex": tex_path}