#!/usr/bin/env bash
# Synthesize the whole 4-layer model for a Xilinx 7-series part.
#
#   fpga/run_full.sh            # chip_top_fpga, synth_xilinx -noiopad
#                               # writes results/fpga_full_synth.json
#   fpga/run_full.sh stat       # re-read an existing yosys.log
#   CHIPDB=... fpga/run_full.sh pnr
#                               # chip_top_fpga_io, IO buffers on, then nextpnr
#   CHIPDB=... fpga/run_full.sh pack
#                               # same synth, then nextpnr --pack-only.
#                               # Prints SLICE_LUTX and stops. Does not place.
#
# -noiopad skips IBUF/OBUF. nextpnr-xilinx then errors with
# "IO port '...' is missing an IO buffer". The pnr mode therefore
# resynthesizes without -noiopad and will not reuse a -noiopad netlist.
# A chip.json that does not parse is not stamped and is not reused.
# Place-and-route needs nextpnr-xilinx and a chipdb. This VM has neither.
#
# The packed ROM is weight_rom_lut.sv (one LUT6_2 per 32 ternary weights).
# Verilator uses weight_rom_mem.sv instead; do not pass both.
set -euo pipefail
# Line-buffer this process and its children. A redirect to a file is fully
# buffered otherwise, and the 00:30 IST step log stopped at one 4096-byte block.
if [ -z "${TAALAS_LINEBUF:-}" ] && command -v stdbuf >/dev/null 2>&1; then
  export TAALAS_LINEBUF=1
  exec stdbuf -oL -eL "$0" "$@"
fi
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$HERE/..
MODE=${1:-synth}
case "$MODE" in
  synth|stat|pnr|pack) ;;
  *) echo "unknown mode: $MODE" >&2; exit 2 ;;
esac
OUT=$ROOT/runs/fpga/full
mkdir -p "$OUT" "$ROOT/results"
PY=${PYTHON:-$ROOT/.venv/bin/python}
if [ ! -x "$PY" ]; then PY=python3; fi
if [ "$MODE" != "stat" ]; then
"$PY" "$HERE/gen_model.py" --lut
fi

CELLS=${YOSYS_XILINX_CELLS:-/usr/share/yosys/xilinx/cells_sim.v}
if [ ! -f "$CELLS" ]; then
  echo "missing $CELLS" >&2
  exit 1
fi

if [ "$MODE" = "pnr" ] || [ "$MODE" = "pack" ]; then
  TOP=chip_top_fpga_io
  PADFLAG=""
  # seqdiv: the Q16 dividers are sequential. An older stamp must not
  # reuse the 01:37 IST netlist (208% SLICE_LUTX).
  PADSTAMP=iopad-seqdiv
  if [ "$MODE" = "pack" ]; then
    DEST=$ROOT/results/fpga_full_shrunk_synth.json
  else
    DEST=$ROOT/results/fpga_full_pnr_synth.json
  fi
else
  TOP=chip_top_fpga
  PADFLAG="-noiopad"
  PADSTAMP=noiopad
  DEST=$ROOT/results/fpga_full_synth.json
fi
STAMP="$TOP $PADSTAMP"
PARTIAL=$OUT/chip.json.partial

note() {
  # stderr, so a command substitution never swallows the line.
  printf '%s %s\n' "$(date '+%F %T')" "$*" | tee -a "$OUT/status.log" >&2
}

# /usr/bin/time -v -o opens the file at the start and writes it at the end.
# On the 00:30 IST run the .time files stayed empty and, under set -e, that
# non-zero status aborted the script after a successful yosys. An empty time
# file is a warning. Yosys success is the log, not the time file.
run_timed() {
  local tfile=$1
  shift
  local rc=0
  set +e
  if [ -x /usr/bin/time ]; then
    if command -v stdbuf >/dev/null 2>&1; then
      /usr/bin/time -v -o "$tfile" stdbuf -oL -eL "$@"
    else
      /usr/bin/time -v -o "$tfile" "$@"
    fi
    rc=$?
  else
    "$@"
    rc=$?
  fi
  set -e
  if [ ! -s "$tfile" ]; then
    note "warning: $tfile is empty (wrapper exit $rc); continuing from the tool log"
  fi
  TIMED_RC=$rc
}

netlist_ok() {
  local msg rc
  set +e
  msg=$("$PY" "$HERE/parse_xilinx_stat.py" --check-netlist "$1" 2>&1)
  rc=$?
  set -e
  note "$msg"
  return "$rc"
}

if [ "$MODE" = "synth" ] || [ "$MODE" = "pnr" ] || [ "$MODE" = "pack" ]; then
  # No -compat-int: it writes 32-bit LUT5 INIT as plain ints, and nextpnr-xilinx
  # rejects values >= 2^31 ("out-of-range integer parameter"). See L-28.
  JSON_FLAGS=""
  # -noscopeinfo exists on Yosys 0.62 and is absent on 0.33. $scopeinfo
  # cells are not placeable primitives.
  if yosys -p 'help write_json' 2>/dev/null | grep -q -- '-noscopeinfo'; then
    JSON_FLAGS="$JSON_FLAGS -noscopeinfo"
  fi
  note "write_json flags: $JSON_FLAGS"

cat > "$OUT/synth.ys" <<EOF
read_verilog -lib $CELLS
read_verilog -I $HERE/rtl -I $HERE/gen -sv \\
  $HERE/rtl/q16_div.sv \\
  $HERE/rtl/q16_sqrt.sv \\
  $HERE/rtl/uart_axis.sv \\
  $HERE/rtl/chip_core.sv \\
  $HERE/rtl/chip_top_fpga.sv \\
  $HERE/rtl/chip_top_fpga_io.sv \\
  $HERE/gen/weight_rom_lut.sv
hierarchy -check -top $TOP
synth_xilinx -top $TOP -family xc7 $PADFLAG
# Drop unused cells_sim.v blackboxes. write_json otherwise dumps that
# library, and src attributes point at lut_map.v (where the 00:30 IST
# chip.json was cut off).
hierarchy -check -top $TOP -purge_lib
setattr -mod -unset src
setattr -unset src
stat
write_json $JSON_FLAGS $PARTIAL
EOF

  HAVE=$(cat "$OUT/synth.stamp" 2>/dev/null || true)
  if [ "${REUSE_SYNTH:-0}" = 1 ] && [ "$HAVE" = "$STAMP" ] && netlist_ok "$OUT/chip.json"; then
    note "reusing $OUT/chip.json ($STAMP)"
  else
    if [ "${REUSE_SYNTH:-0}" = 1 ]; then
      note "not reusing $OUT/chip.json (stamp '${HAVE:-none}' != '$STAMP', or the file does not parse); resynthesizing"
    fi
    rm -f "$OUT/synth.stamp" "$PARTIAL" "$OUT/yosys.log"
    if [ -e "$OUT/stat.json" ] && [ ! -s "$OUT/stat.json" ]; then
      rm -f "$OUT/stat.json"
    fi
    run_timed "$OUT/yosys.time" yosys -q -l "$OUT/yosys.log" -s "$OUT/synth.ys"
    yrc=$TIMED_RC
    if [ ! -f "$OUT/yosys.log" ] || ! grep -q "End of script" "$OUT/yosys.log"; then
      note "yosys did not finish (wrapper exit ${yrc:-unknown})"
      exit 1
    fi
    if grep -q '^ERROR:' "$OUT/yosys.log"; then
      note "yosys log contains ERROR (wrapper exit ${yrc:-unknown})"
      exit 1
    fi
    if [ "${yrc:-1}" -ne 0 ]; then
      note "warning: yosys wrapper exit $yrc but the log finished with no ERROR; continuing"
    fi
    if [ -e "$OUT/stat.json" ] && [ ! -s "$OUT/stat.json" ]; then
      note "warning: stat.json is empty; cell counts come from yosys.log"
    fi
    if ! netlist_ok "$PARTIAL"; then
      note "refusing to stamp or place a truncated netlist"
      exit 1
    fi
    mv "$PARTIAL" "$OUT/chip.json"
    stamp_tmp=$(mktemp "$OUT/synth.stamp.XXXXXX")
    printf '%s\n' "$STAMP" > "$stamp_tmp"
    mv "$stamp_tmp" "$OUT/synth.stamp"
    note "stamped $STAMP"
  fi
fi

if [ "$MODE" = "stat" ] && grep -q 'chip_top_fpga_io' "$OUT/yosys.log"; then
  DEST=$ROOT/results/fpga_full_pnr_synth.json
  TOP=chip_top_fpga_io
  PADSTAMP=iopad
fi

"$PY" "$HERE/parse_xilinx_stat.py" "$OUT" "$DEST" "$TOP" "$PADSTAMP"

if [ "$MODE" = "pack" ]; then
  if ! command -v nextpnr-xilinx >/dev/null 2>&1; then
    echo "nextpnr-xilinx is not on PATH" >&2
    exit 2
  fi
  if [ -z "${CHIPDB:-}" ] || [ ! -f "$CHIPDB" ]; then
    echo "set CHIPDB to the xc7a200tfbg676 chipdb" >&2
    exit 2
  fi
  if ! netlist_ok "$OUT/chip.json"; then
    note "not starting nextpnr"
    exit 1
  fi
  note "starting nextpnr-xilinx --pack-only (no place)"
  run_timed "$OUT/nextpnr.time" nextpnr-xilinx \
    --chipdb "$CHIPDB" \
    --xdc "$HERE/constraints/chip.xdc" \
    --json "$OUT/chip.json" \
    --pack-only \
    -l "$OUT/nextpnr.log"
  nrc=$TIMED_RC
  note "nextpnr wrapper exit ${nrc:-unknown}; log $OUT/nextpnr.log"
  set +e
  "$PY" "$HERE/parse_xilinx_stat.py" --pack-log "$OUT/nextpnr.log" "$OUT/pack_util.json"
  prc=$?
  set -e
  if [ "$prc" -eq 0 ] && [ "${nrc:-1}" -eq 0 ]; then
    note "SLICE_LUTX is under 100%. This command does not place."
    note "place only now, reusing this netlist: REUSE_SYNTH=1 $ROOT/fpga/run_xc7_box.sh"
    exit 0
  fi
  if [ "$prc" -eq 3 ]; then
    note "SLICE_LUTX is not under 100%. Do not place."
    exit 3
  fi
  note "no SLICE_LUTX utilisation line; nextpnr exit ${nrc:-unknown}"
  exit "${nrc:-1}"
fi

if [ "$MODE" != "pnr" ]; then
  if command -v nextpnr-xilinx >/dev/null 2>&1 && [ -n "${CHIPDB:-}" ]; then
    echo "nextpnr-xilinx is installed; rerun: CHIPDB=$CHIPDB $0 pnr"
  else
    echo "synthesis only. Place and route on the box:"
    echo "  CHIPDB=/path/to/xc7a200tfbg676-1.bin fpga/run_full.sh pnr"
  fi
  exit 0
fi

if ! command -v nextpnr-xilinx >/dev/null 2>&1; then
  echo "nextpnr-xilinx is not on PATH. Install the openXC7 nextpnr and a chipdb, then:" >&2
  echo "  CHIPDB=/path/to/xc7a200tfbg676-1.bin fpga/run_full.sh pnr" >&2
  exit 2
fi
if [ -z "${CHIPDB:-}" ] || [ ! -f "$CHIPDB" ]; then
  echo "set CHIPDB to the xc7a200t chipdb file" >&2
  exit 2
fi
if ! netlist_ok "$OUT/chip.json"; then
  note "not starting nextpnr"
  exit 1
fi
note "starting nextpnr-xilinx"
run_timed "$OUT/nextpnr.time" nextpnr-xilinx \
  --chipdb "$CHIPDB" \
  --xdc "$HERE/constraints/chip.xdc" \
  --json "$OUT/chip.json" \
  --fasm "$OUT/chip.fasm" \
  --write "$OUT/chip_routed.json" \
  --timing-allow-fail \
  -l "$OUT/nextpnr.log"
nrc=$TIMED_RC
note "nextpnr wrapper exit ${nrc:-unknown}; log $OUT/nextpnr.log"
if [ "${nrc:-1}" -ne 0 ]; then
  exit "$nrc"
fi
