#!/bin/sh
# Packing study. Writes runs/pack_study and results/pack_study.json.
# Does not read or write runs/fpga/full, and does not start a route.
#
#   fpga/pack_study/run_study.sh rom4
#   fpga/pack_study/run_study.sh rom
#   fpga/pack_study/run_study.sh mem
#   fpga/pack_study/run_study.sh chip
#
# chip is the 2x2: combinational vs sequential dividers, literal 1'b1 vs
# a kept VCC on LUT6_2.I5. It is one Yosys plus one pack at a time.
# The combinational RTL is commit 12ff2f3 (the parent of the seqdiv change).
# Yosys on this machine may not be the 0.62 that produced 130044 and 281221.
# The JSON records the version that actually ran.
set -eu
HERE=$(CDPATH= cd "$(dirname "$0")" && pwd)
ROOT=$(CDPATH= cd "$HERE/../.." && pwd)
MODE=${1:-rom4}
case "$MODE" in
  rom4|rom|mem|chip) ;;
  *) echo "mode must be rom4, rom, mem, or chip" >&2; exit 2 ;;
esac
# The full-model route writes runs/fpga/full. A second nextpnr or a
# full-chip Yosys on the same machine can get that process killed.
if ps -eo args | grep -E '[n]extpnr.*runs/fpga/full|[y]osys.*runs/fpga/full' >/dev/null 2>&1; then
  echo "a tool is still using runs/fpga/full. Not starting $MODE." >&2
  echo "After that process exits, in this checkout:" >&2
  echo "  fpga/pack_study/run_study.sh rom" >&2
  echo "  fpga/pack_study/run_study.sh mem" >&2
  echo "  fpga/pack_study/run_study.sh chip" >&2
  exit 2
fi
OUT=$ROOT/runs/pack_study
case "$OUT" in
  */runs/fpga/full|*/runs/fpga/full/*)
    echo "refusing to touch runs/fpga/full" >&2
    exit 2
    ;;
esac
mkdir -p "$OUT" "$ROOT/results"
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  . "$ROOT/env/openxc7.sh"
fi
CELLS=${YOSYS_XILINX_CELLS:-/usr/share/yosys/xilinx/cells_sim.v}
CHIPDB=${CHIPDB:-}
if [ ! -f "$CELLS" ]; then
  echo "missing $CELLS" >&2
  exit 1
fi
if ! command -v yosys >/dev/null 2>&1; then
  echo "yosys is not on PATH" >&2
  exit 1
fi
if ! command -v nextpnr-xilinx >/dev/null 2>&1 || [ -z "$CHIPDB" ] || [ ! -f "$CHIPDB" ]; then
  echo "nextpnr-xilinx or CHIPDB is missing. Synthesis can still be prepared; pack will not start." >&2
  echo "CHIPDB=$CHIPDB" >&2
  exit 1
fi
PY=${PYTHON:-python3}
COMBO_SHA=12ff2f3
if git -C "$ROOT" cat-file -e 12ff2f3:fpga/rtl/chip_core.sv 2>/dev/null; then
  COMBO_SHA=$(git -C "$ROOT" rev-parse 12ff2f3)
fi

note() { printf '%s\n' "$*"; }

# $1 dir  $2 top  $3 extra verilog files (space separated)
synth_one() {
  dir=$1
  top=$2
  shift 2
  mkdir -p "$dir"
  {
    echo "read_verilog -lib $CELLS"
    echo "read_verilog -sv \\"
    for f in "$@"; do
      echo "  $f \\"
    done
    echo "  $CELLS"
    # The library is read twice so a following hierarchy -purge_lib can drop it.
    # The second read is the same file; synth below uses the modules already in.
    echo "hierarchy -check -top $top"
    echo "synth_xilinx -top $top -family xc7"
    echo "hierarchy -check -top $top -purge_lib"
    echo "setattr -mod -unset src"
    echo "setattr -unset src"
    echo "stat"
    echo "write_json $dir/chip.json"
  } > "$dir/synth.ys"
  # Drop the bogus second cells read. Rewrite a clean script.
  {
    echo "read_verilog -lib $CELLS"
    printf 'read_verilog -I %s/fpga/rtl -I %s/fpga/gen -sv' "$ROOT" "$ROOT"
    for f in "$@"; do
      printf ' \\\n  %s' "$f"
    done
    printf '\n'
    echo "hierarchy -check -top $top"
    echo "synth_xilinx -top $top -family xc7"
    echo "hierarchy -check -top $top -purge_lib"
    echo "setattr -mod -unset src"
    echo "setattr -unset src"
    echo "stat"
    echo "write_json $dir/chip.json"
  } > "$dir/synth.ys"
  if [ -f "$dir/chip.json" ] && [ "${REUSE:-0}" = 1 ]; then
    note "reusing $dir/chip.json"
    return 0
  fi
  rm -f "$dir/chip.json" "$dir/yosys.log" "$dir/yosys.time"
  set +e
  /usr/bin/time -v -o "$dir/yosys.time" yosys -q -l "$dir/yosys.log" -s "$dir/synth.ys"
  rc=$?
  set -e
  if ! grep -q "End of script" "$dir/yosys.log" 2>/dev/null; then
    note "yosys failed for $top (exit $rc)"
    return 1
  fi
  if grep -q '^ERROR:' "$dir/yosys.log"; then
    note "yosys ERROR for $top"
    return 1
  fi
  note "synthesized $top (yosys exit $rc)"
}

write_xdc() {
  dir=$1
  top=$2
  csv=${PRJXRAY_DB_DIR:-}/artix7/xc7a200tfbg676-1/package_pins.csv
  if [ ! -f "$csv" ]; then
    echo "missing package pin csv: $csv" >&2
    return 1
  fi
  "$PY" - "$dir/chip.json" "$top" "$csv" "$dir/pins.xdc" << 'PY'
import json, sys
chip, top, csv, dest = sys.argv[1:]
design = json.load(open(chip))
mods = design.get("modules", {})
if top not in mods:
    raise SystemExit(f"{top} not in {chip}")
bits = []
for name, spec in mods[top].get("ports", {}).items():
    width = len(spec.get("bits", []))
    if width <= 1:
        bits.append(name)
    else:
        bits.extend(f"{name}[{i}]" for i in range(width))
ports = bits
pins = []
for line in open(csv):
    if line.startswith("pin,"):
        continue
    parts = line.rstrip("\n").split(",")
    if len(parts) < 5:
        continue
    if parts[4].startswith("IO_"):
        pins.append(parts[0])
if len(ports) > len(pins):
    raise SystemExit(f"{len(ports)} ports and only {len(pins)} IO pins")
lines = [
    "# Package pins from prjxray xc7a200tfbg676-1, first IO_ balls.",
    "# These locate the ports so nextpnr will pack. They are not a board build.",
]
for port, pin in zip(ports, pins):
    lines.append(f"set_property PACKAGE_PIN {pin} [get_ports {{{port}}}]")
    lines.append(f"set_property IOSTANDARD LVCMOS33 [get_ports {{{port}}}]")
open(dest, "w").write("\n".join(lines) + "\n")
print(f"xdc: {len(ports)} ports")
PY
}

pack_one() {
  dir=$1
  xdc=$2
  if [ ! -f "$dir/chip.json" ]; then
    note "no $dir/chip.json"
    return 1
  fi
  if [ ! -f "$xdc" ]; then
    note "no $xdc"
    return 1
  fi
  rm -f "$dir/nextpnr.log" "$dir/pack.time"
  set +e
  /usr/bin/time -v -o "$dir/pack.time" nextpnr-xilinx \
    --chipdb "$CHIPDB" \
    --json "$dir/chip.json" \
    --xdc "$xdc" \
    --placer static \
    --router router2 \
    --pack-only \
    -v \
    -l "$dir/nextpnr.log"
  rc=$?
  set -e
  note "pack $dir exit $rc"
  echo "$rc" > "$dir/pack.exit"
  return 0
}

prepare_roms() {
  src=$ROOT/fpga/gen/weight_rom_lut.sv
  if [ ! -f "$src" ]; then
    echo "missing $src (generate it with fpga/gen_model.py --lut; this script will not rewrite fpga/gen)" >&2
    exit 1
  fi
  mkdir -p "$OUT/src"
  if [ ! -f "$OUT/src/weight_rom_vcc.sv" ]; then
    cp "$src" "$OUT/src/weight_rom_vcc.sv"
  fi
  if [ ! -f "$OUT/src/weight_rom_literal.sv" ]; then
    "$PY" - "$src" "$OUT/src/weight_rom_literal.sv" << 'PY'
import sys
src, dst = sys.argv[1], sys.argv[2]
text = open(src).read()
n_i5 = text.count(".I5(vcc)")
n_vcc = text.count("VCC u_vcc")
if n_i5 != 20480 or n_vcc != 320:
    raise SystemExit(f"unexpected ROM shape: I5 {n_i5}, VCC {n_vcc}")
text = text.replace(".I5(vcc)", ".I5(1'b1)")
lines = []
for line in text.splitlines():
    if "u_vcc" in line or line.strip() == "wire vcc;":
        continue
    lines.append(line)
open(dst, "w").write("\n".join(lines) + "\n")
print(f"literal ROM: dropped {n_vcc} VCC cells, retied {n_i5} I5 pins")
PY
  fi
}

prepare_mem() {
  hex=$ROOT/fpga/gen/weights.hex
  if [ ! -f "$hex" ]; then
    echo "missing $hex" >&2
    exit 1
  fi
  mkdir -p "$OUT/src"
  "$PY" - "$hex" "$OUT/src/weight_rom_mem.sv" << 'PY'
import sys
hexpath, dst = sys.argv[1], sys.argv[2]
open(dst, "w").write(f'''`default_nettype none
// Same port as weight_rom. One trit per address. Not the LUT6_2 netlist.
module weight_rom_dist (
  input  wire [8:0]  macro_i,
  input  wire [10:0] addr,
  output wire [1:0]  trit
);
  (* rom_style = "distributed" *) logic [1:0] mem [0:655359];
  initial $readmemh("{hexpath}", mem);
  assign trit = mem[{{macro_i, addr}}];
endmodule

module weight_rom_bram (
  input  wire [8:0]  macro_i,
  input  wire [10:0] addr,
  output wire [1:0]  trit
);
  (* rom_style = "block" *) logic [1:0] mem [0:655359];
  initial $readmemh("{hexpath}", mem);
  assign trit = mem[{{macro_i, addr}}];
endmodule
`default_nettype wire
''')
print("wrote", dst)
PY
}

prepare_combo_rtl() {
  mkdir -p "$OUT/rtl_combo"
  git -C "$ROOT" show "${COMBO_SHA}:fpga/rtl/chip_core.sv" > "$OUT/rtl_combo/chip_core.sv"
  git -C "$ROOT" show "${COMBO_SHA}:fpga/rtl/q16_sqrt.sv" > "$OUT/rtl_combo/q16_sqrt.sv"
}

run_corner() {
  name=$1
  top=$2
  xdc=$3
  shift 3
  dir=$OUT/$name
  note "---- $name ----"
  synth_one "$dir" "$top" "$@"
  if [ "$xdc" = auto ]; then
    write_xdc "$dir" "$top"
    xdc=$dir/pins.xdc
  fi
  pack_one "$dir" "$xdc"
}

prepare_roms

case "$MODE" in
  rom4)
    run_corner rom4_vcc rom4_vcc auto "$HERE/rom4.sv"
    run_corner rom4_literal rom4_literal auto "$HERE/rom4.sv"
    ;;
  rom)
    run_corner rom_full_vcc weight_rom auto "$OUT/src/weight_rom_vcc.sv"
    run_corner rom_full_literal weight_rom auto "$OUT/src/weight_rom_literal.sv"
    ;;
  mem)
    prepare_mem
    run_corner mem_dist weight_rom_dist auto "$OUT/src/weight_rom_mem.sv"
    run_corner mem_bram weight_rom_bram auto "$OUT/src/weight_rom_mem.sv"
    ;;
  chip)
    prepare_combo_rtl
    SEQ_RTL="$ROOT/fpga/rtl/q16_div.sv $ROOT/fpga/rtl/q16_sqrt.sv $ROOT/fpga/rtl/uart_axis.sv $ROOT/fpga/rtl/chip_core.sv $ROOT/fpga/rtl/chip_top_fpga.sv $ROOT/fpga/rtl/chip_top_fpga_io.sv"
    COMBO_RTL="$OUT/rtl_combo/q16_sqrt.sv $ROOT/fpga/rtl/uart_axis.sv $OUT/rtl_combo/chip_core.sv $ROOT/fpga/rtl/chip_top_fpga.sv $ROOT/fpga/rtl/chip_top_fpga_io.sv"
    # shellcheck disable=SC2086
    CHIP_XDC=$ROOT/fpga/constraints/chip.xdc
    # shellcheck disable=SC2086
    run_corner chip_seq_vcc chip_top_fpga_io "$CHIP_XDC" $SEQ_RTL "$OUT/src/weight_rom_vcc.sv"
    # shellcheck disable=SC2086
    run_corner chip_seq_literal chip_top_fpga_io "$CHIP_XDC" $SEQ_RTL "$OUT/src/weight_rom_literal.sv"
    # shellcheck disable=SC2086
    run_corner chip_combo_vcc chip_top_fpga_io "$CHIP_XDC" $COMBO_RTL "$OUT/src/weight_rom_vcc.sv"
    # shellcheck disable=SC2086
    run_corner chip_combo_literal chip_top_fpga_io "$CHIP_XDC" $COMBO_RTL "$OUT/src/weight_rom_literal.sv"
    ;;
esac

"$PY" "$HERE/collect.py" "$OUT" "$ROOT/results/pack_study.json" "$CHIPDB" "$COMBO_SHA"
note "wrote $ROOT/results/pack_study.json"
