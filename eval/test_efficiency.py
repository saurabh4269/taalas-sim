#!/usr/bin/env python3
"""The efficiency file is arithmetic on results/, not a new measurement."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from eval.efficiency import FPGA_PROMPT_CYCLES, build  # noqa: E402


def main() -> None:
    doc = build()
    asic = doc["asic"]
    assert doc["gate_level_simulation"] == "not run"
    assert asic["rtl_cycles"]["signed_ternary_product_cycles_per_token"] == 92160
    assert asic["rtl_cycles"]["signed_gate_projection_cycles"] == 1664 * 2
    assert asic["rtl_cycles"]["attention_included"] is False
    assert asic["tokens_per_s_full_model"] is None
    assert asic["energy_j_per_full_token"] is None

    period = asic["clock"]["constraint_period_ns"]
    power = asic["power_w"]["total"]
    gate = asic["one_signed_gate_matmul"]
    assert gate["cycles"] == 3328
    assert abs(gate["energy_j_at_constraint"] - power * 3328 * period * 1e-9) < 1e-18

    token = asic["token_ternary_products_only"]
    assert abs(token["tokens_per_s_at_proj3r_constraint_25mhz"] - 25e6 / 92160) < 1e-9
    assert token["label"] == "simulated_cycles_times_projected_power"
    assert asic["power_w"]["label"] == "projected_post_route"

    assert doc["ecp5"]["tokens_per_s"] is None
    assert doc["ecp5"]["energy_j_per_token"] is None
    assert doc["artix7"]["routed_fmax_mhz"] is None
    assert doc["artix7"]["tokens_per_s"] is None
    assert doc["artix7"]["energy_j_per_token"] is None
    assert FPGA_PROMPT_CYCLES[0]["cycles"] == 792993
    # Longer prompts cost more than a constant per token.
    per = [
        row["cycles"] / row["prompt_tokens"] for row in FPGA_PROMPT_CYCLES
    ]
    assert per == sorted(per)
    assert per[0] < per[-1]

    on_disk = json.loads((ROOT / "results" / "efficiency.json").read_text())
    assert on_disk["asic"]["rtl_cycles"]["signed_ternary_product_cycles_per_token"] == 92160
    assert on_disk["artix7"]["tokens_per_s"] is None
    print("efficiency checks passed")


if __name__ == "__main__":
    main()
