# Third-party licenses (host and reference only)

This repository writes its own host tools (`fpga/host/chip_uart_host.py`, `fpga/host/taalas_board.sh`). Timing ideas (prefill vs decode vs UART transfer) were informed by public descriptions of ZyboGPT; **no source was copied** — that repository has **no LICENSE file** (ideas only).

| Reference | License | Use in this repo |
|---|---|---|
| gateGPT | **None declared** | Citation only; no code import |
| ZyboGPT | **None declared** | Citation only; host tools are original |
| Baked-Weights | Check upstream | Citation only unless we later import code |
| TeLLMe v2 | BSD-3-Clause | Metrics decomposition wording only |
| ternary-lut-dse (Geens et al.) | Solderpad 0.51 | Cited as Geens et al.; no code copy in tree |
| Ankhdjet | Apache-2.0 | Python dependency pin; SKY130 compile |
| LogicNets / FINN / etc. | Per paper | Bibliography only |

Apache-2.0 and MIT dependencies pulled via `requirements.txt` or Nix retain their upstream notices. Do not commit transcript dumps or tokens.