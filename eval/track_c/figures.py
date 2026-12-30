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
) -> None:
    p_vals = data["p_values"]
    fig, ax = plt.subplots(figsize=(6.5, 4.0))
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
) -> None:
    """Which storage family wins each P under df_max (measured_eda census)."""
    scenarios = regime_doc.get("scenarios") or {}
    rows = scenarios.get(scenario) or []
    if not rows:
        fig, ax = plt.subplots(figsize=(6.5, 3.5))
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

    fig, ax = plt.subplots(figsize=(6.8, 3.8))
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


def render_publication_bundle(
    calibration_receipts: Sequence[dict[str, Any]],
    policy_receipts: Sequence[dict[str, Any]],
    *,
    out_dir: Path | None = None,
    regime_doc: dict[str, Any] | None = None,
) -> list[Path]:
    plot_receipts = calibration_receipts or policy_receipts
    series = _series_from_receipts(plot_receipts)
    pending = not calibration_receipts
    measured = bool(calibration_receipts and series)
    data = series if measured else _load_fixture()
    out = out_dir or DEFAULT_PUB_DIR
    out.mkdir(parents=True, exist_ok=True)
    paths = [
        out / "track_c_lut_vs_p.png",
        out / "track_c_fmax_vs_p.png",
        out / "track_c_pareto.png",
    ]
    figure_lut_resources(data, paths[0], pending=pending, measured=measured)
    figure_fmax(data, paths[1], pending=pending, measured=measured)
    figure_pareto(data, paths[2], pending=pending, measured=measured)
    crossover_path = out / "track_c_crossover_regime.png"
    if regime_doc:
        figure_crossover_regime(regime_doc, crossover_path, scenario="baseline")
        paths.append(crossover_path)
    status_path = out / "figure_status.json"
    status_path.write_text(
        json.dumps(
            {
                "pending_calibration": pending,
                "calibration_receipt_count": len(calibration_receipts),
                "plotted_receipt_count": len(policy_receipts or calibration_receipts),
                "data_label": "measured_eda" if measured else "projected_fixture",
                "fmax_label": "nextpnr_timed" if measured else None,
            },
            indent=2,
        )
        + "\n"
    )
    return paths + [status_path]


def main() -> None:
    paths = render_all()
    for p in paths:
        print(p)


if __name__ == "__main__":
    main()