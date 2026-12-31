#!/usr/bin/env bash
# Regenerate post-synthesis netlists (and optional nextpnr) for topology study.
# Pin: openXC7/toolchain-nix@68a64b2137d6229599ae149f43c8dfa43235cd26 via env/openxc7.sh
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
if [ -z "${PYTHON:-}" ]; then
  if [ -x "$ROOT/.venv/bin/python" ]; then
    PYTHON="$ROOT/.venv/bin/python"
  else
    PYTHON=python3
  fi
fi
P=${P:-16}
SYNTH_SEED=${SYNTH_SEED:-7}
PLACEMENT_SEEDS=${PLACEMENT_SEEDS:-7 13 29}
RUN_NEXTPNR=${RUN_NEXTPNR:-1}
PARALLEL_JOBS=${PARALLEL_JOBS:-6}
OUT_ROOT=${OUT_ROOT:-runs/fpga/netlist_topology_v1}
export PATH="${YOSYS_NIX:-/home/ubuntu/taalas-ws/yosys-nix}/bin:${PATH}"
mkdir -p "$OUT_ROOT"

if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
  # OOC XDC pins are Nexys Video SBG484 (see fpga-flow / L-29); do not use openxc7 fbg676 default.
  export CHIPDB="${ARTIX7_CHIPDB}/xc7a200tsbg484.bin"
fi
READ_CMD="read_verilog -sv"
if command -v yosys >/dev/null 2>&1 && yosys -q -p "help read_slang" >/dev/null 2>&1; then
  READ_CMD="read_slang"
fi

synth_image_style() {
  local image=$1 style=$2
  local tag="${image}_P${P}_${style}_s${SYNTH_SEED}"
  local out="$OUT_ROOT/$tag"
  mkdir -p "$out"
  if [ -f "$out/netlist.json" ]; then
    echo "reuse $out/netlist.json"
    return 0
  fi
  local emit_image
  case "$image" in
    T16) emit_image=t16 ;;
    PR16) emit_image=pr16 ;;
    *) echo "bad image $image" >&2; return 2 ;;
  esac
  S0_IMAGE_ID="$image" "$PYTHON" fpga/p_storage/emit.py --image "$emit_image" --p "$P"
  local macro_trits
  macro_trits=$("$PYTHON" -c "from fpga.p_storage.memory import image_n_trits; print(image_n_trits('$image'))")
  local trits_src="fpga/gen/p_storage/${emit_image}_trits.hex"
  mkdir -p runs/fpga fpga/sim
  cp -f "$trits_src" "runs/fpga/weight_slice${macro_trits}.hex"
  ln -sfn "$ROOT/runs/fpga/weight_slice${macro_trits}.hex" "fpga/sim/weight_slice${macro_trits}.hex"
  ln -sfn "$ROOT/runs/fpga/weight_slice${macro_trits}.hex" fpga/sim/weight_slice2048.hex

  local top="p_storage_${style}_P${P}"
  printf '`define WEIGHT_STORAGE_WORD_HEX "fpga/gen/p_storage/weight_words_P%s.hex"\n' "$P" > "$out/word_hex.svh"
  local slang_top=""
  if [ "$READ_CMD" = read_slang ]; then
    slang_top="--top $top"
  fi
  "$PYTHON" fpga/p_storage/write_synth_ys.py \
    --style "$style" --p "$P" --out "$out/synth.ys" \
    --read-cmd "$READ_CMD" --slang-top "$slang_top" --top "$top" \
    --word-hex-inc "$out"
  if ! command -v yosys >/dev/null 2>&1; then
    echo "yosys missing; skip $tag" >&2
    return 0
  fi
  yosys -l "$out/yosys.log" -s "$out/synth.ys" >"$out/yosys.stdout" 2>&1
}

route_pr16_seed() {
  local style=$1 seed=$2
  local base_tag="PR16_P${P}_${style}_s${SYNTH_SEED}"
  local out="$OUT_ROOT/$base_tag"
  local route_tag="PR16_P${P}_${style}_s${seed}"
  local route_out="$OUT_ROOT/$route_tag"
  mkdir -p "$route_out"
  if [ ! -f "$out/netlist.json" ]; then
    echo "missing netlist for $base_tag" >&2
    return 0
  fi
  if [ "$RUN_NEXTPNR" != 1 ]; then
    return 0
  fi
  if ! command -v nextpnr-xilinx >/dev/null 2>&1; then
    echo "nextpnr-xilinx missing" >&2
    return 0
  fi
  if [ ! -f "${CHIPDB:-}" ]; then
    echo "CHIPDB missing" >&2
    return 0
  fi
  # Placement tag matches synth seed dir (e.g. …_s7): route in place, no self-cp.
  if [ "$route_out/netlist.json" != "$out/netlist.json" ]; then
    cp -f "$out/netlist.json" "$route_out/netlist.json"
  fi
  # openxc7.sh exports FASM as a nix store directory; nextpnr bitgen rename fails if set.
  unset FASM
  nextpnr-xilinx --chipdb "$CHIPDB" --json "$route_out/netlist.json" \
    --write "$route_out/routed.json" --seed "$seed" \
    --xdc "$ROOT/fpga/constraints/p_storage_ooc.xdc" \
    >"$route_out/nextpnr.log" 2>&1 || true
}

STYLES=(bram dist init_p init_s logic_inferred)
if [ "${SKIP_SYNTH:-0}" != 1 ]; then
  for image in T16 PR16; do
    for style in "${STYLES[@]}"; do
      synth_image_style "$image" "$style"
    done
  done
fi

_running=0
for style in "${STYLES[@]}"; do
  for seed in $PLACEMENT_SEEDS; do
    route_pr16_seed "$style" "$seed" &
    _running=$((_running + 1))
    if [ "$_running" -ge "$PARALLEL_JOBS" ]; then
      wait -n
      _running=$((_running - 1))
    fi
  done
done
wait

"$PYTHON" tools/netlist_topology_compare.py \
  --netlist-dir "$OUT_ROOT" --p "$P" --seed "$SYNTH_SEED" \
  --out results/netlist_topology_v1.json