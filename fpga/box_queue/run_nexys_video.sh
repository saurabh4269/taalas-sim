#!/bin/sh
# Place/route chip_top_nexys_video for Digilent Nexys Video (SBG484).
# Requires CHIPDB for xc7a200tsbg484 (not the default FBG676 chipdb).
set -eu
HERE=$(CDPATH= cd "$(dirname "$0")" && pwd)
ROOT=$(CDPATH= cd "$HERE/../.." && pwd)
STAGE=${1:-}
case "$STAGE" in
  list|"")
    printf '%s\n' place route
    exit 0
    ;;
  place|route) ;;
  *) echo "stage must be place or route" >&2; exit 2 ;;
esac
OUT=$ROOT/runs/box_queue/nexys_video
# shellcheck disable=SC1091
. "$HERE/guard.sh"
box_queue_guard "$OUT"
# NEXYS_PNR_ONLY=1 skips the board-smoke gate for place-and-route only. P&R
# programs nothing. Bitstream packing and programming stay behind that gate
# and behind bitstream_init_gate.sh. The skip is logged so receipts show it.
if [ "${NEXYS_PNR_ONLY:-0}" = 1 ]; then
  echo "NEXYS_PNR_ONLY=1: smoke gate skipped for P&R only (no bitstream, no programming)" >&2
elif ! sh "$HERE/check_nexys_smoke_gate.sh"; then
  echo "refusing full Nexys P&R until bringup smoke gate passes" >&2
  exit 3
fi
mkdir -p "$OUT" "$ROOT/results"
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  . "$ROOT/env/openxc7.sh"
fi
CHIPDB_SBG=""
for cand in \
  "${CHIPDB:-}" \
  "${ARTIX7_CHIPDB:-}/xc7a200tsbg484-1.bin" \
  "${ARTIX7_CHIPDB:-}/xc7a200tsbg484.bin"
do
  if [ -n "$cand" ] && [ -f "$cand" ]; then
    case "$cand" in
      *sbg484*) CHIPDB_SBG=$cand; break ;;
    esac
  fi
done
if [ -z "$CHIPDB_SBG" ]; then
  echo "no xc7a200tsbg484 chipdb; build openXC7 SBG484 db or use fpga/vivado/nexys_video.tcl" >&2
  exit 1
fi
export CHIPDB=$CHIPDB_SBG
CELLS=${YOSYS_XILINX_CELLS:-/usr/share/yosys/xilinx/cells_sim.v}
PY=${PYTHON:-python3}
# 9 GiB default; the Nexys headline job may raise this via NEXYS_MEMCAP_KIB
# (12 GiB) only when no other 200T job is running.
MEMCAP_KIB=${NEXYS_MEMCAP_KIB:-${MEMCAP_KIB:-9437184}}
MEMCAP="$ROOT/fpga/box_queue/run_memcap.sh"
ROM=$ROOT/fpga/gen/weight_rom_lut.sv
if [ ! -f "$ROM" ]; then
  "$PY" "$ROOT/fpga/gen_model.py"
fi
if [ "$STAGE" = place ] || [ ! -f "$OUT/chip.json" ]; then
{
  XTRA="$(dirname "$CELLS")/cells_xtra.v"
  echo "read_verilog -lib $CELLS"
  if [ -f "$XTRA" ]; then
    echo "read_verilog -lib $XTRA"
  fi
  # Last source file must not end with a backslash: otherwise the next
  # command (hierarchy) is folded into read_verilog and Yosys errors
  # "Found option, expected arguments" in under a second.
  cat <<YS
read_verilog -I $ROOT/fpga/rtl -I $ROOT/fpga/gen -sv \
  $ROOT/fpga/rtl/q16_div.sv \
  $ROOT/fpga/rtl/q16_sqrt.sv \
  $ROOT/fpga/rtl/uart_axis.sv \
  $ROOT/fpga/rtl/uart_axis_rearm.sv \
  $ROOT/fpga/rtl/board_clk_div.sv \
  $ROOT/fpga/rtl/chip_core.sv \
  $ROOT/fpga/rtl/nexys_clk_shell.sv \
  $ROOT/fpga/rtl/nexys_reset_ctrl.sv \
  $ROOT/fpga/rtl/reset_sync.sv \
  $ROOT/fpga/rtl/chip_top_nexys_video.sv \
  $ROM
chparam -set USE_PROTOCOL_V2 0 chip_top_nexys_video
hierarchy -check -top chip_top_nexys_video
# Yosys 0.71 synth_xilinx always runs abc9 in map_luts (there is no
# -noabc9). The 852315 run was killed at 9 GiB in 11.47 ABC9 while it
# remapped already-kept LUT6_2 INIT cells in wmacro_235 (of 320). ABC9
# would then have mapped chip_core, the same pass that memcapped
# seq_*/combo_*. Stop before map_luts, leave the weight ROM modules
# untouched, and use plain combinational abc (no -dff) on the rest.
synth_xilinx -top chip_top_nexys_video -family xc7 -run begin:map_luts
# Map leftover generic gates (including the 64:1 trit mux inside each
# wmacro) with plain abc. Invert-select already-mapped Xilinx primitives
# so kept LUT6_2 INIT cells are not remade. Do not pass -dff.
select t:LUT6_2 t:LUT6 t:LUT5 t:LUT4 t:LUT3 t:LUT2 t:LUT1 t:VCC t:GND t:INV t:IBUF t:IBUFG t:OBUF t:OBUFT t:BUFG t:FDRE t:FDSE t:FDCE t:FDPE t:CARRY4 t:DSP48E1 t:MUXF7 t:MUXF8 t:XORCY t:MUXCY %n
abc -lut 6
select -clear
clean
techmap -map +/xilinx/lut_map.v -map +/xilinx/cells_map.v -D LUT_WIDTH=6
xilinx_dffopt
opt_lut_ins -tech xilinx
synth_xilinx -top chip_top_nexys_video -family xc7 -run finalize:
write_json $OUT/chip.json
YS
} > "$OUT/synth.ys"
  MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$MEMCAP_KIB" /usr/bin/time -v -o "$OUT/yosys.time" yosys -q -l "$OUT/yosys.log" -s "$OUT/synth.ys"
fi
case "$STAGE" in
  place)
    MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$MEMCAP_KIB" nextpnr-xilinx --chipdb "$CHIPDB" --json "$OUT/chip.json" \
      --xdc "$ROOT/fpga/constraints/nexys_video.xdc" \
      --placer static --router router2 --no-route \
      --write "$OUT/chip_placed.json" --timing-allow-fail -v \
      -l "$OUT/nextpnr-place.log"
    ;;
  route)
    # chip_placed.json already carries the XDC pin constraints that place
    # applied (PACKAGE_PIN/IOSTANDARD on the 4 PAD cells). Passing --xdc
    # again made nextpnr exit 125 in ~10 s: "found multiple properties
    # 'PACKAGE_PIN' for cell 'board_clk'". Route like fpga/run_full.sh
    # STAGE=route: no --xdc, --no-pack --no-place, from a copy of the
    # placed JSON with the saved "router" setting removed so --router
    # router2 applies. Timing constraints stored at place are kept.
    if [ ! -f "$OUT/chip_placed.json" ]; then
      echo "route needs $OUT/chip_placed.json from a finished place stage" >&2
      exit 1
    fi
    if ! grep -q NEXTPNR_BEL "$OUT/chip_placed.json"; then
      echo "$OUT/chip_placed.json has no NEXTPNR_BEL; not a placed netlist" >&2
      exit 1
    fi
    "$PY" - "$OUT/chip_placed.json" "$OUT/chip_route_in.json" << 'PY'
import json, sys
src, dst = sys.argv[1], sys.argv[2]
with open(src) as f:
    design = json.load(f)
def drop_router(obj):
    if not isinstance(obj, dict):
        return
    settings = obj.get("settings")
    if isinstance(settings, dict):
        settings.pop("router", None)
    modules = obj.get("modules")
    if isinstance(modules, dict):
        for module in modules.values():
            drop_router(module)
drop_router(design)
with open(dst, "w") as f:
    json.dump(design, f)
    f.write("\n")
PY
    MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$MEMCAP_KIB" nextpnr-xilinx --chipdb "$CHIPDB" --json "$OUT/chip_route_in.json" \
      --no-pack --no-place \
      --router router2 \
      --write "$OUT/chip_routed.json" --fasm "$OUT/chip.fasm" --timing-allow-fail -v \
      -l "$OUT/nextpnr-route.log"
    ;;
esac