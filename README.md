# taalas-sim

Taalas-style "weights hardwired in mask ROM" ASIC, built end to end with
[Ankhdjet](https://github.com/mpai17/ankhdjet) (Apache-2.0, Mohnish Pai,
arXiv 2608.26206) as the single codebase. Work runs on a Linux box (8 cores, 15 GB RAM).

## Plan
1. `model/` – train a tiny ternary (BitNet b1.58-style) char/TinyStories model (~0.3–1M params),
   8-bit absmax activations, plus a pure-integer Python reference. Save as an HF-style
   llama-naming safetensors dir (ternary-valued float weights) so Ankhdjet's frontend loads it.
2. `compile/` – `ankhdjet.backend.bundle.emit_design_bundle(model, out, macro_rows=64,
   macro_cols=128, act_w=8)` (CLI hardcodes act_w=4) → .wmat mask programs + grid RTL + memh.
   Local dir load: monkeypatch `huggingface_hub.snapshot_download` to return the local path.
3. `sim/` – Verilator: each projection's emitted `ankhdjet_grid_<layer>` driven by a persistent
   C++ harness; Python runs embeddings/norm/attention/softmax (off-fabric, same split as
   Ankhdjet's `tools/twin`). Signed int8 acts run as two unsigned passes (q⁺, q⁻) so the
   16-bit accumulators can't overflow (N≤258). Check bit-exact vs Python integer ref per layer
   and token-for-token generation.
4. `physical/` – SKY130 via LibreLane 3.0.3: (a) Ankhdjet's `tools/gen_macro.sh 64 32 <name> <wmat>`
   with a real 64x32 chunk of our weights, then the `tt_digital` tile flow (macro + ternary MAC)
   to signoff; (b) stretch: one full projection layer grid with hardened chunk macros.
   Full-chip numbers from `ankhdjet estimate` (labelled estimates).
5. Stage 2 (optional): microsoft/bitnet-b1.58-2B-4T compile + estimate.

## Toolchain (box)
- `source env/eda.sh` → Nix devshell of LibreLane 3.0.3 (yosys 0.62, OpenROAD, OpenSTA 2.7,
  magic 8.3.623, netgen, KLayout 0.30.7, Verilator 5.044, ciel). Installed with
  `nix print-dev-env "git+https://github.com/librelane/librelane?ref=refs/tags/3.0.3"`
  (Nix single-user `--init none`, substituter nix-cache.fossi-foundation.org).
- PDK: sky130A via ciel into `~/.ciel` (fetched by `librelane --smoke-test`).
- Ankhdjet clone: `/workspace/taalas-research/ankhdjet` @ b9e3643.

## Status
Scaffold only. Results table will be filled from measured tool outputs.

## License / attribution
Builds on Ankhdjet (Apache-2.0, © Mohnish Pai). Ankhdjet-derived files keep their headers.
