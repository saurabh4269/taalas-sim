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
TIME_WRAP=()
if command -v /usr/bin/time >/dev/null 2>&1; then
  TIME_WRAP=(/usr/bin/time -v)
elif command -v gtime >/dev/null 2>&1; then
  TIME_WRAP=(gtime -v)
fi
run_timed() {
  local stamp=$1 tlog=$2
  shift 2
  if [ "${#TIME_WRAP[@]}" -gt 0 ]; then
    MEMCAP_STAMP="$stamp" "${MEMCAP[@]}" "${TIME_WRAP[@]}" -o "$tlog" "$@"
  else
    MEMCAP_STAMP="$stamp" "${MEMCAP[@]}" "$@"
  fi
}
IMPLEMENTATION_SEED=${IMPLEMENTATION_SEED:-1}
IMPLEMENTATION_ATTEMPT=${IMPLEMENTATION_ATTEMPT:-1}
S0_IMAGE_ID=${S0_IMAGE_ID:-M0}
case "${S0_IMAGE_ID}" in
  T2|T16|T32|PR16|B2Q) ;;
  *) S0_PARTITION=${S0_PARTITION:-development} ;;
esac
S0_EXPERIMENT_ID=${S0_EXPERIMENT_ID:-E01}
CLK_NS=${CLK_NS:-10}
RECEIPT_DIR=${RECEIPT_DIR:-results}
mkdir -p runs/fpga fpga/gen/p_storage "$RECEIPT_DIR"
export RECEIPT_DIR
# weight_storage_mem_p.sv uses `parameter string`, which the built-in Verilog
# frontend rejects. Yosys >= 0.67 ships read_slang; older ones need the plugin.
READ_CMD="read_verilog -sv"
if command -v yosys >/dev/null 2>&1 && yosys -q -p "help read_slang" >/dev/null 2>&1; then
  READ_CMD="read_slang"
fi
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
XDC_TEMPLATE="$ROOT/fpga/constraints/p_storage_ooc.xdc"
FREQ_MHZ=$("$PYTHON" -c "print(1000.0/float('${CLK_NS%.*}'))")
# Ignore a leftover P_SWEEP unless P_SWEEP_FORCE=1.
# shellcheck disable=SC1091
. "$ROOT/fpga/box_queue/p_sweep_env.sh"
# shellcheck disable=SC2206
P_LIST=($P_SWEEP)
STYLE_LIST=(${STYLE_SWEEP:-lut dist bram const})
EMIT_P_ARGS=()
for _ep in "${P_LIST[@]}"; do
  EMIT_P_ARGS+=(--p "$_ep")
done
EMIT_IMAGE=pilot7
case "${S0_IMAGE_ID:-}" in
  T2) EMIT_IMAGE=t2 ;;
  T16) EMIT_IMAGE=t16 ;;
  T32) EMIT_IMAGE=t32 ;;
  PR16) EMIT_IMAGE=pr16 ;;
  B2Q) EMIT_IMAGE=b2q ;;
  PILOT7|M0) EMIT_IMAGE=pilot7 ;;
esac
if [ -z "${SKIP_P_STORAGE_EMIT:-}" ]; then
  "$PYTHON" fpga/p_storage/emit.py --image "$EMIT_IMAGE" "${EMIT_P_ARGS[@]}"
fi
MACRO_TRITS=$("$PYTHON" -c "from fpga.p_storage.memory import image_n_trits; print(image_n_trits('${S0_IMAGE_ID:-PILOT7}'))")
TRITS_SRC=fpga/gen/p_storage/pilot7_trits.hex
case "${S0_IMAGE_ID:-}" in
  T2) TRITS_SRC=fpga/gen/p_storage/t2_trits.hex ;;
  T16) TRITS_SRC=fpga/gen/p_storage/t16_trits.hex ;;
  T32) TRITS_SRC=fpga/gen/p_storage/t32_trits.hex ;;
  PR16) TRITS_SRC=fpga/gen/p_storage/pr16_trits.hex ;;
  B2Q) TRITS_SRC=fpga/gen/p_storage/b2q_trits.hex ;;
esac
mkdir -p runs/fpga
if [ -f "$TRITS_SRC" ]; then
  cp -f "$TRITS_SRC" "runs/fpga/weight_slice${MACRO_TRITS}.hex"
elif [ -f fpga/gen/weights.hex ]; then
  head -n "$MACRO_TRITS" fpga/gen/weights.hex > "runs/fpga/weight_slice${MACRO_TRITS}.hex"
else
  echo "missing trit hex after emit.py" >&2
  exit 2
fi
mkdir -p fpga/sim
ln -sfn "$ROOT/runs/fpga/weight_slice${MACRO_TRITS}.hex" "fpga/sim/weight_slice${MACRO_TRITS}.hex"
# Legacy RTL default `WEIGHT_STORAGE_HEX` still names 2048; point at the active slice.
ln -sfn "$ROOT/runs/fpga/weight_slice${MACRO_TRITS}.hex" fpga/sim/weight_slice2048.hex

s0_partition_for_p() {
  if [ -n "${S0_PARTITION:-}" ]; then
    "$PYTHON" -c "from eval.s0_matrix import resolve_partition; print(resolve_partition(image_id='${S0_IMAGE_ID:-PILOT7}', p=int('$1'), explicit='${S0_PARTITION}'))"
  else
    "$PYTHON" -c "from eval.s0_matrix import resolve_partition; print(resolve_partition(image_id='${S0_IMAGE_ID:-PILOT7}', p=int('$1')))"
  fi
}

write_receipt() {
  local out=$1 style=$2 p=$3 synth_rc=$4 nextpnr_rc=$5 partition=$6
  shift 6
  local extra=()
  while [ $# -gt 0 ]; do
    case "$1" in
      --wire-overuse) extra+=(--wire-overuse "$2"); shift 2 ;;
      --failure-class) extra+=(--failure-class "$2"); shift 2 ;;
      *) shift ;;
    esac
  done
  if [ -f "$out/memory_cap" ]; then
    extra+=(--failure-class memory_cap)
  elif [ "$nextpnr_rc" -eq 152 ] || [ "$synth_rc" -eq 152 ]; then
    extra+=(--failure-class memory_cap)
  fi
  receipt_dest=$("$PYTHON" -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=$p, style='$style', seed=$IMPLEMENTATION_SEED, attempt='$IMPLEMENTATION_ATTEMPT'))")
  FORCE_ARGS=()
  if [ "${RECEIPT_FORCE_OVERWRITE:-0}" = 1 ]; then
    FORCE_ARGS=(--force-overwrite)
  fi
  "$PYTHON" fpga/p_storage/write_receipt.py \
    --out-dir "$out" \
    --dest "$receipt_dest" \
    --style "$style" \
    --p "$p" \
    --period-ns "$CLK_NS" \
    --implementation-seed "$IMPLEMENTATION_SEED" \
    --image-id "$S0_IMAGE_ID" \
    --partition "$partition" \
    --macro-trits "$MACRO_TRITS" \
    --experiment-id "$S0_EXPERIMENT_ID" \
    --synth-exit "$synth_rc" \
    --nextpnr-exit "$nextpnr_rc" \
    "${FORCE_ARGS[@]}" \
    "${extra[@]}"
}

for P in "${P_LIST[@]}"; do
  PART_FOR_P=$(s0_partition_for_p "$P")
  for STYLE in "${STYLE_LIST[@]}"; do
    TAG="P${P}_${STYLE}"
    EXISTING=$("$PYTHON" -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=$P, style='$STYLE', seed=$IMPLEMENTATION_SEED, attempt='$IMPLEMENTATION_ATTEMPT'))")
    if [ -f "$EXISTING" ] && [ "${RECEIPT_FORCE_OVERWRITE:-0}" != 1 ]; then
      echo "skip ${TAG} seed=${IMPLEMENTATION_SEED}: immutable receipt exists (${EXISTING})"
      continue
    fi
    OUT=$("$PYTHON" -c "from fpga.p_storage.experiment_paths import run_dir; from pathlib import Path; print(run_dir(Path('$ROOT'), p=$P, style='$STYLE', seed=$IMPLEMENTATION_SEED, attempt='$IMPLEMENTATION_ATTEMPT'))")
    mkdir -p "$OUT"
    rm -f "$OUT/memory_cap"
    "$PYTHON" fpga/box_queue/clock_manifest.py \
      --template "$XDC_TEMPLATE" \
      --period-ns "$CLK_NS" \
      --out "$OUT/ooc.xdc"
    XDC_OOC="$OUT/ooc.xdc"
    TOP="p_storage_${STYLE}_P${P}"
    # --top stops slang elaborating every module in weight_storage_mem_p.sv
    # at the default DEPTH=655360 (packing loop exceeds --unroll-limit=4000).
    if [ "$READ_CMD" = read_slang ]; then
      SLANG_TOP="--top ${TOP}"
    else
      SLANG_TOP=""
    fi
    printf '`define WEIGHT_STORAGE_WORD_HEX "fpga/gen/p_storage/weight_words_P%s.hex"\n' "$P" > "$OUT/word_hex.svh"
    WORD_HEX_INC=""
    case "$STYLE" in
      bram|dist|logic_inferred) WORD_HEX_INC="$OUT" ;;
    esac
    WH_INC_ARGS=()
    if [ -n "$WORD_HEX_INC" ]; then
      WH_INC_ARGS=(--word-hex-inc "$WORD_HEX_INC")
    fi
    "$PYTHON" fpga/p_storage/write_synth_ys.py \
        --style "$STYLE" \
        --p "$P" \
        --out "$OUT/synth.ys" \
        --read-cmd "$READ_CMD" \
        --slang-top "$SLANG_TOP" \
        --top "$TOP" \
        "${WH_INC_ARGS[@]}"
    echo "=== synth ${TAG} (target ${FREQ_MHZ} MHz, seed ${IMPLEMENTATION_SEED}) ==="
    set +e
    run_timed "$OUT/memory_cap" "$OUT/yosys.time" \
      yosys -l "$OUT/yosys.log" -s "$OUT/synth.ys"
    YRC=$?
    set -e
    if [ "$YRC" -ne 0 ]; then
      echo "yosys exit $YRC for ${TAG}; recording failure receipt and continuing" >&2
      write_receipt "$OUT" "$STYLE" "$P" "$YRC" "$YRC" "$PART_FOR_P"
      continue
    fi
    if ! "$PYTHON" fpga/p_storage/verify_ooc_datapath.py --style "$STYLE" --p "$P" --netlist "$OUT/netlist.json" --n-trits "$MACRO_TRITS"; then
      echo "OOC datapath gate failed for ${TAG}" >&2
      YRC=1
      write_receipt "$OUT" "$STYLE" "$P" "$YRC" "$YRC" "$PART_FOR_P" --failure-class datapath_pruned
      continue
    fi
    INIT_HEX_ARGS=()
    case "${S0_IMAGE_ID:-}" in
      T2) INIT_HEX_ARGS=(--weights-hex fpga/gen/p_storage/t2_trits.hex) ;;
      T16) INIT_HEX_ARGS=(--weights-hex fpga/gen/p_storage/t16_trits.hex) ;;
      T32) INIT_HEX_ARGS=(--weights-hex fpga/gen/p_storage/t32_trits.hex) ;;
      PR16) INIT_HEX_ARGS=(--weights-hex fpga/gen/p_storage/pr16_trits.hex) ;;
      B2Q) INIT_HEX_ARGS=(--weights-hex fpga/gen/p_storage/b2q_trits.hex) ;;
    esac
    if [ "$STYLE" = init_p ] || [ "$STYLE" = init_s ] || [ "$STYLE" = lut ]; then
      if ! "$PYTHON" fpga/p_storage/verify_ooc_init.py --style "$STYLE" --p "$P" --netlist "$OUT/netlist.json" --n-trits "$MACRO_TRITS" "${INIT_HEX_ARGS[@]}"; then
        echo "INIT decode gate failed for ${TAG}" >&2
        YRC=1
        write_receipt "$OUT" "$STYLE" "$P" "$YRC" "$YRC" "$PART_FOR_P" --failure-class mapping_failure
        continue
      fi
    fi
    NPR=$YRC
    if command -v nextpnr-xilinx >/dev/null && [ -n "$CHIPDB" ] && [ -f "$CHIPDB" ]; then
      if [ ! -f "$XDC_OOC" ]; then
        echo "missing $XDC_OOC" >&2
        write_receipt "$OUT" "$STYLE" "$P" "$YRC" 2 "$PART_FOR_P"
        continue
      fi
      echo "=== place_route ${TAG} chipdb=$CHIPDB freq=${FREQ_MHZ}MHz seed=${IMPLEMENTATION_SEED} ==="
      set +e
      run_timed "$OUT/memory_cap" "$OUT/nextpnr.time" \
        nextpnr-xilinx \
          --xdc "$XDC_OOC" \
          --freq "$FREQ_MHZ" \
          --timing-allow-fail \
          --placer static \
          --router router2 \
          --seed "$IMPLEMENTATION_SEED" \
          --chipdb "$CHIPDB" \
          --json "$OUT/netlist.json" \
          --write "$OUT/routed.json" \
          --fasm "$OUT/routed.fasm" \
          > "$OUT/nextpnr.log" 2>&1
      NPR=$?
      set -e
      # also tee a short tail for the queue log
      tail -20 "$OUT/nextpnr.log" || true
      OVER="null"
      if [ -f "$OUT/routed.json" ]; then
        OVER=$("$PYTHON" -c "import json; d=json.load(open('$OUT/routed.json')); print(d.get('overutilized', 'null'))" 2>/dev/null || echo null)
      fi
    else
      OVER="null"
      NPR=0
    fi
    WO_ARGS=()
    if [ "$OVER" != "null" ] && [ -n "$OVER" ]; then
      WO_ARGS=(--wire-overuse "$OVER")
    fi
    set +e
    write_receipt "$OUT" "$STYLE" "$P" "$YRC" "$NPR" "$PART_FOR_P" "${WO_ARGS[@]+"${WO_ARGS[@]}"}"
    WRC=$?
    set -e
    if [ "$WRC" -ne 0 ]; then
      echo "write_receipt exit $WRC for ${TAG}" >&2
      exit "$WRC"
    fi
  done
done
echo "p_storage sweep done"