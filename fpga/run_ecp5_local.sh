#!/usr/bin/env bash
# Local ECP5 build with the apt tools on this VM (yosys 0.33, nextpnr-ecp5 0.6).
# Does not source env/eda.sh and does not touch runs/physical.
#
# usage: fpga/run_ecp5_local.sh <slice|tile> [freq_mhz]
#   PIPE=1  use the pipelined controller (same module name, FPGA-only)
#
# Proj is intentionally not run here: the 128x256 Yosys job peaks near 12 GB.
# On the box:  PIPE=1 fpga/run_fpga.sh proj 45k 100
set -euo pipefail
B=${1:?slice or tile}
FREQ=${2:-150}
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$HERE/..
PY=${PYTHON:-$ROOT/.venv/bin/python}
if [ ! -x "$PY" ]; then PY=python3; fi
PIPE=${PIPE:-0}
OUT=$ROOT/runs/fpga/local_${B}_25k
if [ "$PIPE" = 1 ]; then OUT=$ROOT/runs/fpga/local_${B}_pipe_25k; fi
mkdir -p "$OUT" "$ROOT/runs/fpga/rtl_cache"
"$PY" "$HERE/gen_rom.py" >/dev/null

GRID=$("$PY" -c "import ankhdjet, pathlib; print(pathlib.Path(ankhdjet.__file__).resolve().parent / '_rtl' / 'grid' / 'cirom_grid_ctrl.sv')")
DIG=$ROOT/runs/fpga/rtl_cache/cirom_dig_ctrl.sv
if [ ! -f "$DIG" ]; then
  curl -fsSL -o "$DIG" \
    https://raw.githubusercontent.com/mpai17/ankhdjet/b9e364327afff441051560daf61434af6e3d95b2/rtl/tt_digital/cirom_dig_ctrl.sv
fi
if [ "$B" = tile ]; then
  if [ "$PIPE" = 1 ]; then CTRL=$HERE/rtl/cirom_dig_ctrl_pipe.sv; else CTRL=$DIG; fi
else
  if [ "$PIPE" = 1 ]; then CTRL=$HERE/rtl/cirom_grid_ctrl_pipe.sv; else CTRL=$GRID; fi
fi

TOP=$HERE/gen/fpga_${B}_top.sv
ROM=$HERE/gen/rom_lut.sv
if [ "$PIPE" = 1 ]; then
  sed -e 's/rom_lut #/rom_lut_pipe #/' -e 's/\.wl(wl)/.clk(clk), .rst_n(rst_n), .wl(wl)/' \
    "$HERE/gen/fpga_${B}_top.sv" > "$OUT/top.sv"
  TOP=$OUT/top.sv
  ROM=$HERE/rtl/rom_lut_pipe.sv
fi
echo "block=$B pipe=$PIPE ctrl=$CTRL rom=$ROM freq=$FREQ out=$OUT"
TIMEBIN=$(command -v time || true)
if [ -z "$TIMEBIN" ] || [ "$TIMEBIN" = "time" ]; then
  sudo apt-get update -qq && sudo apt-get install -y -qq time
  TIMEBIN=/usr/bin/time
fi
"$TIMEBIN" -v -o "$OUT/yosys.time" yosys -q -l "$OUT/yosys.log" -p \
  "read_verilog -sv $CTRL $ROM $TOP; synth_ecp5 -top fpga_${B}_top -json $OUT/${B}.json; stat"
set +e
"$TIMEBIN" -v -o "$OUT/nextpnr.time" nextpnr-ecp5 --25k --package CABGA256 --speed 6 \
  --json "$OUT/${B}.json" --textcfg "$OUT/${B}.cfg" --freq "$FREQ" \
  --lpf-allow-unconstrained --timing-allow-fail --seed 1 --threads 4 \
  --report "$OUT/report.json" -l "$OUT/nextpnr.log"
RC=$?
set -e
echo "nextpnr exit $RC" | tee "$OUT/status.txt"
# ecppack is not installed on this VM; the box flow (fpga/run_fpga.sh) packs the bitstream.
if command -v ecppack >/dev/null 2>&1 && [ -f "$OUT/${B}.cfg" ]; then
  ecppack --compress "$OUT/${B}.cfg" --bit "$OUT/${B}.bit"
  echo "bitstream $(stat -c %s "$OUT/${B}.bit") bytes" | tee -a "$OUT/status.txt"
fi
"$PY" - "$B" "$PIPE" "$OUT" "$FREQ" <<'PY'
import json, re, sys
from pathlib import Path
block, pipe, out, freq = sys.argv[1], sys.argv[2], Path(sys.argv[3]), sys.argv[4]
log = (out / "nextpnr.log").read_text(errors="replace")
def grab(pat, text=log):
    m = re.findall(pat, text)
    return m[-1] if m else None
lut = grab(r"Total LUT4s:\s+(\d+)/(\d+)")
ff = grab(r"TRELLIS_FF:\s+(\d+)/\s*(\d+)")
io = grab(r"TRELLIS_IO:\s+(\d+)/\s*(\d+)")
logic = grab(r"logic LUTs:\s+(\d+)/")
carry = grab(r"carry LUTs:\s+(\d+)/")
fmax = grab(r"Max frequency for clock\s+'[^']+':\s+([0-9.]+)")
target = grab(r"Info: Max frequency for clock.*?\n")  # placeholder, replaced below
# nextpnr 0.6: "Info: Max frequency for clock 'clk': 79.60 MHz (PASS at 50.00 MHz)"
m = re.findall(r"Max frequency for clock\s+'[^']+':\s+([0-9.]+)\s+MHz(?:\s+\((PASS|FAIL) at ([0-9.]+) MHz\))?", log)
ach, met, tgt = (None, None, freq)
if m:
    ach, met, tgt = m[-1][0], m[-1][1], m[-1][2] or freq
rep = {}
rj = out / "report.json"
if rj.exists() and rj.stat().st_size:
    try:
        rep = json.loads(rj.read_text())
    except json.JSONDecodeError:
        rep = {}
fmax_mhz = float(ach) if ach else None
if fmax_mhz is None and isinstance(rep.get("fmax"), dict) and rep["fmax"]:
    f = list(rep["fmax"].values())[0]
    fmax_mhz = round(float(f.get("achieved", 0)), 2)
    tgt = f.get("constraint", freq)
def tv(name, key):
    p = out / name
    if not p.exists():
        return None
    line = next((l for l in p.read_text().splitlines() if key in l), None)
    if not line:
        return None
    return line.split("):")[-1].strip() if "Elapsed" in key else line.split(":")[-1].strip()
row = {
    "block": block,
    "pipe": pipe == "1",
    "device": "LFE5U-25F CABGA256 speed 6",
    "flow": "yosys 0.33 synth_ecp5 -> nextpnr-ecp5 0.6-3build5 (local VM, no ecppack)",
    "comparable_to_published_0_8": False,
    "lut4_total": int(lut[0]) if lut else None,
    "lut4_available": int(lut[1]) if lut else None,
    "lut4_logic": int(logic) if logic else None,
    "lut4_carry": int(carry) if carry else None,
    "trellis_ff": int(ff[0]) if ff else None,
    "trellis_ff_available": int(ff[1]) if ff else None,
    "io_used": int(io[0]) if io else None,
    "target_mhz": float(tgt) if tgt else float(freq),
    "fmax_mhz": round(fmax_mhz, 2) if fmax_mhz is not None else None,
    "timing_met_at_target": (met == "PASS") if met else None,
    "nextpnr_exit": int((out / "status.txt").read_text().split()[-1]) if (out / "status.txt").exists() else None,
    "yosys_wall": tv("yosys.time", "Elapsed"),
    "yosys_peak_rss_kb": tv("yosys.time", "Maximum resident set size"),
    "nextpnr_wall": tv("nextpnr.time", "Elapsed"),
    "nextpnr_peak_rss_kb": tv("nextpnr.time", "Maximum resident set size"),
    "note": (
        "Pipe=1 splits the accumulator, registers the result byte, and uses rom_lut_pipe "
        "(registered wordline plus four registered 16-input bitline ORs). "
        "The *_pipe_acc.json rows are the earlier accumulator-only rebuild. "
        "nextpnr 0.6 on this VM, not the published nextpnr 0.8 rows."
        if pipe == "1" else
        "Combo rom_lut, same rolled chunk as the published ECP5 port. "
        "nextpnr 0.6 on this VM, not the published nextpnr 0.8 rows."
    ),
}
name = f"fpga_{block}_local{'_pipe' if pipe=='1' else ''}.json"
dest = Path(sys.argv[0]).resolve().parent.parent / "results" / name if False else out.parent.parent.parent / "results" / name
# out is runs/fpga/local_... so repo root is out.parents[2]
dest = out.parents[2] / "results" / name
dest.parent.mkdir(exist_ok=True)
dest.write_text(json.dumps(row, indent=2) + "\n")
print(json.dumps(row, indent=2))
PY
