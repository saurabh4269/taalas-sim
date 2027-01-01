#!/usr/bin/env bash
# Step 1: verify chipdb, prjxray package CSV, trivial route, one historical P8 cell.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT"
QUAL_DIR=${QUAL_DIR:-results/matched_v2/device_replication/qualification}
PART_STEM=${PART_STEM:-xc7a100tcsg324}
SEED=${IMPLEMENTATION_SEED:-7}
FREQ_MHZ=${FREQ_MHZ:-100}
mkdir -p "$QUAL_DIR" runs/fpga/wp11_qual

# shellcheck disable=SC1091
source "$ROOT/fpga/matched_v2/device_replication/source_toolchain.sh"

CHIPDB=$(bash "$ROOT/fpga/matched_v2/device_replication/resolve_chipdb.sh" "$PART_STEM")
export CHIPDB
echo "CHIPDB=$CHIPDB"

PKG_CSV=$(python3 "$ROOT/fpga/box_queue/write_xdc.py" --package-csv "$CHIPDB" "$PRJXRAY_DB_DIR")
test -f "$PKG_CSV"
echo "package_pins=$PKG_CSV"

TRIV_OUT=runs/fpga/wp11_qual/trivial
mkdir -p "$TRIV_OUT"
yosys -q -p "read_verilog -sv $ROOT/fpga/matched_v2/device_replication/trivial/wp11_trivial_counter.sv; synth_xilinx -top wp11_trivial_counter; write_json $TRIV_OUT/netlist.json"
python3 "$ROOT/fpga/box_queue/write_xdc.py" "$TRIV_OUT/netlist.json" wp11_trivial_counter "$PKG_CSV" "$TRIV_OUT/ports.xdc"
nextpnr-xilinx \
  --chipdb "$CHIPDB" \
  --json "$TRIV_OUT/netlist.json" \
  --xdc "$TRIV_OUT/ports.xdc" \
  --freq "$FREQ_MHZ" \
  --timing-allow-fail \
  --placer static \
  --router router2 \
  --seed "$SEED" \
  --write "$TRIV_OUT/routed.json" \
  --fasm "$TRIV_OUT/routed.fasm" \
  > "$TRIV_OUT/nextpnr.log" 2>&1
grep -E 'Max delay|Fmax' "$TRIV_OUT/nextpnr.log" | tail -5 || true

# Historical cohort cell: T16 P8 BRAM seed 7 (same workload class as primary SBG484 receipts).
export S0_IMAGE_ID=T16 IMPLEMENTATION_SEED="$SEED" IMPLEMENTATION_ATTEMPT=wp11_device_qual CLK_NS=10
export RECEIPT_DIR="$QUAL_DIR/historical_probe"
bash "$ROOT/fpga/matched_v2/device_replication/route_p_storage_cell.sh" bram 8

HIST_GLOB=$(python3 -c "
from pathlib import Path
from fpga.p_storage.experiment_paths import receipt_path
p = receipt_path(Path('$ROOT'), p=8, style='bram', seed=$SEED, attempt='wp11_device_qual')
print(p)
")

python3 "$ROOT/fpga/matched_v2/device_replication/write_qualification_receipt.py" \
  --out "$QUAL_DIR/qualification.json" \
  --part-stem "$PART_STEM" \
  --chipdb "$CHIPDB" \
  --package-csv "$PKG_CSV" \
  --trivial-log "$TRIV_OUT/nextpnr.log" \
  --historical-receipt-glob "$HIST_GLOB"

echo "qualification OK → $QUAL_DIR/qualification.json"