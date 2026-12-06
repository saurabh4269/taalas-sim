"""Write training-curve figures for the paper."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CURVES = ROOT / "results" / "training_curves.json"
FIG_DIR = ROOT / "paper" / "figs"


def main() -> None:
    if not CURVES.is_file():
        print(f"missing {CURVES}", file=sys.stderr)
        raise SystemExit(1)
    try:
        import matplotlib

        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
    except ImportError:
        print("matplotlib not installed; skip plots", file=sys.stderr)
        return

    data = json.loads(CURVES.read_text())
    FIG_DIR.mkdir(parents=True, exist_ok=True)

    def series(key: str, field: str) -> tuple[list[int], list[float]]:
        pts = data[key]["val_points"]
        return [p["step"] for p in pts], [p[field] for p in pts]

    fig, ax = plt.subplots(figsize=(6, 3.5))
    for name, label in (("fp", "FP baseline"), ("ternary", "BitNet b1.58")):
        xs, ys = series(name, "val_loss")
        ax.plot(xs, ys, label=label)
    ax.set_xlabel("Training step")
    ax.set_ylabel("Validation cross-entropy")
    ax.legend()
    ax.grid(True, alpha=0.3)
    fig.tight_layout()
    fig.savefig(FIG_DIR / "val_loss.pdf")
    fig.savefig(FIG_DIR / "val_loss.png", dpi=150)
    plt.close(fig)

    fig, ax = plt.subplots(figsize=(6, 3.5))
    for name, label in (("fp", "FP baseline"), ("ternary", "BitNet b1.58")):
        xs, ys = series(name, "perplexity")
        ax.plot(xs, ys, label=label)
    ax.set_xlabel("Training step")
    ax.set_ylabel("Validation perplexity")
    ax.legend()
    ax.grid(True, alpha=0.3)
    fig.tight_layout()
    fig.savefig(FIG_DIR / "val_perplexity.pdf")
    fig.savefig(FIG_DIR / "val_perplexity.png", dpi=150)
    plt.close(fig)
    print(f"wrote figures under {FIG_DIR}")


if __name__ == "__main__":
    main()