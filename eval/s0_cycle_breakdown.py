#!/usr/bin/env python3
"""S0 §6.11 cycle-category breakdown for 17+32 benchmark (projected where noted).

OP issue and drain counts are **simulated** from proj_op_engine scheduling rules.
Quantize/dequantize/attention remain serial chip_core phases (**projected** from
historical single-width behavior until instrumented counters land).
"""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "results" / "s0_cycle_breakdown.json"

# 28 projections per token: 4x(4*128*128 + 2*128*256 + 1*256*128) = 655360 weights
PROJ_WEIGHTS = [
    ("128x128", 128, 128, 4 * 4),
    ("128x256", 128, 256, 4 * 2),
    ("256x128", 256, 128, 4 * 1),
]


def op_issue_cycles(n_in: int, n_out: int, p: int) -> int:
    groups = n_out // p
    per_row = 1 if p == 1 else 2
    return groups * n_in * per_row


def op_drain_cycles(n_out: int, p: int) -> int:
    return n_out // p


def main() -> None:
    rows = []
    for shape, n_in, n_out, count in PROJ_WEIGHTS:
        for p in (1, 8, 16, 32):
            issue = op_issue_cycles(n_in, n_out, p) * count
            drain = op_drain_cycles(n_out, p) * count
            rows.append(
                {
                    "shape": shape,
                    "p": p,
                    "projection_multiply_issue_cycles": {
                        "value": issue,
                        "evidence": "simulated",
                        "note": "proj_op_engine scheduling model",
                    },
                    "projection_group_drain_cycles": {
                        "value": drain,
                        "evidence": "simulated",
                    },
                    "parallelizable_issue_fraction": {
                        "value": issue / (issue + drain) if issue + drain else 0,
                        "evidence": "projected",
                    },
                }
            )
    doc = {
        "benchmark": "17+32 token composite (per-token projection slice only)",
        "sequential_attn_norm_io": {
            "value": None,
            "evidence": "unverified",
            "note": "await taalas_counters from Brief L",
        },
        "rows": rows,
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(doc, indent=2) + "\n")
    print(f"wrote {OUT} (simulated/projected)")


if __name__ == "__main__":
    main()