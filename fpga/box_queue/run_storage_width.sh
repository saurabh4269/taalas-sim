#!/usr/bin/env bash
# Out-of-context P-storage sweep: 4 styles x P in {1,8,32,64,128}.
# Heavy runs belong on the box; each step writes results/p_storage_P{P}_{style}.json
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
source "$ROOT/fpga/box_queue/guard.sh"
box_queue_guard "$ROOT/runs/fpga/p_storage"
PYTHON=${PYTHON:-python3}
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
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
fi
CHIPDB=${CHIPDB:-}
CLK_NS=${CLK_NS:-10}
for P in 1 8 32 64 128; do
  for STYLE in lut dist bram const; do
    TAG="P${P}_${STYLE}"
    OUT="runs/fpga/p_storage_${TAG}"
    mkdir -p "$OUT"
    TOP="p_storage_${STYLE}_P${P}"
    cat >"$OUT/synth.ys" <<EOF
read_verilog -lib +/xilinx/cells_sim.v
$READ_CMD -DWEIGHT_STORAGE_SLICE -DWEIGHT_STORAGE_USE_GEN_LUT \\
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
EOF
    echo "=== synth ${TAG} ==="
    set +e
    /usr/bin/time -v -o "$OUT/yosys.time" yosys -l "$OUT/yosys.log" -s "$OUT/synth.ys"
    YRC=$?
    set -e
    if [ "$YRC" -ne 0 ]; then
      # A synth failure is a result (e.g. no valid mapping for the memory), not a reason to stop the sweep.
      echo "yosys exit $YRC for ${TAG}; recording receipt and continuing" >&2
      "$PYTHON" fpga/p_storage/write_receipt.py --out-dir "$OUT" \
        --dest "results/p_storage_${TAG}.json" --style "$STYLE" --p "$P" \
        --routed false --exit-code "$YRC"
      continue
    fi
    if command -v nextpnr-xilinx >/dev/null && [ -n "$CHIPDB" ] && [ -f "$CHIPDB" ]; then
      XDC="$OUT/timing.xdc"
      echo "create_clock -period ${CLK_NS} [get_ports clk]" >"$XDC"
      echo "=== place_route ${TAG} ==="
      set +e
      /usr/bin/time -v -o "$OUT/nextpnr.time" nextpnr-xilinx \
        --xdc "$XDC" \
        --freq "$((1000000000 / ${CLK_NS%.*}))" \
        --chipdb "$CHIPDB" \
        --json "$OUT/netlist.json" \
        --write "$OUT/routed.json" \
        2>&1 | tee "$OUT/nextpnr.log"
      NPR=$?
      set -e
      FMAX="null"
      OVER="null"
      if [ -f "$OUT/routed.json" ]; then
        FMAX=$("$PYTHON" -c "import json,sys; d=json.load(open('$OUT/routed.json')); print(d.get('fmax', 'null'))" 2>/dev/null || echo null)
        OVER=$("$PYTHON" -c "import json,sys; d=json.load(open('$OUT/routed.json')); print(d.get('overutilized', 'null'))" 2>/dev/null || echo null)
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
    "$PYTHON" fpga/p_storage/write_receipt.py \
      --out-dir "$OUT" \
      --dest "results/p_storage_${TAG}.json" \
      --style "$STYLE" \
      --p "$P" \
      --routed "$ROUTED" \
      --exit-code "${NPR:-0}" \
      "${WO_ARGS[@]}"
  done
done
echo "p_storage sweep done"