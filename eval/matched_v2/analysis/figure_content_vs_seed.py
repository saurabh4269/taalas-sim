#!/usr/bin/env python3
"""Figure: |Δfmax| and BEL/PIP Jaccard (cross-image vs cross-seed) by family."""

from __future__ import annotations

from pathlib import Path
from typing import Any

import matplotlib.pyplot as plt
import numpy as np

CB = ("#648fff", "#785ef0", "#dc267f", "#fe6100", "#ffb000")
IEEE_COL_WIDTH_IN = 3.5
FIG_HEIGHT_IN = 5.2

FAMILY_LABELS = {
    "bram": "BRAM",
    "lutram": "LUTRAM",
    "init_p": "INIT-P",
    "init_s": "INIT-S",
    "logic": "LOGIC",
    "logic_inferred": "LOGIC",
}


def render_content_vs_seed_figure(
    decomposition: dict[str, Any],
    *,
    historical_confound: dict[str, Any] | None,
    jaccard_panel: dict[str, Any] | None,
    dest: Path,
) -> dict[str, Any]:
    per_fam = decomposition.get("per_family") or {}
    jfam = (jaccard_panel or decomposition.get("jaccard_panel") or {}).get("per_family") or {}
    families = [
        f
        for f in ("bram", "lutram", "init_p", "init_s", "logic", "logic_inferred")
        if f in per_fam or f in jfam
    ]
    if not families:
        raise ValueError("no per_family rows in decomposition")

    content_max = []
    seed_max = []
    bel_ximg, pip_ximg, bel_xseed, pip_xseed = [], [], [], []
    for fam in families:
        block = per_fam.get(fam) or {}
        crows = block.get("coefficient_change_same_seed") or []
        content_max.append(max((abs(r["delta_routed_fmax_mhz"]) for r in crows), default=0.0))
        spreads = []
        for s in block.get("seed_change_same_image") or []:
            sp = (s.get("fmax") or {}).get("spread_mhz")
            if sp is not None:
                spreads.append(sp)
        seed_max.append(max(spreads) if spreads else 0.0)

        jkey = fam if fam in jfam else "logic" if fam == "logic_inferred" else fam
        jb = jfam.get(jkey) or {}
        xi = jb.get("cross_image_same_seed") or {}
        xs = jb.get("cross_seed_same_image") or {}
        bel_ximg.append(float(xi.get("bel_binding_jaccard") or 0.0))
        pip_ximg.append(float(xi.get("pip_set_jaccard") or 0.0))
        bel_xseed.append(float(xs.get("bel_fingerprint_min_pairwise_jaccard_p8") or 0.0))
        pip_xseed.append(float(xs.get("pip_or_lut_occupancy_jaccard_min_pr16_p16_200t") or 0.0))

    x = np.arange(len(families))
    fig, (ax0, ax1) = plt.subplots(
        2,
        1,
        figsize=(IEEE_COL_WIDTH_IN, FIG_HEIGHT_IN),
        gridspec_kw={"height_ratios": [1.1, 1.0], "hspace": 0.45},
    )
    w = 0.35
    ax0.bar(x - w / 2, content_max, width=w, color=CB[0], label="|Δfmax| T16 vs PR16 (same seed)")
    ax0.bar(x + w / 2, seed_max, width=w, color=CB[4], label="fmax spread seeds 7/13/29")
    ax0.set_xticks(x)
    ax0.set_xticklabels([FAMILY_LABELS.get(f, f) for f in families], fontsize=8)
    ax0.set_ylabel("MHz")
    ax0.set_title("(a) Timing: content vs seed (P8, 100T pre-accept)")
    ax0.legend(fontsize=6, loc="upper left")

    w4 = 0.18
    ax1.bar(x - 1.5 * w4, bel_ximg, width=w4, color=CB[0], label="BEL Jaccard T16↔PR16 (s7)")
    ax1.bar(x - 0.5 * w4, pip_ximg, width=w4, color=CB[1], label="PIP Jaccard T16↔PR16 (s7)")
    ax1.bar(x + 0.5 * w4, bel_xseed, width=w4, color=CB[3], label="BEL min pairwise (P8 seeds)")
    ax1.bar(
        x + 1.5 * w4,
        pip_xseed,
        width=w4,
        color=CB[4],
        label="PIP/occ. min Jaccard (PR16 P16 200T)",
    )
    ax1.set_ylim(0, 1.05)
    ax1.set_xticks(x)
    ax1.set_xticklabels([FAMILY_LABELS.get(f, f) for f in families], fontsize=8)
    ax1.set_ylabel("Jaccard")
    ax1.set_title("(b) Placement/routing (PR #141 adjudication vs seed sensitivity)")
    ax1.legend(fontsize=5, loc="lower left", ncol=2)

    note = decomposition.get("rtl_note", "")
    series = decomposition.get("series", "matched_v2_corrected_preacceptance")
    hist = ""
    if historical_confound and historical_confound.get("summary", {}).get("non_logic_same_seed_fmax_all_zero"):
        hist = "200T historical: matched-seed Δfmax=0 non-LOGIC. "
    ident = (jaccard_panel or {}).get("placement_routing_identity") or {}
    fig.text(
        0.02,
        0.01,
        f"{hist}Panel (b) cross-image: P16 s7 FASM adjudication (100T/200T). Cross-seed PIP proxy: LUT occupancy "
        f"seed sweep until fixed-RTL shadow. {ident.get('extend_when', '')} Series={series}. {note}",
        fontsize=5.2,
        color="#444444",
        wrap=True,
    )
    fig.subplots_adjust(top=0.94, bottom=0.12, hspace=0.45)
    dest.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(dest, format="pdf", bbox_inches="tight")
    png = dest.with_suffix(".png")
    fig.savefig(png, dpi=200, bbox_inches="tight")
    plt.close(fig)
    return {"pdf": str(dest), "png": str(png), "evidence_label": "nextpnr_timed measured_eda fasm_adjudication"}