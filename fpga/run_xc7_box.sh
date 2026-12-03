#!/usr/bin/env bash
# Full-model xc7a200t flow.
#   fpga/run_xc7_box.sh pack   resynth, nextpnr --pack-only, stop after SLICE_LUTX
#   fpga/run_xc7_box.sh        place, route, and write the bitstream
# Place only after pack reports SLICE_LUTX under 100% (L-30, L-31).
# run_full.sh synthesizes chip_top_fpga_io with IO buffers.
# Do not synth with -noiopad and then reuse that json: nextpnr-xilinx
# rejects every top-level port that has no IBUF/OBUF.
set -euo pipefail
# Line-buffer this process and its children. A redirect to a file is fully
# buffered otherwise, and the 00:30 IST step log stopped at one 4096-byte block.
if [ -z "${TAALAS_LINEBUF:-}" ] && command -v stdbuf >/dev/null 2>&1; then
  export TAALAS_LINEBUF=1
  exec stdbuf -oL -eL "$0" "$@"
fi
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
# LibreLane's env/eda.sh puts a Nix python without numpy/safetensors/ankhdjet
# on PATH. Pin a Python that can run fpga/gen_model.py before sourcing it.
if [ -z "${PYTHON:-}" ]; then
  for cand in "$ROOT/.venv/bin/python" /workspace/taalas-research/venv-ank/bin/python; do
    if [ -x "$cand" ] && "$cand" -c "import numpy,safetensors,ankhdjet" 2>/dev/null; then
      PYTHON=$cand
      break
    fi
  done
fi
if [ -z "${PYTHON:-}" ]; then
  /usr/bin/python3 -m venv "$ROOT/.venv"
  "$ROOT/.venv/bin/pip" install -q numpy safetensors
  if [ -d /workspace/taalas-research/ankhdjet ]; then
    "$ROOT/.venv/bin/pip" install -q /workspace/taalas-research/ankhdjet
  else
    "$ROOT/.venv/bin/pip" install -q "ankhdjet @ git+https://github.com/mpai17/ankhdjet.git@b9e364327afff441051560daf61434af6e3d95b2"
  fi
  PYTHON=$ROOT/.venv/bin/python
fi
export PYTHON
echo "PYTHON=$PYTHON"
# gen_model.py checks every 64x32 wmat against the checkpoint.
if [ ! -f "$ROOT/runs/tiny/bundle/b0_q/r0_c0.wmat" ]; then
  echo "emitting wmat chunks from the checkpoint"
  "$PYTHON" "$ROOT/fpga/emit_wmats.py"
fi
# shellcheck disable=SC1091
source "$ROOT/env/eda.sh"
CELLS=${YOSYS_XILINX_CELLS:-$DEVSHELL_DIR/share/yosys/xilinx/cells_sim.v}
if [ ! -f "$CELLS" ]; then
  echo "missing Xilinx cells_sim.v at $CELLS" >&2
  exit 1
fi
export YOSYS_XILINX_CELLS=$CELLS
if [ ! -f "$ROOT/env/openxc7.sh" ]; then
  echo "missing $ROOT/env/openxc7.sh; install step must run first" >&2
  exit 2
fi
# shellcheck disable=SC1091
source "$ROOT/env/openxc7.sh"
command -v nextpnr-xilinx
: "${CHIPDB:?CHIPDB unset}"
# nextpnr-xilinx reads the package from the chipdb filename. The generic
# chipdb-xc7a200t.bin aborts on package_info (L-29).
if [[ "$CHIPDB" == *chipdb-xc7a200t.bin ]]; then
  pkg=$(dirname "$CHIPDB")/xc7a200tfbg676.bin
  if [ -e "$pkg" ]; then CHIPDB=$(readlink -f "$pkg"); fi
fi
test -f "$CHIPDB"
export CHIPDB YOSYS_XILINX_CELLS CELLS
MODE=${1:-pnr}
if [ "$MODE" = "pack" ]; then
  echo "starting pack (resynth, nextpnr --pack-only, stop after utilisation) CHIPDB=$CHIPDB cells=$CELLS"
  "$ROOT/fpga/run_full.sh" pack
  exit 0
fi
if [ "$MODE" != "pnr" ]; then
  echo "unknown mode: $MODE (use pack or pnr)" >&2
  exit 2
fi
echo "starting pnr (resynth unless REUSE_SYNTH=1; a truncated chip.json is not reused) CHIPDB=$CHIPDB cells=$CELLS"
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
