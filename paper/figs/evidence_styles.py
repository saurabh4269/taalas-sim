"""Marker styles so projected/model points cannot look like measured."""

from __future__ import annotations

# Matplotlib: (marker, fillstyle, linestyle, zorder)
EVIDENCE_STYLE = {
    "measured": ("o", "full", "-", 5),
    "measured_resume": ("o", "full", "-", 5),
    "simulated": ("s", "full", "--", 4),
    "estimated": ("^", "none", ":", 3),
    "projected": ("D", "none", "-.", 2),
    "published": ("v", "none", ":", 2),
    "press": ("x", "none", ":", 1),
    "descriptive": ("+", "full", "--", 3),
}

EVIDENCE_COLOR = {
    "measured": "#000000",
    "measured_resume": "#333333",
    "simulated": "#4c78a8",
    "estimated": "#e07a5f",
    "projected": "#59a14f",
    "published": "#8d6a9f",
    "press": "#888888",
    "descriptive": "#666666",
}

STYLE_LUT = "lut_init"
STYLE_BRAM = "bram"

STYLE_SHORT = {
    "lut": "lut_init",
    "lut_init": "lut_init",
    "dist": "distributed_rom",
    "bram": "bram",
    "const": "constant_folded",
}


def apply_scatter(ax, xs, ys, label_key: str, **kwargs):
    import matplotlib.pyplot as plt

    marker, fill, ls, z = EVIDENCE_STYLE.get(label_key, EVIDENCE_STYLE["estimated"])
    color = EVIDENCE_COLOR.get(label_key, "#444444")
    return ax.scatter(
        xs,
        ys,
        marker=marker,
        facecolors=color if fill == "full" else "none",
        edgecolors=color,
        linewidths=1.0,
        zorder=z,
        label=f"{label_key}",
        **kwargs,
    )