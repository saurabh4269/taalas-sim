#!/usr/bin/env python3
"""Track C FCCM figures: verified calibration receipts or explicit pending state."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Sequence

import matplotlib.pyplot as plt

from eval.track_c.matrix import TRACK_C_STORAGE_ARMS, TRACK_C_WIDTHS
from eval.track_c.model import FAMILY_ORDER

ROOT = Path(__file__).resolve().parents[2]
FIXTURE = Path(__file__).resolve().parent / "fixtures" / "example_sweep.json"
TEMPLATE_DIR = ROOT / "paper" / "figures" / "track_c_templates"
DEFAULT_PUB_DIR = ROOT / "paper" / "track_c" / "generated" / "figures"

PENDING_BANNER = "PENDING CLEAN CALIBRATION RECEIPTS"
FIXTURE_BANNER = "FIXTURE / EXAMPLE DATA — NOT MEASURED"


def _load_fixture(path: Path = FIXTURE) -> dict:
    return json.loads(path.read_text())


def _stamp(ax: plt.Axes, title: str, *, pending: bool, measured: bool = False) -> None:
    ax.set_title(title, fontsize=11)
    if measured:
        ax.text(
            0.02,
            0.98,
            "measured_eda (nextpnr-timed)",
            transform=ax.transAxes,
            fontsize=8,
            va="top",
            ha="left",
            color="#2d6a4f",
        )
        return
    banner = PENDING_BANNER if pending else FIXTURE_BANNER
    color = "darkorange" if pending else "red"
    ax.text(
        0.5,
        0.5,
        banner,
        transform=ax.transAxes,
        fontsize=14 if pending else 18,
        color=color,
        alpha=0.35,
        ha="center",
        va="center",
        rotation=15,
    )


def _series_from_receipts(receipts: Sequence[dict[str, Any]]) -> dict[str, Any] | None:
    if not receipts:
        return None
    label_map = {style: label for label, style in TRACK_C_STORAGE_ARMS}
    series: dict[str, dict[str, list[float]]] = {
        label_map.get(s, s): {"lut_sites": [], "fmax_mhz": []} for s in FAMILY_ORDER
    }
    p_vals = list(TRACK_C_WIDTHS)
    for label, style in TRACK_C_STORAGE_ARMS:
        for p in p_vals:
            match = next(
                (
                    r
                    for r in receipts
                    if int(r.get("read_parallelism_p") or 0) == p
                    and str(r.get("storage_style") or "").lower() == style
                ),
                None,
            )
            if match is None:
                series[label]["lut_sites"].append(float("nan"))
                series[label]["fmax_mhz"].append(float("nan"))
                continue
            bel = (match.get("resources") or {}).get("routed_physical_bels") or {}
            lut = bel.get("slice_lutx") or (match.get("resources") or {}).get("slice_lutx")
            fmax = (match.get("resources") or {}).get("routed_fmax_mhz")
            series[label]["lut_sites"].append(float(lut) if lut is not None else float("nan"))
            series[label]["fmax_mhz"].append(float(fmax) if fmax is not None else float("nan"))
    return {"label": "measured_eda", "p_values": p_vals, "series": series}


def figure_lut_resources(
    data: dict,
    dest: Path,
    *,
    pending: bool,
    measured: bool = False,
    figsize: tuple[float, float] = (6.5, 4.0),
) -> None:
    p_vals = data["p_values"]
    fig, ax = plt.subplots(figsize=figsize)
    for name, series in data["series"].items():
        ax.plot(p_vals, series["lut_sites"], marker="o", label=name)
    ax.set_xlabel("Read parallelism P")
    ax.set_ylabel("Routed SLICE_LUTX (measured_eda)")
    ax.set_xscale("log", base=2)
    ax.legend(loc="best", fontsize=8)
    _stamp(ax, "LUT vs P (Track C)", pending=pending, measured=measured)
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def figure_fmax(
    data: dict,
    dest: Path,
    *,
    pending: bool,
    measured: bool = False,
) -> None:
    p_vals = data["p_values"]
    fig, ax = plt.subplots(figsize=(6.5, 4.0))
    for name, series in data["series"].items():
        ax.plot(p_vals, series["fmax_mhz"], marker="s", label=name)
    ax.axhline(100.0, color="gray", linestyle="--", linewidth=0.8, label="100 MHz target")
    ax.set_xlabel("Read parallelism P")
    ax.set_ylabel("Routed Fmax (MHz, nextpnr_timed)")
    ax.set_xscale("log", base=2)
    ax.legend(loc="best", fontsize=8)
    _stamp(ax, "Fmax vs P (Track C)", pending=pending, measured=measured)
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def figure_pareto(
    data: dict,
    dest: Path,
    *,
    pending: bool,
    measured: bool = False,
) -> None:
    fig, ax = plt.subplots(figsize=(6.5, 4.0))
    for name, series in data["series"].items():
        xs = series["lut_sites"]
        ys = series["fmax_mhz"]
        ax.scatter(xs, ys, label=name)
        for p, x, y in zip(data["p_values"], xs, ys):
            if x == x and y == y:  # not NaN
                ax.annotate(f"P{p}", (x, y), fontsize=7, alpha=0.7)
    ax.set_xlabel("Routed SLICE_LUTX")
    ax.set_ylabel("Routed Fmax (MHz)")
    ax.legend(loc="best", fontsize=8)
    _stamp(ax, "Pareto map (Track C)", pending=pending, measured=measured)
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def render_all(out_dir: Path | None = None) -> list[Path]:
    """Legacy template figures (fixture data only)."""
    data = _load_fixture()
    out = out_dir or TEMPLATE_DIR
    out.mkdir(parents=True, exist_ok=True)
    paths = [
        out / "track_c_lut_vs_p_template.png",
        out / "track_c_fmax_vs_p_template.png",
        out / "track_c_pareto_template.png",
    ]
    figure_lut_resources(data, paths[0], pending=False)
    figure_fmax(data, paths[1], pending=False)
    figure_pareto(data, paths[2], pending=False)
    return paths


def figure_storage_common_stack(
    stack_doc: dict[str, Any],
    dest: Path,
    *,
    families: Sequence[str] | None = None,
) -> None:
    """Grouped stacks: Yosys storage leaves vs MAC/control LUT overhead proxy."""
    p_vals = stack_doc.get("p_values") or []
    series = stack_doc.get("series") or {}
    if not p_vals or not series:
        fig, ax = plt.subplots(figsize=(6.8, 4.0))
        _stamp(ax, "Storage vs common LUT (pending)", pending=True, measured=False)
        fig.tight_layout()
        fig.savefig(dest, dpi=150)
        plt.close(fig)
        return

    order = list(families) if families else ["bram", "init_p", "dist", "init_s", "logic_inferred"]
    order = [f for f in order if f in series]
    palette = plt.cm.tab10.colors  # type: ignore[attr-defined]
    fig, ax = plt.subplots(figsize=(7.4, 4.2))
    n_p = len(p_vals)
    n_f = len(order)
    group_width = 0.8
    bar_w = group_width / max(n_f, 1)
    for fi, fam in enumerate(order):
        s = series[fam]
        xs = [i - group_width / 2 + (fi + 0.5) * bar_w for i in range(n_p)]
        stor = []
        common = []
        for p in p_vals:
            idx = s["p"].index(p) if p in s["p"] else -1
            stor.append(s["storage_leaves"][idx] if idx >= 0 else 0.0)
            common.append(s["common_mac"][idx] if idx >= 0 else 0.0)
        color = palette[fi % len(palette)]
        ax.bar(xs, stor, width=bar_w * 0.95, color=color, alpha=0.95, label=fam if fi == 0 else None)
        ax.bar(xs, common, width=bar_w * 0.95, bottom=stor, color=color, alpha=0.45, hatch="//")

    ax.bar([], [], color="gray", alpha=0.95, label="storage leaves (Yosys)")
    ax.bar([], [], color="gray", alpha=0.45, hatch="//", label="MAC/control proxy")
    for fam, fi in zip(order, range(len(order))):
        ax.plot([], [], color=palette[fi % len(palette)], linewidth=6, label=fam)
    ax.set_xticks(range(n_p))
    ax.set_xticklabels([f"P{p}" for p in p_vals])
    ax.set_ylabel("SLICE_LUTX attribution (measured_eda)")
    title = f"Storage vs MAC LUT ({stack_doc.get('image_id')}, seed {stack_doc.get('seed')})"
    _stamp(ax, title, pending=False, measured=True)
    ax.legend(loc="upper left", fontsize=7, ncol=2)
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def figure_winner_margin(
    margin_agg: Sequence[dict[str, Any]],
    dest: Path,
    *,
    image_id: str = "T2",
) -> None:
    """Median DF_max margin (pp) of runner-up over winner at each P."""
    rows = [r for r in margin_agg if str(r.get("image_id")) == image_id]
    rows.sort(key=lambda r: int(r["read_parallelism_p"]))
    if not rows:
        fig, ax = plt.subplots(figsize=(6.5, 3.5))
        _stamp(ax, "Winner margin (pending)", pending=True, measured=False)
        fig.tight_layout()
        fig.savefig(dest, dpi=150)
        plt.close(fig)
        return

    ps = [int(r["read_parallelism_p"]) for r in rows]
    margins = [r.get("df_max_margin_pp") or 0.0 for r in rows]
    winners = [str(r.get("winner_mode") or "") for r in rows]
    fig, ax = plt.subplots(figsize=(6.8, 3.8))
    bars = ax.bar([f"P{p}" for p in ps], margins, color="#457b9d", alpha=0.9)
    for bar, w in zip(bars, winners):
        ax.text(
            bar.get_x() + bar.get_width() / 2,
            bar.get_height() + 0.02,
            w,
            ha="center",
            va="bottom",
            fontsize=7,
            rotation=0,
        )
    ax.set_ylabel("DF_max runner-up margin (pp, measured_eda)")
    ax.set_xlabel("Read parallelism P")
    _stamp(ax, f"Winning margin — {image_id}", pending=False, measured=True)
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def figure_pareto_by_image(
    pareto_doc: dict[str, Any],
    dest: Path,
    *,
    image_id: str = "T2",
) -> None:
    slices = pareto_doc.get("slices") or {}
    keys = sorted(k for k in slices if k.startswith(f"{image_id}|"))
    if not keys:
        fig, ax = plt.subplots(figsize=(6.5, 4.0))
        _stamp(ax, f"Pareto {image_id} (pending)", pending=True, measured=False)
        fig.tight_layout()
        fig.savefig(dest, dpi=150)
        plt.close(fig)
        return

    n = len(keys)
    cols = min(3, n)
    rows_n = (n + cols - 1) // cols
    fig, axes = plt.subplots(rows_n, cols, figsize=(3.6 * cols, 3.2 * rows_n), squeeze=False)
    for idx, key in enumerate(keys):
        ax = axes[idx // cols][idx % cols]
        pts = slices[key]
        p = key.split("|")[1]
        for pt in pts:
            x = pt["slice_lutx"]
            y = pt["routed_fmax_mhz"]
            on = pt.get("on_pareto_lut_fmax")
            ax.scatter(x, y, s=45, alpha=0.9 if on else 0.35, label=pt["storage_style"])
            if on:
                ax.annotate(str(pt["storage_style"]), (x, y), fontsize=6, xytext=(3, 3), textcoords="offset points")
        ax.set_title(p, fontsize=9)
        ax.set_xlabel("SLICE_LUTX")
        ax.set_ylabel("Fmax (MHz)")
        ax.grid(True, linestyle=":", alpha=0.3)
    for j in range(n, rows_n * cols):
        axes[j // cols][j % cols].axis("off")
    fig.suptitle(f"LUT–Fmax Pareto ({image_id}, seed {pareto_doc.get('reference_seed')})", fontsize=11)
    _stamp(axes[0][0], "", pending=False, measured=True)
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def figure_matched_seed_deltas(
    aggregates: Sequence[dict[str, Any]],
    dest: Path,
    *,
    image_id: str = "T16",
    pair: tuple[str, str] = ("init_s", "bram"),
) -> None:
    fa, fb = pair
    rows = [
        r
        for r in aggregates
        if r.get("image_id") == image_id and r.get("family_a") == fa and r.get("family_b") == fb
    ]
    rows.sort(key=lambda r: int(r["read_parallelism_p"]))
    fig, ax = plt.subplots(figsize=(6.8, 3.6))
    if not rows:
        _stamp(ax, "Matched-seed delta (pending)", pending=True, measured=False)
        fig.tight_layout()
        fig.savefig(dest, dpi=150)
        plt.close(fig)
        return
    ps = [int(r["read_parallelism_p"]) for r in rows]
    meds = [float(r["delta_median_mhz"]) for r in rows]
    ax.bar([f"P{p}" for p in ps], meds, color="#e76f51", alpha=0.85)
    ax.axhline(0.0, color="gray", linewidth=0.8)
    ax.set_ylabel(f"Δ fmax MHz ({fa} − {fb}, median seeds)")
    ax.set_title(f"{image_id} matched-seed timing delta")
    _stamp(ax, "matched seeds 7/13/29", pending=False, measured=True)
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def figure_crossover_regime(
    regime_doc: dict[str, Any],
    dest: Path,
    *,
    scenario: str = "baseline",
    figsize: tuple[float, float] | None = None,
) -> None:
    """Which storage family wins each P under df_max (measured_eda census)."""
    scenarios = regime_doc.get("scenarios") or {}
    rows = scenarios.get(scenario) or []
    default_fig = figsize or (6.5, 3.5)
    if not rows:
        fig, ax = plt.subplots(figsize=default_fig)
        _stamp(ax, "Crossover regime (pending data)", pending=True, measured=False)
        fig.tight_layout()
        fig.savefig(dest, dpi=150)
        plt.close(fig)
        return

    ps = [int(r["read_parallelism_p"]) for r in rows]
    winners = [str(r.get("winner") or "none") for r in rows]
    styles = sorted(set(winners) - {"none"})
    style_to_y = {s: i for i, s in enumerate(styles)}
    ys = [style_to_y.get(w, -1) for w in winners]

    fig, ax = plt.subplots(figsize=figsize or (6.8, 3.8))
    ax.step(ps, ys, where="mid", linewidth=2.0, color="#1d3557")
    for p, y, w in zip(ps, ys, winners):
        if y >= 0:
            ax.scatter([p], [y], s=55, zorder=3)
            ax.annotate(w, (p, y), textcoords="offset points", xytext=(4, 6), fontsize=7)

    ax.set_yticks(list(style_to_y.values()))
    ax.set_yticklabels(list(style_to_y.keys()), fontsize=8)
    ax.set_xlabel("Read parallelism P")
    ax.set_ylabel("Winner (min device fraction)")
    ax.set_xscale("log", base=2)
    ax.set_xticks(ps)
    ax.set_xticklabels([f"P{p}" for p in ps])
    ax.grid(True, axis="x", linestyle=":", alpha=0.4)
    note = regime_doc.get("reservation_note", "")
    if scenario != "baseline":
        ax.text(
            0.02,
            0.02,
            f"scenario={scenario} (modeled budget)",
            transform=ax.transAxes,
            fontsize=7,
            va="bottom",
            color="#6c757d",
        )
    _stamp(
        ax,
        "Crossover regime (Track C)",
        pending=False,
        measured=True,
    )
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


FIG1 = "track_c_fig1_matched_datapath.png"
FIG_CONTRACT = "track_c_experimental_contract.png"
FIG_LUTRAM_LANE = "track_c_lutram_lane_map.png"
FIG2 = "track_c_fig2_resource_frontiers.png"
FIG3 = "track_c_fig3_paired_seed_timing.png"
FIG4 = "track_c_fig4_prediction_errors.png"

FIG4_COHORT_COLORS: dict[str, str] = {
    "T2 width holdout": "#457b9d",
    "T16 size holdout": "#e9c46a",
    "T32 freeze gate": "#e76f51",
}


def _seed7(receipts: Sequence[dict[str, Any]]) -> list[dict[str, Any]]:
    out: list[dict[str, Any]] = []
    for rec in receipts:
        seed = int((rec.get("seed") or {}).get("implementation") or 0)
        if seed in (0, 7):
            out.append(rec)
    return out


def figure_matched_datapath(dest: Path) -> None:
    """Fig.~1: architectural schematic (not measured)."""
    from matplotlib.patches import FancyArrowPatch, FancyBboxPatch

    fig, ax = plt.subplots(figsize=(6.8, 2.8))
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 3)
    ax.axis("off")

    def box(x: float, y: float, w: float, h: float, text: str, fc: str) -> None:
        patch = FancyBboxPatch(
            (x, y),
            w,
            h,
            boxstyle="round,pad=0.03",
            linewidth=1.2,
            edgecolor="#333333",
            facecolor=fc,
        )
        ax.add_patch(patch)
        ax.text(x + w / 2, y + h / 2, text, ha="center", va="center", fontsize=8)

    box(0.2, 0.9, 2.2, 1.2, "Immutable weight\nrealization\n(INIT/LOGIC/LUTRAM/BRAM)", "#e9ecef")
    box(3.0, 0.9, 2.0, 1.2, "weight_unit_p\n(streaming read)", "#d8f3dc")
    box(5.6, 0.9, 1.8, 1.2, "ternary_mac_p", "#b7e4c7")
    box(7.8, 0.9, 1.8, 1.2, "OOC 100 MHz\nclock cohort", "#f8f9fa")

    for x0, x1 in ((2.4, 3.0), (5.0, 5.6), (7.4, 7.8)):
        ax.add_patch(
            FancyArrowPatch(
                (x0, 1.5),
                (x1, 1.5),
                arrowstyle="-|>",
                mutation_scale=12,
                linewidth=1.2,
                color="#495057",
            )
        )
    ax.text(
        0.02,
        0.98,
        "architectural schematic (not measured)",
        transform=ax.transAxes,
        fontsize=8,
        va="top",
        ha="left",
        color="#6c757d",
    )
    ax.set_title("Matched storage-plus-MAC OOC envelope", fontsize=11)
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def figure_experimental_contract(dest: Path) -> None:
    """Pins, receipts, and attestation flow (descriptive schematic; not measured)."""
    from matplotlib.patches import FancyArrowPatch, FancyBboxPatch

    fig, ax = plt.subplots(figsize=(6.8, 2.4))
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 2.6)
    ax.axis("off")

    def box(x: float, y: float, w: float, h: float, text: str, fc: str) -> None:
        patch = FancyBboxPatch(
            (x, y), w, h, boxstyle="round,pad=0.02", linewidth=1.0, edgecolor="#333", facecolor=fc
        )
        ax.add_patch(patch)
        ax.text(x + w / 2, y + h / 2, text, ha="center", va="center", fontsize=7)

    box(0.1, 1.0, 1.5, 0.9, "Checkpoint\ndigest", "#fff3cd")
    box(1.8, 1.0, 1.4, 0.9, "emit_cell\n(OP layout)", "#e9ecef")
    box(3.4, 1.0, 1.5, 0.9, "Yosys 0.72\n+ xc7a200t", "#d8f3dc")
    box(5.1, 1.0, 1.5, 0.9, "nextpnr\nplace+route", "#b7e4c7")
    box(6.8, 1.0, 1.6, 0.9, "Receipt v2\n(BEL, fmax)", "#cfe2ff")
    box(8.6, 1.0, 1.2, 0.9, "Attest.\ngates", "#f8d7da")
    for x0, x1 in ((1.6, 1.8), (3.2, 3.4), (4.9, 5.1), (6.6, 6.8), (8.4, 8.6)):
        ax.add_patch(
            FancyArrowPatch((x0, 1.45), (x1, 1.45), arrowstyle="-|>", mutation_scale=10, linewidth=1.0)
        )
    ax.text(0.5, 0.25, "openXC7 Nix pin; chipdb SHA in manifest", fontsize=7, color="#495057")
    ax.text(0.5, 0.05, "measured_eda labels: nextpnr_timed fmax; routed_physical_bels", fontsize=7, color="#2d6a4f")
    ax.set_title("Experimental contract: pinned toolchain and receipt attestation", fontsize=10)
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def figure_lutram_lane_map(dest: Path) -> None:
    """Logical OP coefficient lane to physical INIT (descriptive; matches decoder contract)."""
    from matplotlib.patches import FancyArrowPatch, FancyBboxPatch

    fig, ax = plt.subplots(figsize=(6.5, 2.6))
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 3)
    ax.axis("off")

    def box(x, y, w, h, text, fc="#e9ecef"):
        ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.02", edgecolor="#333", facecolor=fc))
        ax.text(x + w / 2, y + h / 2, text, ha="center", va="center", fontsize=7)

    box(0.2, 1.1, 2.0, 1.0, "Logical word $w$\n(trit lanes in OP layout)", "#fff3cd")
    box(3.0, 1.5, 2.2, 0.7, r"bank idx $= \mathrm{group}\!\times\!32 + \mathrm{bit}$", "#d8f3dc")
    box(3.0, 0.5, 2.2, 0.7, r"addr bit $255 - a$", "#d8f3dc")
    box(6.0, 0.9, 3.0, 1.4, "Fixed BEL site\nSLICE_LUTX INIT\n(RAM256X1S)", "#cfe2ff")
    ax.add_patch(FancyArrowPatch((2.2, 1.6), (3.0, 1.85), arrowstyle="-|>", mutation_scale=10))
    ax.add_patch(FancyArrowPatch((2.2, 1.4), (3.0, 0.85), arrowstyle="-|>", mutation_scale=10))
    ax.add_patch(FancyArrowPatch((5.2, 1.6), (6.0, 1.6), arrowstyle="-|>", mutation_scale=10))
    ax.text(0.2, 0.15, "Template maps coeff. sites; patch updates INIT only (measured_eda decode)", fontsize=7, color="#2d6a4f")
    ax.set_title("LUTRAM: logical lanes to physical INIT fields", fontsize=10)
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def _pareto_points(
    receipts: Sequence[dict[str, Any]],
    *,
    image_id: str | None = None,
) -> dict[str, list[tuple[float, float, int]]]:
    label_map = {style: label for label, style in TRACK_C_STORAGE_ARMS if style != "free"}
    pts: dict[str, list[tuple[float, float, int]]] = {lab: [] for lab in label_map.values()}
    for rec in receipts:
        if image_id is not None and str(rec.get("image_id") or "") != image_id:
            continue
        style = str(rec.get("storage_style") or "").lower()
        if style == "free":
            continue
        label = label_map.get(style, style)
        bel = (rec.get("resources") or {}).get("routed_physical_bels") or {}
        lut = bel.get("slice_lutx") or (rec.get("resources") or {}).get("slice_lutx")
        fmax = (rec.get("resources") or {}).get("routed_fmax_mhz")
        if lut is None or fmax is None:
            continue
        p = int(rec.get("read_parallelism_p") or 0)
        pts.setdefault(label, []).append((float(lut), float(fmax), p))
    return pts


def figure_multi_image_frontiers(
    panels: Sequence[tuple[str, Sequence[dict[str, Any]]]],
    dest: Path,
    *,
    regime_doc: dict[str, Any] | None = None,
) -> None:
    """Fig.~2: LUT vs nextpnr-timed fmax per image (seed~7 snapshots)."""
    n = len(panels)
    fig, axes = plt.subplots(1, n, figsize=(3.6 * n, 3.8), sharey=True)
    if n == 1:
        axes = [axes]
    winner_by_p: dict[int, str] = {}
    if regime_doc:
        for row in regime_doc.get("scenarios", {}).get("baseline") or []:
            winner_by_p[int(row["read_parallelism_p"])] = str(row.get("winner") or "")

    colors = plt.cm.tab10.colors  # type: ignore[attr-defined]
    for ax, (title, recs) in zip(axes, panels):
        panel_image = title.split()[0] if title else None
        if panel_image not in ("T2", "T16", "T32"):
            panel_image = None
        fam_pts = _pareto_points(recs, image_id=panel_image)
        for i, (fam, triples) in enumerate(sorted(fam_pts.items())):
            xs = [t[0] for t in triples]
            ys = [t[1] for t in triples]
            ax.scatter(xs, ys, s=36, label=fam, color=colors[i % len(colors)], alpha=0.85)
            for lut, fmax, p in triples:
                ax.annotate(f"P{p}", (lut, fmax), fontsize=6, alpha=0.75, xytext=(2, 2), textcoords="offset points")
        if title.startswith("T2") and winner_by_p:
            bram_pts = fam_pts.get("BRAM") or []
            for lut, fmax, p in bram_pts:
                ax.annotate(
                    "DF$_{\\max}$ min",
                    (lut, fmax),
                    fontsize=6,
                    color="#1d3557",
                    xytext=(6, -8),
                    textcoords="offset points",
                )
                break
        ax.axhline(100.0, color="gray", linestyle=":", linewidth=0.7)
        ax.set_title(title, fontsize=9)
        ax.set_xlabel(r"Routed SLICE\_LUTX (measured\_eda)")
        if ax is axes[0]:
            ax.set_ylabel(r"nextpnr-timed $f_{\max}$ (MHz)")
        ax.legend(loc="best", fontsize=6)
    fig.suptitle("Resource--timing frontiers (implementation seed 7)", fontsize=10)
    fig.text(
        0.02,
        0.02,
        "measured_eda; not board-measured",
        fontsize=7,
        color="#2d6a4f",
    )
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def figure_paired_seed_timing(
    paired_doc: dict[str, Any] | None,
    pilot7_rep: Sequence[dict[str, Any]] | None,
    dest: Path,
) -> None:
    """Fig.~3: matched BRAM vs LUTRAM pairs + three-seed spread at PILOT7 P=8."""
    fig, axes = plt.subplots(1, 2, figsize=(7.2, 3.4))

    ax = axes[0]
    if paired_doc and paired_doc.get("per_seed"):
        seeds = []
        bram = []
        lutram = []
        for row in paired_doc["per_seed"]:
            seeds.append(int(row["seed"]))
            bram.append(float(row["fmax_mhz_bram"]))
            lutram.append(float(row["fmax_mhz_lutram"]))
        order = sorted(range(len(seeds)), key=lambda i: seeds[i])
        seeds = [seeds[i] for i in order]
        bram = [bram[i] for i in order]
        lutram = [lutram[i] for i in order]
        xs = list(range(len(seeds)))
        ax.plot(xs, bram, "o-", label="BRAM", color="#457b9d")
        ax.plot(xs, lutram, "s-", label="LUTRAM", color="#e76f51")
        for i, (b, l) in enumerate(zip(bram, lutram)):
            ax.plot([i, i], [b, l], color="#adb5bd", linewidth=1.0, zorder=0)
        ax.set_xticks(xs)
        ax.set_xticklabels([str(s) for s in seeds], fontsize=7, rotation=45)
        summ = paired_doc.get("summary") or {}
        ax.set_title(
            f"PILOT7 P=8 paired (n={paired_doc.get('n_pairs', len(seeds))}); "
            f"median Δ={summ.get('median_delta_mhz_lutram_minus_bram', 0):+.2f} MHz",
            fontsize=8,
        )
    else:
        ax.text(0.5, 0.5, "paired replication JSON pending", ha="center", va="center")
    ax.set_ylabel("nextpnr-timed $f_{\\max}$ (MHz)")
    ax.legend(fontsize=7)

    ax2 = axes[1]
    if pilot7_rep:
        from eval.track_c.seed_variance import REPLICATION_SEEDS, aggregate_seed_fmax

        pilot7_three_seed = [
            r
            for r in pilot7_rep
            if int((r.get("seed") or {}).get("implementation") or 0) in REPLICATION_SEEDS
        ]
        summary = aggregate_seed_fmax(pilot7_three_seed)
        rows = [r for r in summary.get("rows") or [] if r["read_parallelism_p"] == 8]
        rows = [r for r in rows if r["storage_style"] in ("bram", "dist")]
        labels = [r["storage_label"] for r in rows]
        means = [r["fmax_mhz_mean"] for r in rows]
        mins = [r["fmax_mhz_min"] for r in rows]
        maxs = [r["fmax_mhz_max"] for r in rows]
        xs = list(range(len(labels)))
        ax2.bar(xs, means, color="#4c78a8", alpha=0.85)
        for i, (lo, hi) in enumerate(zip(mins, maxs)):
            ax2.vlines(i, lo, hi, colors="#333333", linewidth=2)
        ax2.set_xticks(xs)
        ax2.set_xticklabels(labels, fontsize=8)
        ax2.set_title("PILOT7 P=8 seeds 7/13/29 spread", fontsize=8)
    ax2.set_ylabel("nextpnr-timed $f_{\\max}$ (MHz)")
    fig.suptitle("Implementation-seed timing variability (measured_eda)", fontsize=10)
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def figure_prediction_errors(
    cohort_reports: Sequence[tuple[str, dict[str, Any] | None]],
    dest: Path,
) -> None:
    """Fig.~4: blind $f_{\\max}$ MAE by storage family across holdout cohorts."""
    fig, ax = plt.subplots(figsize=(6.8, 3.8))
    styles_order = [s for _l, s in TRACK_C_STORAGE_ARMS if s != "free"]
    style_labels = {s: _l for _l, s in TRACK_C_STORAGE_ARMS}
    width = 0.22
    cohorts = [name for name, rep in cohort_reports if rep and rep.get("by_storage_family")]
    if not cohorts:
        ax.text(0.5, 0.5, "blind reports pending", ha="center", va="center")
        fig.savefig(dest, dpi=150)
        plt.close(fig)
        return

    x_base = list(range(len(styles_order)))
    plotted_vals: list[float] = []
    missing_marks: list[tuple[float, float, str]] = []
    cohort_index = {name: i for i, name in enumerate(cohorts)}
    for cohort_name, rep in cohort_reports:
        if not rep:
            continue
        j = cohort_index[cohort_name]
        color = FIG4_COHORT_COLORS.get(cohort_name, f"C{j}")
        fam = rep.get("by_storage_family") or {}
        offset = (j - (len(cohorts) - 1) / 2) * width
        for style_idx, style in enumerate(styles_order):
            entry = fam.get(style) or {}
            v = entry.get("routed_fmax_mhz_mae")
            x = style_idx + offset
            if v is None:
                missing_marks.append((x, offset, cohort_name))
                continue
            plotted_vals.append(float(v))
            ax.bar(
                x,
                float(v),
                width=width * 0.9,
                color=color,
                label=cohort_name if style_idx == 0 else None,
                alpha=0.85,
            )
    y_floor = min(plotted_vals) * 0.9 if plotted_vals else 0.0
    for x, _offset, cohort_name in missing_marks:
        color = FIG4_COHORT_COLORS.get(cohort_name, "#dee2e6")
        ax.bar(
            x,
            max(y_floor, 0.1),
            width=width * 0.9,
            color=color,
            edgecolor="#6c757d",
            hatch="///",
            alpha=0.35,
        )
        ax.text(x, max(y_floor, 0.1) * 1.05, "n/a", ha="center", va="bottom", fontsize=7, color="#6c757d")

    ax.set_xticks(x_base)
    ax.set_xticklabels([style_labels.get(s, s) for s in styles_order], rotation=30, ha="right", fontsize=8)
    ax.set_ylabel(r"Blind $f_{\max}$ MAE (MHz)")
    ax.set_title("Ridge prediction error by family (projected vs measured_eda obs.)", fontsize=9)
    ax.legend(fontsize=7)
    ax.text(
        0.02,
        0.98,
        "projected model; observed nextpnr-timed",
        transform=ax.transAxes,
        fontsize=7,
        va="top",
        color="#6c757d",
    )
    fig.tight_layout()
    fig.savefig(dest, dpi=150)
    plt.close(fig)


def render_consolidated_publication_bundle(
    calibration_receipts: Sequence[dict[str, Any]],
    policy_receipts: Sequence[dict[str, Any]],
    *,
    out_dir: Path | None = None,
    regime_doc: dict[str, Any] | None = None,
    t16_holdout: Sequence[dict[str, Any]] | None = None,
    t32_sealed: Sequence[dict[str, Any]] | None = None,
    pilot7_replication: Sequence[dict[str, Any]] | None = None,
    blind_report: dict[str, Any] | None = None,
    t16_blind_report: dict[str, Any] | None = None,
    t32_blind_report: dict[str, Any] | None = None,
    paired_replication_json: Path | None = None,
) -> list[Path]:
    out = out_dir or DEFAULT_PUB_DIR
    out.mkdir(parents=True, exist_ok=True)
    paths = [
        out / FIG1,
        out / FIG_CONTRACT,
        out / FIG_LUTRAM_LANE,
        out / FIG2,
        out / FIG3,
        out / FIG4,
    ]
    figure_matched_datapath(paths[0])
    figure_experimental_contract(paths[1])
    figure_lutram_lane_map(paths[2])

    pool = policy_receipts or calibration_receipts
    t2_s7 = _seed7([r for r in pool if str(r.get("image_id")) == "T2"])
    panels: list[tuple[str, Sequence[dict[str, Any]]]] = []
    if t2_s7:
        panels.append(("T2 $b_0k$ (seed 7)", t2_s7))
    if t16_holdout:
        panels.append(("T16 $b_0q$ holdout (seed 7)", _seed7(t16_holdout)))
    if t32_sealed:
        panels.append(("T32 $b_1$ gate (seed 7)", _seed7(t32_sealed)))
    if panels:
        figure_multi_image_frontiers(panels, paths[3], regime_doc=regime_doc)
    else:
        figure_lut_resources(_load_fixture(), paths[3], pending=True, measured=False)

    paired_doc: dict[str, Any] | None = None
    json_path = paired_replication_json or (ROOT / "results" / "pilot7_p8_bram_lutram_paired.json")
    if json_path.is_file():
        paired_doc = json.loads(json_path.read_text())
    figure_paired_seed_timing(paired_doc, pilot7_replication, paths[4])

    cohort_reports = [
        ("T2 width holdout", blind_report),
        ("T16 size holdout", t16_blind_report),
        ("T32 freeze gate", t32_blind_report),
    ]
    figure_prediction_errors(cohort_reports, paths[5])

    status_path = out / "figure_status.json"
    status_path.write_text(
        json.dumps(
            {
                "layout": "codex_review_four_figure_bundle",
                "figure_files": [p.name for p in paths],
                "pending_calibration": not calibration_receipts,
                "calibration_receipt_count": len(calibration_receipts),
                "fmax_label": "nextpnr_timed",
                "data_label": "measured_eda",
                "paired_replication": str(json_path) if json_path.is_file() else None,
            },
            indent=2,
        )
        + "\n"
    )
    return paths + [status_path]


def render_publication_bundle(
    calibration_receipts: Sequence[dict[str, Any]],
    policy_receipts: Sequence[dict[str, Any]],
    *,
    out_dir: Path | None = None,
    regime_doc: dict[str, Any] | None = None,
    **kwargs: Any,
) -> list[Path]:
    """Four consolidated FCCM panels plus legacy paths still cited in main.tex."""
    out = out_dir or DEFAULT_PUB_DIR
    out.mkdir(parents=True, exist_ok=True)
    paths = list(
        render_consolidated_publication_bundle(
            calibration_receipts,
            policy_receipts,
            out_dir=out,
            regime_doc=regime_doc,
            **kwargs,
        )
    )
    plot_receipts = calibration_receipts or policy_receipts
    series = _series_from_receipts(plot_receipts)
    pending = not calibration_receipts
    measured = bool(calibration_receipts and series)
    data = series if measured else _load_fixture()
    legacy_paths = [
        out / "track_c_lut_vs_p.png",
        out / "track_c_fmax_vs_p.png",
        out / "track_c_pareto.png",
    ]
    legacy_fig = (6.5, 2.65)
    figure_lut_resources(
        data, legacy_paths[0], pending=pending, measured=measured, figsize=legacy_fig
    )
    figure_fmax(data, legacy_paths[1], pending=pending, measured=measured)
    figure_pareto(data, legacy_paths[2], pending=pending, measured=measured)
    paths.extend(legacy_paths)
    crossover_path = out / "track_c_crossover_regime.png"
    if regime_doc:
        figure_crossover_regime(
            regime_doc,
            crossover_path,
            scenario="baseline",
            figsize=legacy_fig,
        )
        paths.append(crossover_path)
    return paths


def main() -> None:
    paths = render_all()
    for p in paths:
        print(p)


if __name__ == "__main__":
    main()