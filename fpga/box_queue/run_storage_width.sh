#!/usr/bin/env bash
# Out-of-context P-storage sweep: 4 styles x P in {1,8,32,64,128}.
# The default is P_SWEEP_BOX; a leftover P_SWEEP does not shrink it unless P_SWEEP_FORCE=1.
# Heavy runs belong on the box; each step writes results/p_storage_P{P}_{style}.json
# Yosys and nextpnr run under a 9 GiB RSS+swap cap (MEMCAP_KIB). A cap kill or
# a tooling abort is recorded as a failure receipt, not a measured result.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
source "$ROOT/fpga/box_queue/guard.sh"
box_queue_guard "$ROOT/runs/fpga/p_storage"
PYTHON=${PYTHON:-python3}
MEMCAP_KIB=${MEMCAP_KIB:-9437184}  # 9 GiB
MEMCAP=("$ROOT/fpga/box_queue/run_memcap.sh" "$MEMCAP_KIB")
# Prerequisite for WEIGHT_STORAGE_SLICE: first 2048 words of weights.hex.
mkdir -p runs/fpga
head -n 2048 fpga/gen/weights.hex > runs/fpga/weight_slice2048.hex
ln -sfn "$ROOT/runs/fpga/weight_slice2048.hex" fpga/sim/weight_slice2048.hex
# weight_storage_mem_p.sv uses `parameter string`, which the built-in Verilog
# frontend rejects. Yosys >= 0.67 ships read_slang; older ones need the plugin.
READ_CMD="read_verilog -sv"
if command -v yosys >/dev/null 2>&1 && yosys -q -p "help read_slang" >/dev/null 2>&1; then
  READ_CMD="read_slang"
fi
"$PYTHON" fpga/p_storage/emit.py
source "$ROOT/env/eda.sh" 2>/dev/null || true
# Preserve a caller CHIPDB (run_reset_queue.sh overrides to SBG484) so
# sourcing env/openxc7.sh cannot silently switch back to FBG676.
SAVED_CHIPDB=${CHIPDB:-}
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
fi
if [ -n "$SAVED_CHIPDB" ] && [ -f "$SAVED_CHIPDB" ]; then
  export CHIPDB=$SAVED_CHIPDB
fi
CHIPDB=${CHIPDB:-}
CLK_NS=${CLK_NS:-10}
XDC_OOC="$ROOT/fpga/constraints/p_storage_ooc.xdc"
# Ignore a leftover P_SWEEP unless P_SWEEP_FORCE=1.
# shellcheck disable=SC1091
. "$ROOT/fpga/box_queue/p_sweep_env.sh"
# shellcheck disable=SC2206
P_LIST=($P_SWEEP)
STYLE_LIST=(${STYLE_SWEEP:-lut dist bram const})

write_receipt() {
  local out=$1 style=$2 p=$3 routed=$4 rc=$5
  local extra=()
  if [ "${6:-}" = "--wire-overuse" ]; then
    extra=(--wire-overuse "$7")
  fi
  if [ -f "$out/memory_cap" ]; then
    extra+=(--failure-class memory_cap)
  elif [ "$rc" -eq 152 ]; then
    extra+=(--failure-class memory_cap)
  elif [ "$rc" -ne 0 ]; then
    extra+=(--failure-class tooling_failure)
  fi
  "$PYTHON" fpga/p_storage/write_receipt.py \
    --out-dir "$out" \
    --dest "results/p_storage_P${p}_${style}.json" \
    --style "$style" \
    --p "$p" \
    --routed "$routed" \
    --exit-code "$rc" \
    "${extra[@]}"
}

for P in "${P_LIST[@]}"; do
  for STYLE in "${STYLE_LIST[@]}"; do
    TAG="P${P}_${STYLE}"
    OUT="runs/fpga/p_storage_${TAG}"
    mkdir -p "$OUT"
    rm -f "$OUT/memory_cap"
    TOP="p_storage_${STYLE}_P${P}"
    # --top stops slang elaborating every module in weight_storage_mem_p.sv
    # at the default DEPTH=655360 (packing loop exceeds --unroll-limit=4000).
    if [ "$READ_CMD" = read_slang ]; then
      SLANG_TOP="--top ${TOP}"
    else
      SLANG_TOP=""
    fi
    printf '`define WEIGHT_STORAGE_WORD_HEX "fpga/gen/p_storage/weight_words_P%s.hex"\n' "$P" > "$OUT/word_hex.svh"
    DIST_DEF=""
    if [ "$STYLE" = dist ]; then
      DIST_DEF="-DWEIGHT_STORAGE_LUTRAM_COMB_READ"
    fi
    cat >"$OUT/synth.ys" <<YS
read_verilog -lib +/xilinx/cells_sim.v
$READ_CMD $SLANG_TOP -I $OUT -DWEIGHT_STORAGE_USE_WORD_HEX -DWEIGHT_STORAGE_SLICE -DWEIGHT_STORAGE_USE_GEN_LUT $DIST_DEF \\
  fpga/rtl/lut6_trit_cell.sv \\
  fpga/rtl/ternary_mac_p.sv \\
  fpga/rtl/weight_storage_mem_p.sv \\
  fpga/gen/p_storage/weight_lut_macro0.sv \\
  fpga/gen/p_storage/weight_const_fold_P${P}.sv \\
  fpga/gen/p_storage/top_${STYLE}_P${P}.sv
hierarchy -check -top ${TOP}
synth_xilinx -flatten -abc9 -family xc7
write_json -noscopeinfo $OUT/netlist.json
stat -json
YS
    echo "=== synth ${TAG} ==="
    set +e
    MEMCAP_STAMP="$OUT/memory_cap" "${MEMCAP[@]}" \
      /usr/bin/time -v -o "$OUT/yosys.time" yosys -l "$OUT/yosys.log" -s "$OUT/synth.ys"
    YRC=$?
    set -e
    if [ "$YRC" -ne 0 ]; then
      echo "yosys exit $YRC for ${TAG}; recording failure receipt and continuing" >&2
      write_receipt "$OUT" "$STYLE" "$P" false "$YRC"
      continue
    fi
    if command -v nextpnr-xilinx >/dev/null && [ -n "$CHIPDB" ] && [ -f "$CHIPDB" ]; then
      if [ ! -f "$XDC_OOC" ]; then
        echo "missing $XDC_OOC" >&2
        write_receipt "$OUT" "$STYLE" "$P" false 2
        continue
      fi
      echo "=== place_route ${TAG} chipdb=$CHIPDB ==="
      set +e
      MEMCAP_STAMP="$OUT/memory_cap" "${MEMCAP[@]}" \
        /usr/bin/time -v -o "$OUT/nextpnr.time" nextpnr-xilinx \
          --xdc "$XDC_OOC" \
          --freq "$((1000000000 / ${CLK_NS%.*}))" \
          --chipdb "$CHIPDB" \
          --json "$OUT/netlist.json" \
          --write "$OUT/routed.json" \
          --fasm "$OUT/routed.fasm" \
          > "$OUT/nextpnr.log" 2>&1
      NPR=$?
      set -e
      # also tee a short tail for the queue log
      tail -20 "$OUT/nextpnr.log" || true
      FMAX="null"
      OVER="null"
      if [ -f "$OUT/routed.json" ]; then
        FMAX=$("$PYTHON" -c "import json; d=json.load(open('$OUT/routed.json')); print(d.get('fmax', 'null'))" 2>/dev/null || echo null)
        OVER=$("$PYTHON" -c "import json; d=json.load(open('$OUT/routed.json')); print(d.get('overutilized', 'null'))" 2>/dev/null || echo null)
      fi
      ROUTED=true
      [ "$NPR" -ne 0 ] && ROUTED=false
    else
      ROUTED=false
      FMAX="null"
      OVER="null"
      NPR=0
    fi
    WO_ARGS=()
    if [ "$OVER" != "null" ] && [ -n "$OVER" ]; then
      WO_ARGS=(--wire-overuse "$OVER")
    fi
    write_receipt "$OUT" "$STYLE" "$P" "$ROUTED" "${NPR:-0}" "${WO_ARGS[@]+"${WO_ARGS[@]}"}"
  done
done
echo "p_storage sweep done"
