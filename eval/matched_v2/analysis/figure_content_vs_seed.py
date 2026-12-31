#!/usr/bin/env python3
"""Figure candidate: per-family content (T16 vs PR16) vs seed fmax spread."""

from __future__ import annotations

from pathlib import Path
from typing import Any

import matplotlib.pyplot as plt
import numpy as np

CB = ("#648fff", "#785ef0", "#dc267f", "#fe6100", "#ffb000")
IEEE_COL_WIDTH_IN = 3.5
FIG_HEIGHT_IN = 3.8

FAMILY_LABELS = {
    "bram": "BRAM",
    "lutram": "LUTRAM",
    "init_p": "INIT-P",
    "init_s": "INIT-S",
    "logic_inferred": "LOGIC",
}


def render_content_vs_seed_figure(
    decomposition: dict[str, Any],
    *,
    historical_confound: dict[str, Any] | None,
    dest: Path,
) -> dict[str, Any]:
    families = [f for f in ("bram", "lutram", "init_p", "init_s", "logic", "logic_inferred") if f in decomposition["per_family"]]
    if not families:
        raise ValueError("no per_family rows in decomposition")

    content_max = []
    seed_max = []
    for fam in families:
        block = decomposition["per_family"][fam]
        crows = block.get("coefficient_change_same_seed") or []
        content_max.append(max((abs(r["delta_routed_fmax_mhz"]) for r in crows), default=0.0))
        spreads = []
        for s in block.get("seed_change_same_image") or []:
            sp = (s.get("fmax") or {}).get("spread_mhz")
            if sp is not None:
                spreads.append(sp)
        seed_max.append(max(spreads) if spreads else 0.0)

    x = np.arange(len(families))
    w = 0.35
    fig, ax = plt.subplots(figsize=(IEEE_COL_WIDTH_IN, FIG_HEIGHT_IN))
    ax.bar(x - w / 2, content_max, width=w, color=CB[0], label="|Δfmax| T16 vs PR16 (same seed)")
    ax.bar(x + w / 2, seed_max, width=w, color=CB[4], label="fmax spread across seeds 7/13/29")
    ax.set_xticks(x)
    ax.set_xticklabels([FAMILY_LABELS.get(f, f) for f in families], fontsize=8)
    ax.set_ylabel("MHz (nextpnr-timed)")
    ax.set_title("(a) Content vs implementation-seed effect by family (P8, 100T pre-accept)")
    ax.legend(fontsize=6, loc="upper left")

    note = decomposition.get("rtl_note", "")
    series = decomposition.get("series", "matched_v2_corrected_preacceptance")
    hist = ""
    if historical_confound and historical_confound.get("summary", {}).get("non_logic_same_seed_fmax_all_zero"):
        hist = "200T historical: non-LOGIC cross-image Δfmax=0 at matched seeds; seed swing dominates. "
    fig.text(
        0.02,
        0.01,
        f"{hist}Series={series}. {note}",
        fontsize=5.5,
        color="#444444",
        wrap=True,
    )
    fig.tight_layout(rect=(0, 0.06, 1, 1))
    dest.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(dest, format="pdf", bbox_inches="tight")
    png = dest.with_suffix(".png")
    fig.savefig(png, dpi=200, bbox_inches="tight")
    plt.close(fig)
    return {"pdf": str(dest), "png": str(png), "evidence_label": "nextpnr_timed measured_eda"}