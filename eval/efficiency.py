#!/usr/bin/env python3
"""Tokens/s and energy/token from measurements already in results/.

Cycle counts are RTL Verilator, not a gate-level simulation. Power is
OpenROAD's reported total at the constraint clock, not the toggles of
that simulation. A missing clock or a missing power report stays null.

The script does not place a chip and does not train.
"""

from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"

# RTL Verilator of chip_top_fpga, AXI, n_new=0, each prompt byte 0x54.
# Counted by fpga/sim/chip_harness.cpp after the prompt is accepted.
# Taken 2026-12-06 from the already-built runs/fpga/chip_obj/chip_sim.
# Not a gate-level netlist. Vocabulary is 32, not a 128k lm_head.
FPGA_PROMPT_CYCLES = [
    {"prompt_tokens": 1, "cycles": 792993},
    {"prompt_tokens": 2, "cycles": 1593682},
    {"prompt_tokens": 4, "cycles": 3218148},
    {"prompt_tokens": 8, "cycles": 6559432},
    {"prompt_tokens": 16, "cycles": 13611408},
    {"prompt_tokens": 32, "cycles": 29192992},
]

# SKY130 hd met1 pitch, micrometres, from the tech LEF shipped with
# OpenROAD-flow-scripts flow/platforms/sky130hd (sky130_fd_sc_hd).
SKY130_MET1_UM = 0.34
# ASAP7 M1 pitch, Clark, Vashishtha, Shifren, Gujja, Sinha, Cline,
# Ramamurthy, and Yeric, Microelectronics Journal, 2016.
# DOI 10.1016/j.mejo.2016.04.006. Predictive 7 nm, not a foundry rule.
ASAP7_M1_NM = 36.0


def _load(name: str) -> dict:
    return json.loads((RESULTS / name).read_text())


def _estimate_numbers(name: str) -> dict:
    text = (RESULTS / name).read_text()
    sky = text.split("===== sky130_v4", 1)[1].split("===== sky130_biroma", 1)[0]

    def grab(pattern: str) -> float:
        match = re.search(pattern, sky)
        if not match:
            raise SystemExit(f"{name}: missing {pattern}")
        return float(match.group(1).replace(",", ""))

    return {
        "label": "ankhdjet_estimate",
        "source": f"results/{name}",
        "ternary_weights_b": grab(r"ternary fabric weights = ([0-9.]+) B"),
        "cirom_cells_mm2": grab(r"CiROM cells\s*:\s*([0-9.]+)"),
        "total_mm2": grab(r"TOTAL\s*:\s*([0-9.]+)"),
        "cycles_per_token": grab(r"Cycles / token\s*:\s*([0-9.]+)"),
        "clock_mhz": grab(r"Effective clock\s*:\s*([0-9.]+) MHz"),
        "tokens_per_s_mid": grab(
            r"Tokens/sec \(low/mid/high alpha bracket\): [0-9,]+ / ([0-9,]+) /"
        ),
        "note": (
            "Compiler estimate. The clock is the estimator's ideal 200 MHz, "
            "not the 28.07 MHz slack-implied clock of proj3r. Not placed."
        ),
    }


def build() -> dict:
    sim = _load("sim_bitexact.json")
    proj = _load("physical_proj_proj3r.json")
    artix = _load("fpga_full_static_10h.json")
    ecp5 = _load("fpga_proj.json")
    hier = _load("hier_extrapolation.json")
    tiny_est = _estimate_numbers("estimate_tiny.txt")
    bit_est = _estimate_numbers("estimate_bitnet_sky130_v4.txt")

    by_shape: dict[tuple[int, int], int] = {}
    for layer in sim["layers"]:
        cycles = int(layer["unsigned_cycles"])
        if layer["signed_pos_cycles"] != cycles or layer["signed_neg_cycles"] != cycles:
            raise SystemExit(f"{layer['layer']}: signed passes differ")
        key = (int(layer["n"]), int(layer["m"]))
        by_shape[key] = cycles
    if set(by_shape) != {(128, 128), (128, 256), (256, 128)}:
        raise SystemExit(f"unexpected shapes {sorted(by_shape)}")
    # 4 layers: q,k,v,o are 128x128; gate and up are 128x256; down is 256x128.
    # Signed int8 is two unsigned passes. Attention stays in Python.
    one_pass = (
        4 * 4 * by_shape[(128, 128)]
        + 4 * 2 * by_shape[(128, 256)]
        + 4 * 1 * by_shape[(256, 128)]
    )
    signed_cycles = one_pass * 2
    if signed_cycles != 92160:
        raise SystemExit(f"signed cycle sum changed: {signed_cycles}")

    period_ns = float(proj["clock_period_ns"])
    power_w = float(proj["power_w"]["power__total"])
    fmax_mhz = float(proj["fmax_mhz_slack_implied"])
    gate_cycles = by_shape[(128, 256)] * 2

    def energy_j(cycles: int) -> float:
        return power_w * cycles * period_ns * 1e-9

    def tok_at(mhz: float, cycles: int) -> float:
        return (mhz * 1e6) / cycles

    weights = int(hier["weights"])
    cycles_per_weight = signed_cycles / weights
    pitch_scale = (ASAP7_M1_NM / (SKY130_MET1_UM * 1000.0)) ** 2
    rom_mm2 = _rom_mm2(hier)

    artix_mhz = artix.get("preroute_fmax_mhz")
    artix_routed = artix.get("routed_fmax_mhz")

    def scale_row(name: str, n_weights: float, how: str) -> dict:
        cycles = cycles_per_weight * n_weights
        return {
            "name": name,
            "label": "projected",
            "weights": n_weights,
            "how": how,
            "sequential_cycles_per_token": cycles,
            "tokens_per_s_at_proj3r_constraint_25mhz": (1000.0 / period_ns) * 1e6 / cycles,
            "tokens_per_s_at_proj3r_slack_implied_clock": (fmax_mhz * 1e6) / cycles,
            "energy_j_if_one_gate_controller_is_reused": power_w * cycles * period_ns * 1e-9,
            "rom_abutment_mm2_zero_channel": rom_mm2 * (n_weights / weights),
            "rom_abutment_mm2_asap7_m1_pitch_squared": rom_mm2 * (n_weights / weights) * pitch_scale,
            "ankhdjet_total_mm2_scaled_with_weights": None,
        }

    tiny_row = scale_row(
        "this_model",
        weights,
        "measured cycle sum of the 28 projections, times OpenROAD reported power at constraint",
    )
    # The tiny row's tokens/s uses the exact integer cycle count.
    tiny_row["sequential_cycles_per_token"] = signed_cycles
    tiny_row["tokens_per_s_at_proj3r_constraint_25mhz"] = tok_at(1000.0 / period_ns, signed_cycles)
    tiny_row["tokens_per_s_at_proj3r_slack_implied_clock"] = tok_at(fmax_mhz, signed_cycles)
    tiny_row["energy_j_if_one_gate_controller_is_reused"] = energy_j(signed_cycles)
    tiny_row["label"] = "simulated_cycles_times_projected_power"
    tiny_row["what_it_is_not"] = (
        "Not a token of the FPGA top. Attention, RMSNorm, RoPE and the "
        "squared ReLU are in Python on this path and are not in the cycle count."
    )

    w2 = bit_est["ternary_weights_b"] * 1e9
    row_2b = scale_row(
        "bitnet_b1.58_2b_weight_count",
        w2,
        "same cycles/weight as this model, one reused gate controller; not a 2B floorplan",
    )
    row_2b["ankhdjet_estimate"] = {
        "label": "ankhdjet_estimate",
        "total_mm2": bit_est["total_mm2"],
        "cirom_cells_mm2": bit_est["cirom_cells_mm2"],
        "cycles_per_token": bit_est["cycles_per_token"],
        "tokens_per_s_mid_at_200mhz": bit_est["tokens_per_s_mid"],
        "total_mm2_times_asap7_m1_pitch_squared": bit_est["total_mm2"] * pitch_scale,
        "note": bit_est["note"],
    }
    row_8b = scale_row(
        "eight_billion_ternary_weights",
        8.0e9,
        "8e9 divided by the compiled 2.084e9 weight count, then the same sequential schedule. "
        "Not a published BitNet 8B config and not compiled.",
    )
    row_8b["ankhdjet_total_mm2_scaled_with_weights"] = bit_est["total_mm2"] * (8.0e9 / w2)
    row_8b["ankhdjet_total_mm2_scaled_then_asap7_m1_pitch_squared"] = (
        row_8b["ankhdjet_total_mm2_scaled_with_weights"] * pitch_scale
    )

    context1 = FPGA_PROMPT_CYCLES[0]["cycles"]
    return {
        "gate_level_simulation": "not run",
        "gate_level_note": (
            "Cycle counts are RTL Verilator of the behavioral ROM and of "
            "chip_top_fpga. A gate-level netlist was not simulated. OpenROAD "
            "power is the reported total at the constraint period, not the "
            "toggle trace of these runs, and the extract does not name the "
            "power corner."
        ),
        "asic": {
            "target": "SKY130 proj3r controller, ROM not on the die",
            "rtl_cycles": {
                "label": "simulated",
                "source": "results/sim_bitexact.json",
                "simulator": sim.get("verilator"),
                "unsigned_cycles_128x128": by_shape[(128, 128)],
                "unsigned_cycles_128x256": by_shape[(128, 256)],
                "unsigned_cycles_256x128": by_shape[(256, 128)],
                "signed_gate_projection_cycles": gate_cycles,
                "signed_ternary_product_cycles_per_token": signed_cycles,
                "vocabulary": 32,
                "attention_included": False,
            },
            "clock": {
                "constraint_period_ns": period_ns,
                "constraint_mhz": 1000.0 / period_ns,
                "slack_implied_fmax_mhz": fmax_mhz,
                "slack_implied_label": "static timing, worst setup corner, not a sweep",
                "worst_setup_corner": proj["timing"]["worst_setup_corner"],
            },
            "power_w": {
                "label": "projected_post_route",
                "source": "results/physical_proj_proj3r.json",
                "total": power_w,
                "at_period_ns": period_ns,
                "rom_on_die": False,
                "note": (
                    "OpenROAD report_power total at the signoff constraint period, "
                    "not DC bench measurement or activity from Verilator."
                ),
            },
            "one_signed_gate_matmul": {
                "label": "simulated_cycles_times_projected_power",
                "cycles": gate_cycles,
                "time_s_at_constraint": gate_cycles * period_ns * 1e-9,
                "energy_j_at_constraint": energy_j(gate_cycles),
                "matmuls_per_s_at_constraint": tok_at(1000.0 / period_ns, gate_cycles),
            },
            "token_ternary_products_only": tiny_row,
            "tokens_per_s_full_model": None,
            "tokens_per_s_full_model_why": (
                "The ASIC path does not run a token. Attention and the rest "
                "of the block stay in Python. There is no whole-model ASIC."
            ),
            "energy_j_per_full_token": None,
        },
        "ecp5": {
            "full_model_placed": False,
            "tokens_per_s": None,
            "energy_j_per_token": None,
            "why": "nextpnr-ecp5 built slice, tile, and one projection. It did not build chip_top_fpga, and it does not report power.",
            "proj_block": {
                "label": "measured_fmax",
                "source": "results/fpga_proj.json",
                "fmax_mhz": ecp5["fmax_mhz"],
                "lut4": ecp5["lut4_total"],
                "signed_gate_cycles_from_the_asic_rtl_sim": gate_cycles,
                "signed_gate_matmuls_per_s_if_the_cycle_count_matches": (
                    float(ecp5["fmax_mhz"]) * 1e6 / gate_cycles
                ),
                "note": (
                    "The cycle count is the ASIC grid's Verilator count. The "
                    "ECP5 block uses the same controller contract with a LUT "
                    "ROM. This is one 128x256 matmul per second, not a token, "
                    "and there is no power number."
                ),
            },
        },
        "artix7": {
            "routed_fmax_mhz": artix_routed,
            "tokens_per_s": None,
            "energy_j_per_token": None,
            "why": "No routed fmax and no bitstream, so no tokens/s. No power report.",
            "rtl_cycles": {
                "label": "simulated",
                "source": "fpga/sim/chip_harness.cpp on chip_top_fpga",
                "prompt_byte": "0x54",
                "n_new": 0,
                "vocabulary": 32,
                "attention_included": True,
                "series": FPGA_PROMPT_CYCLES,
                "cycles_at_context_1": context1,
            },
            "preroute_estimate_mhz": artix_mhz,
            "projected_tokens_per_s_at_context_1_if_preroute_estimate_held": (
                None if artix_mhz is None else float(artix_mhz) * 1e6 / context1
            ),
            "projected_note": (
                "Not a result. The pre-route estimate is not a routed fmax. "
                "The Artix route was still open when this file was written."
            ),
        },
        "scaling": {
            "label": "projected",
            "cycles_per_weight": cycles_per_weight,
            "sky130_met1_pitch_um": SKY130_MET1_UM,
            "sky130_pitch_source": (
                "OpenROAD-flow-scripts flow/platforms/sky130hd/lef/"
                "sky130_fd_sc_hd.tlef LAYER met1 PITCH 0.34"
            ),
            "asap7_m1_pitch_nm": ASAP7_M1_NM,
            "asap7_source": "10.1016/j.mejo.2016.04.006",
            "asap7_note": (
                "Predictive academic PDK, not a TSMC N6 or N7 rule deck. "
                "Pitch-squared scaling assumes the macro is M1-pitch limited. "
                "A mask ROM may not be."
            ),
            "m1_pitch_squared_scale_7nm_over_sky130": pitch_scale,
            "rows": [tiny_row, row_2b, row_8b],
            "tiny_ankhdjet_estimate": tiny_est,
        },
        "published_baselines": _baselines(),
        "do_not_compare_as_the_same_token": (
            "This model's vocabulary is 32 characters. PENSA's per-token "
            "traffic is dominated by a 328.3M-parameter vocabulary projection. "
            "TerEffic and TeLLMe run different models on different boards. "
            "HC1 is a press claim for Llama 3.1 8B on TSMC N6."
        ),
    }


def _rom_mm2(hier: dict) -> float:
    return float(hier["rom_abutment"]["full_model"]["area_mm2"])


def _baselines() -> list[dict]:
    return [
        {
            "name": "TerEffic on-chip",
            "label": "published",
            "doi": "10.48550/arxiv.2502.16473",
            "model": "370M ternary, two AMD U280 cards",
            "tokens_per_s": 16300,
            "power_w": 35.8,
            "note": "Single-batch. Body text: about 16,300 tok/s, system power P0+Ps = 35.8 W. Abstract rounds the HBM design's power to 46 W.",
        },
        {
            "name": "TerEffic HBM",
            "label": "published",
            "doi": "10.48550/arxiv.2502.16473",
            "model": "2.7B",
            "tokens_per_s": 727,
            "power_w": 46.2,
            "note": "Body text: 727 tok/s at 46.2 W. Abstract says 46 W.",
        },
        {
            "name": "TeLLMe v2",
            "label": "published",
            "doi": "10.48550/arxiv.2510.15926",
            "model": "BitNet 0.73B on KV260",
            "tokens_per_s_decode": 25,
            "tokens_per_s_prefill": 143,
            "power_w": 4.8,
            "clock_mhz": 250,
            "note": "Table 2 of the paper. Decode up to 25 tok/s. Not mask ROM.",
        },
        {
            "name": "PENSA",
            "label": "published",
            "doi": "10.48550/arxiv.2611.10648",
            "model": "BitNet b1.58 2B4T on Alveo U50",
            "tokens_per_s_context_128": 58.09,
            "tokens_per_s_context_2048": 24.60,
            "clock_mhz": 104.1,
            "power_w_active_at_46tok_s": 33.46,
            "energy_j_per_token_at_that_run": 0.725,
            "note": "Two-stream. The 33.46 W and 0.725 J/token are a 2,400-token run at 46.18 tok/s, not the 58.09 tok/s point.",
        },
        {
            "name": "Taalas HC1",
            "label": "press",
            "source": "https://www.eetimes.com/taalas-specializes-to-extremes-for-extraordinary-token-speed/",
            "model": "Llama 3.1 8B, TSMC N6, one 815 mm^2 die",
            "tokens_per_s_per_user_company": 16000,
            "tokens_per_s_demo_lower_bound": 15000,
            "tokens_per_s_internal_about": 17000,
            "power_w_about": 250,
            "note": "EE Times, 19 Feb 2026, quoting the company and the reporter's demo. Not measured here. Not a BitNet.",
        },
    ]


def write_plot(doc: dict, path: Path) -> None:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    series = doc["artix7"]["rtl_cycles"]["series"]
    xs = [row["prompt_tokens"] for row in series]
    ys = [row["cycles"] / 1e6 for row in series]
    fig, axes = plt.subplots(1, 2, figsize=(7.2, 3.0))
    axes[0].plot(xs, ys, marker="o", color="black")
    axes[0].set_xlabel("prompt tokens")
    axes[0].set_ylabel("million cycles")
    axes[0].set_title("FPGA top, RTL cycles (vocab 32)", fontsize=9)
    rows = doc["scaling"]["rows"]
    names = ["this\nmodel", "2.084B\nweights", "8B\nweights"]
    areas = [row["rom_abutment_mm2_zero_channel"] for row in rows]
    axes[1].bar(names, areas, color="0.75", edgecolor="black")
    axes[1].set_yscale("log")
    axes[1].set_ylabel("ROM abutment, mm$^2$")
    axes[1].set_title("Projected, zero channel, SKY130", fontsize=9)
    fig.tight_layout()
    fig.savefig(path)
    plt.close(fig)


def main() -> None:
    doc = build()
    out = RESULTS / "efficiency.json"
    out.write_text(json.dumps(doc, indent=2) + "\n")
    plot = RESULTS / "efficiency_cycles.pdf"
    write_plot(doc, plot)
    gate = doc["asic"]["one_signed_gate_matmul"]
    token = doc["asic"]["token_ternary_products_only"]
    print(
        f"gate matmul {gate['energy_j_at_constraint']*1e6:.3f} uJ at "
        f"{gate['cycles']} cycles; ternary-product token "
        f"{token['tokens_per_s_at_proj3r_constraint_25mhz']:.2f} tok/s "
        f"at 25 MHz, attention not included"
    )
    print(f"wrote {out}")
    print(f"wrote {plot}")


if __name__ == "__main__":
    main()
