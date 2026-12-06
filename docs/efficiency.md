# Efficiency

`make efficiency` writes [../results/efficiency.json](../results/efficiency.json) and [../results/efficiency_cycles.pdf](../results/efficiency_cycles.pdf). Every field in the JSON is `measured`, `simulated`, `projected`, `published`, or `press`, or it is null. Gate-level simulation was not run. The cycle counts are RTL Verilator. OpenROAD power is the single total at the constraint clock; the extract does not name the power corner, and the toggles are not this simulation's (ADR-032, L-37).

## What was multiplied

| Quantity | Value | Label |
|---|---|---|
| Signed 128×256 matmul, `proj3r` | 3,328 cycles, 11.67 µJ, 7,512 matmuls/s at 40 ns | RTL cycles × **projected** OpenROAD power (87.65 mW at constraint). ROM not on the die |
| 28 projections, one controller reused | 92,160 cycles, 271.3 /s at 25 MHz, 323.1 µJ | Same power. Attention, RMSNorm, RoPE, and squared ReLU are in Python and are not in the count |
| Same 92,160 cycles at the slack-implied 28.07 MHz | 304.6 /s | Clock from static timing. Power was not re-extracted, so there is no energy at this clock |
| ECP5 `proj` block | 54.5 MHz, 16,376 signed gate matmuls/s if the 3,328-cycle count holds | Measured fmax. No power, so no energy. Not a token |
| FPGA top, one prompt token, vocabulary 32 | 792,993 cycles | RTL. Attention is in this count. Artix tokens/s is null. ECP5 never placed this top |
| Artix if the 29.22 MHz pre-route estimate held | 36.8 tok/s at context 1 | Not a result |

Prompt lengths 2, 4, 8, 16, and 32 take 1,593,682, 3,218,148, 6,559,432, 13,611,408, and 29,192,992 cycles. Cycles per token rise with the prompt. The harness is `fpga/sim/chip_harness.cpp`. The run used the existing `runs/fpga/chip_obj/chip_sim` and did not touch `runs/fpga/full`.

## Scaling (projected)

Cycles per weight on this sequential schedule are 92,160 / 655,360 = 0.140625. Stretched to the compiled BitNet b1.58 2B weight count (2.084 billion, `results/estimate_bitnet_sky130_v4.txt`) that is 0.096 tok/s at the 28.07 MHz slack-implied clock. Stretched to 8 billion weights, which is not a compiled config, it is 0.025 tok/s. Ma et al. (arXiv:2402.17764) report BitNet b1.58 model sizes from 700M to 70B and do not publish an 8 billion weight count for this row. Both numbers are one gate controller doing every product. They are not a floorplan.

Ankhdjet's own 2B estimate is a different machine: 13,981.40 mm², 1,091 cycles/token, 183,318 tok/s at an ideal 200 MHz, pre-route. It is stored beside the sequential row and is not multiplied by our clock.

Area. The template-LEF abutment of this model is 1.7105 mm² at zero channel (extrapolated). The same density at 2.084 billion weights is 5,439 mm² of ROM only, still with zero channel and no periphery. SKY130 met1 pitch is 0.34 µm (`sky130_fd_sc_hd` tech LEF in OpenROAD-flow-scripts). ASAP7's predictive M1 pitch is 36 nm (Clark et al., Microelectronics Journal, 2016, doi:10.1016/j.mejo.2016.04.006). The pitch ratio squared is 0.01121. Applied to Ankhdjet's 13,981.40 mm² total it is 157 mm². Applied after stretching that total to 8 billion weights it is 602 mm². ASAP7 is not a TSMC rule deck, and a mask ROM does not have to scale with M1 pitch.

## Published baselines (not our measurements)

| Source | What they report |
|---|---|
| TerEffic, arXiv:2502.16473 | 16,300 tok/s on a 370M model, two U280 cards, 35.8 W single-batch. HBM design: 727 tok/s on a 2.7B model at 46.2 W |
| TeLLMe v2, arXiv:2510.15926 | BitNet 0.73B on KV260, 250 MHz, decode 25 tok/s, prefill 143 tok/s, 4.8 W |
| PENSA, arXiv:2611.10648 | BitNet b1.58 2B4T on an Alveo U50, 104.1 MHz, 58.09 tok/s at context 128, 24.60 tok/s at context 2048. A 2,400-token run at 46.18 tok/s drew 33.46 W, 0.725 J/token |
| Taalas HC1, EE Times, 19 Feb 2026 | Press. Llama 3.1 8B, TSMC N6, about 815 mm², about 250 W, more than 16,000 tok/s/user in the company's account, 15,000+ in the reporter's demo. Not measured here |

These are not the same token. Our vocabulary is 32 characters. PENSA moves a 328.3M-parameter vocabulary projection on every token. HC1 is an 8B model on a different node.
