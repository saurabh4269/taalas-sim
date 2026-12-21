#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
export PATH="/workspace/taalas-research/yosys-nix/bin:/nix/store/im4fl89kifhj4kbf53dmq0m99k143l56-nextpnr-1.0.0/bin:$PATH"
export CHIPDB="/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin"
ATTEMPT=pilot7_a59f
SEED=1
P=8
mkdir -p runs/fpga fpga/sim
cp -f fpga/gen/p_storage/pilot7_trits.hex runs/fpga/weight_slice2048.hex
ln -sfn "$ROOT/runs/fpga/weight_slice2048.hex" fpga/sim/weight_slice2048.hex
python3 fpga/p_storage/emit.py --p "$P" --image pilot7
python3 fpga/box_queue/clock_manifest.py \
  --template fpga/constraints/p_storage_ooc.xdc --period-ns 10 --out /tmp/ooc_pilot7_a59f.xdc
for STYLE in init_p init_s logic_inferred dist bram free; do
  OUT=$(python3 -c "from fpga.p_storage.experiment_paths import run_dir; from pathlib import Path; print(run_dir(Path('$ROOT'), p=$P, style='$STYLE', seed=$SEED, attempt='$ATTEMPT'))")
  DEST=$(python3 -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=$P, style='$STYLE', seed=$SEED, attempt='$ATTEMPT'))")
  mkdir -p "$OUT"
  cp /tmp/ooc_pilot7_a59f.xdc "$OUT/ooc.xdc"
  printf '`define WEIGHT_STORAGE_WORD_HEX "fpga/gen/p_storage/weight_words_P%s.hex"\n' "$P" > "$OUT/word_hex.svh"
  WH=(--word-hex-inc "$OUT")
  if [[ "$STYLE" != "dist" && "$STYLE" != "bram" ]]; then
    WH=()
  fi
  echo "=== synth $STYLE ==="
  python3 fpga/p_storage/write_synth_ys.py \
    --style "$STYLE" --p "$P" --out "$OUT/synth.ys" \
    --read-cmd "read_verilog -sv" --top "p_storage_${STYLE}_P${P}" "${WH[@]}"
  yosys -l "$OUT/yosys.log" -s "$OUT/synth.ys"
  python3 fpga/p_storage/verify_ooc_datapath.py --style "$STYLE" --p "$P" --netlist "$OUT/netlist.json"
  if [[ "$STYLE" == "init_p" || "$STYLE" == "init_s" ]]; then
    python3 fpga/p_storage/verify_ooc_init.py --style "$STYLE" --p "$P" --netlist "$OUT/netlist.json"
  fi
  echo "=== nextpnr $STYLE ==="
  set +e
  nextpnr-xilinx \
    --xdc "$OUT/ooc.xdc" --freq 100 --timing-allow-fail \
    --placer static --router router2 --seed "$SEED" --chipdb "$CHIPDB" \
    --json "$OUT/netlist.json" --write "$OUT/routed.json" \
    --fasm "$OUT/routed.fasm" >"$OUT/nextpnr.log" 2>&1
  NPR=$?
  set -e
  python3 fpga/p_storage/write_receipt.py \
    --out-dir "$OUT" --dest "$DEST" --style "$STYLE" --p "$P" \
    --period-ns 10 --implementation-seed "$SEED" \
    --image-id PILOT7 --partition development \
    --synth-exit 0 --nextpnr-exit "$NPR"
  echo "wrote $DEST (nextpnr $NPR)"
done
python3 fpga/p_storage/pilot7_summary.py --seed "$SEED" --attempt "$ATTEMPT"