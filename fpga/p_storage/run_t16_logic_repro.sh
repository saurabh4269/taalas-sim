#!/usr/bin/env bash
# O-01 reproducibility: three consecutive T16 LOGIC synth+datapath only (no route).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
# shellcheck source=/dev/null
. "${ROOT}/env/openxc7.sh" 2>/dev/null || true
PYTHON="${PYTHON:-python3}"
export S0_IMAGE_ID=T16
for TRIAL in 1 2 3; do
  OUT="$ROOT/runs/fpga/logic_repro/t16_trial${TRIAL}"
  mkdir -p "$OUT"
  "$PYTHON" fpga/p_storage/emit.py --image t16 --p 8
  mkdir -p runs/fpga fpga/sim
  cp fpga/gen/p_storage/t16_trits.hex runs/fpga/weight_slice16384.hex
  ln -sfn "$ROOT/runs/fpga/weight_slice16384.hex" fpga/sim/weight_slice2048.hex
  "$PYTHON" fpga/p_storage/write_synth_ys.py \
    --style logic_inferred --p 8 --out "$OUT/synth.ys" \
    --read-cmd read_verilog --top p_storage_logic_inferred_P8 \
    --word-hex-inc "$OUT"
  printf '`define WEIGHT_STORAGE_WORD_HEX "fpga/gen/p_storage/weight_words_P8.hex"\n' >"$OUT/word_hex.svh"
  yosys -q -s "$OUT/synth.ys"
  if ! "$PYTHON" fpga/p_storage/verify_ooc_datapath.py \
    --style logic_inferred --p 8 --netlist "$OUT/netlist.json" --n-trits 16384; then
    echo "FAIL trial $TRIAL" >&2
    exit 1
  fi
  R36=$("$PYTHON" -c "import json; d=json.load(open('$OUT/netlist.json')); print(sum(1 for m in d.get('modules',{}).values() for c in m.get('cells',{}).values() if c.get('type')=='RAMB36E1'))")
  echo "trial $TRIAL ok RAMB36E1_cells=$R36"
done