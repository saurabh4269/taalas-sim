#!/usr/bin/env bash
# Full-model xc7a200t flow.
#   fpga/run_xc7_box.sh pack   resynth, nextpnr --pack-only, stop after SLICE_LUTX
#   fpga/run_xc7_box.sh        place, route, and write the bitstream (4 layers)
#   fpga/run_xc7_box.sh slice  place and route layer 0 only (80 of 320 macros)
#   LAYERS=2 fpga/run_xc7_box.sh slice
#                              first two layers (160 macros)
# PLACER=sa|heap|static (default static). ROUTER=router1|router2 (default router2).
# PN_TIMEOUT=10h stops each nextpnr. STAGE=place writes chip_placed.json and
# stops. STAGE=route routes that file. CLK_NS=40 uses a 40 ns clock for this run.
# Place the full model only after pack reports SLICE_LUTX under 100% (L-30, L-31).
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
# PLACER is sa, heap, or static. Default static. PN_TIMEOUT (default 10h)
# stops nextpnr and logs a failure. LAYERS=1 or 2 is the slice (see slice).
export PLACER="${PLACER:-static}"
export ROUTER="${ROUTER:-router2}"
export PN_TIMEOUT="${PN_TIMEOUT:-10h}"
export STAGE="${STAGE:-all}"

MODE=${1:-pnr}
case "$MODE" in
  slice)
    export LAYERS="${2:-${LAYERS:-1}}"
    ;;
  pack|pnr)
    export LAYERS="${LAYERS:-4}"
    ;;
  *)
    echo "unknown mode: $MODE (use pack, pnr, or slice)" >&2
    exit 2
    ;;
esac
case "$LAYERS" in
  1|2|3|4) ;;
  *) echo "LAYERS must be 1, 2, 3, or 4" >&2; exit 2 ;;
esac
if [ "$MODE" = slice ] && [ "$LAYERS" = 4 ]; then
  echo "slice is 1, 2, or 3 layers. The 4-layer run is: fpga/run_xc7_box.sh" >&2
  exit 2
fi
if [ "$LAYERS" = 4 ]; then
  export FPGA_RUN="${FPGA_RUN:-full}"
else
  export FPGA_RUN="${FPGA_RUN:-slice${LAYERS}}"
fi
echo "PLACER=$PLACER ROUTER=$ROUTER STAGE=$STAGE PN_TIMEOUT=$PN_TIMEOUT CLK_NS=${CLK_NS:-11.111} LAYERS=$LAYERS FPGA_RUN=$FPGA_RUN CHIPDB=$CHIPDB"
if [ "$LAYERS" != 4 ]; then
  echo "this run is ${LAYERS} of 4 layers ($((LAYERS * 80)) of 320 ROM macros). It is not the bit-exact 4-layer model."
fi

if [ "$MODE" = pack ]; then
  echo "starting pack (resynth, nextpnr --pack-only, stop after utilisation) cells=$CELLS"
  "$ROOT/fpga/run_full.sh" pack
  exit 0
fi
if [ "$MODE" = pnr ] && [ "$LAYERS" = 4 ]; then
  echo "starting full-model pnr (resynth unless REUSE_SYNTH=1; a truncated chip.json is not reused) cells=$CELLS"
else
  echo "starting slice pnr into runs/fpga/$FPGA_RUN cells=$CELLS"
fi
"$ROOT/fpga/run_full.sh" pnr
if [ "$STAGE" = place ]; then
  echo "placement only. No bitstream. Route later with STAGE=route (same LAYERS and FPGA_RUN)."
  exit 0
fi

O=$ROOT/runs/fpga/$FPGA_RUN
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

if [ -f "$O/chip_routed.json" ]; then
  sh "$ROOT/fpga/bitstream_init_gate.sh" --json "$O/chip_routed.json"
elif [ -f "$O/chip.json" ]; then
  sh "$ROOT/fpga/bitstream_init_gate.sh" --json "$O/chip.json"
elif [ -f "$ROOT/fpga/gen/weight_rom_lut.sv" ]; then
  sh "$ROOT/fpga/bitstream_init_gate.sh" --lut "$ROOT/fpga/gen/weight_rom_lut.sv"
else
  echo "refusing bitstream: no netlist or weight_rom_lut.sv for INIT digest gate" >&2
  exit 3
fi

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
echo "xc7a200t pnr+bitstream ok LAYERS=$LAYERS FPGA_RUN=$FPGA_RUN"
