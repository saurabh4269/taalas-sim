#!/usr/bin/env bash
# Full-model xc7a200t synth (box Yosys) then openXC7 P&R and bitstream.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
# shellcheck disable=SC1091
source "$ROOT/env/eda.sh"
CELLS=${YOSYS_XILINX_CELLS:-$DEVSHELL_DIR/share/yosys/xilinx/cells_sim.v}
if [ ! -f "$CELLS" ]; then
  echo "missing Xilinx cells_sim.v at $CELLS" >&2
  exit 1
fi
export YOSYS_XILINX_CELLS=$CELLS
echo "starting synth with $CELLS"
"$ROOT/fpga/run_full.sh" synth

if [ ! -f "$ROOT/env/openxc7.sh" ]; then
  echo "missing $ROOT/env/openxc7.sh; install step must run first" >&2
  exit 2
fi
# shellcheck disable=SC1091
source "$ROOT/env/openxc7.sh"
command -v nextpnr-xilinx
: "${CHIPDB:?CHIPDB unset}"
test -f "$CHIPDB"
export CHIPDB YOSYS_XILINX_CELLS CELLS
export REUSE_SYNTH=1
echo "starting pnr CHIPDB=$CHIPDB"
"$ROOT/fpga/run_full.sh" pnr

O=$ROOT/runs/fpga/full
test -f "$O/chip.fasm"
DB_ROOT=$PRJXRAY_DB_DIR
if [ -d "$PRJXRAY_DB_DIR/artix7" ]; then
  ARTIX=$PRJXRAY_DB_DIR/artix7
else
  ARTIX=$PRJXRAY_DB_DIR
  DB_ROOT=$(dirname "$PRJXRAY_DB_DIR")
fi
PART=xc7a200tfbg676-1
PART_YAML=$ARTIX/$PART/part.yaml
if [ ! -f "$PART_YAML" ]; then
  PART_YAML=$(find -L "$PRJXRAY_DB_DIR" -path "*$PART/part.yaml" | head -1 || true)
fi
test -n "$PART_YAML" && test -f "$PART_YAML"
echo "part.yaml=$PART_YAML"

pack() {
  if command -v fasm2frames >/dev/null 2>&1; then
    fasm2frames --part "$PART" --db-root "$ARTIX" "$O/chip.fasm" > "$O/chip.frames" \
      || fasm2frames --part "$PART" --db-root "$ARTIX" "$O/chip.fasm" "$O/chip.frames"
  elif python3 -c 'import prjxray' 2>/dev/null; then
    python3 -m fasm2frames --part "$PART" --db-root "$ARTIX" "$O/chip.fasm" > "$O/chip.frames"
  else
    echo "no fasm2frames" >&2
    return 1
  fi
  xc7frames2bit --part_file "$PART_YAML" --part_name "$PART" \
    --frm_file "$O/chip.frames" --output_file "$O/chip.bit"
}
pack
ls -l "$O/chip.bit" "$O/chip.fasm"
echo "xc7a200t pnr+bitstream ok"
