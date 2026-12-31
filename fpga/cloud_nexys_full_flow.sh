#!/usr/bin/env bash
# Full Nexys Video openXC7 synth + place + route + bitstream on cloud VM.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
WS=${TAALAS_WS:-/home/ubuntu/taalas-ws}
# shellcheck disable=SC1091
source "$WS/openxc7-cloud.sh"

OUT="${CLOUD_NEXYS_OUT:-$ROOT/runs/cloud_nexys_video}"
LOG_DIR="${CLOUD_NEXYS_LOG_DIR:-$WS/nexys-flow-logs}"
NEXYS_PNR_THREADS=${NEXYS_PNR_THREADS:-$(nproc)}
PNR_EXTRA=(--threads "$NEXYS_PNR_THREADS")
if [ -n "${NEXYS_IMPL_SEED:-}" ]; then
  PNR_EXTRA+=(--seed "$NEXYS_IMPL_SEED")
fi
mkdir -p "$OUT" "$LOG_DIR" "$ROOT/results"
export NEXYS_PNR_ONLY=1
# 28 GiB RSS+swap cap (15 GiB RAM + 16 GiB swap); measured peaks to ~20.98 GiB before chip.json (L-88).
export NEXYS_MEMCAP_KIB=${NEXYS_MEMCAP_KIB:-29360128}
export CHIPDB="${ARTIX7_CHIPDB}/xc7a200tsbg484.bin"

PY=$PYTHON
# shellcheck disable=SC1091
. "$ROOT/fpga/yosys/xilinx_libs.sh"
ROM="$ROOT/fpga/gen/weight_rom_lut.sv"
export NEXYS_ROM_SV="$ROM"

echo "=== nexys flow $(date -u +%FT%TZ) chipdb=$CHIPDB ===" | tee "$LOG_DIR/flow.log"
export PYTHON="$PY"
bash "$ROOT/fpga/cloud_nexys_prepare.sh"
PY=${PYTHON:-$PY}
export PYTHON="$PY"
bash "$ROOT/fpga/cloud_nexys_campaign_budget.sh"
if ! bash "$ROOT/fpga/cloud_nexys_stop_check.sh"; then
  rc=$?
  echo "cloud_nexys_stop_check failed with exit $rc; aborting flow (ADR-095)" | tee -a "$LOG_DIR/flow.log"
  exit "$rc"
fi

"$PY" "$ROOT/fpga/gen_model.py" --lut
bash "$ROOT/fpga/cloud_nexys_verify_weights.sh"
bash "$ROOT/fpga/bitstream_init_gate.sh" --lut "$ROM"

{
  echo "read_verilog -lib $CELLS_SIM"
  if [ -n "${CELLS_XTRA:-}" ] && [ -f "$CELLS_XTRA" ]; then
    echo "read_verilog -lib $CELLS_XTRA"
  fi
  ROOT=$ROOT NEXYS_ROM_SV="$ROM" bash "$ROOT/fpga/nexys_synth.inc.sh"
  if [ "${NEXYS_USE_LEGACY_UART:-0}" = 1 ]; then
    echo "chparam -set USE_PROTOCOL_V2 0 chip_top_nexys_video"
  fi
  cat <<YS
hierarchy -check -top chip_top_nexys_video
synth_xilinx -top chip_top_nexys_video -family xc7 -run begin:map_luts
select t:LUT6_2 t:LUT6 t:LUT5 t:LUT4 t:LUT3 t:LUT2 t:LUT1 t:VCC t:GND t:INV t:IBUF t:IBUFG t:OBUF t:OBUFT t:BUFG t:FDRE t:FDSE t:FDCE t:FDPE t:CARRY4 t:DSP48E1 t:MUXF7 t:MUXF8 t:XORCY t:MUXCY %n
abc -lut 6
select -clear
clean
techmap -map +/xilinx/lut_map.v -map +/xilinx/cells_map.v -D LUT_WIDTH=6
xilinx_dffopt
opt_lut_ins -tech xilinx
synth_xilinx -top chip_top_nexys_video -family xc7 -run finalize:
hierarchy -check -top chip_top_nexys_video -purge_lib
setattr -mod -unset src
setattr -unset src
stat
write_json $OUT/chip.json
YS
} > "$OUT/synth.ys"

MEMCAP="$ROOT/fpga/box_queue/run_memcap.sh"
MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$NEXYS_MEMCAP_KIB" \
  /usr/bin/time -v -o "$OUT/yosys.time" yosys -q -l "$OUT/yosys.log" -s "$OUT/synth.ys"

bash "$ROOT/fpga/bitstream_init_gate.sh" --json "$OUT/chip.json"

"$PY" - "$OUT/yosys.log" "$OUT/synth_verify.json" <<'PY'
import json, re, sys
from pathlib import Path
log = Path(sys.argv[1]).read_text()
out = {"source": "yosys_log_parse", "label": "synthesis/pre-route"}

def stat_block():
    m = re.search(r"=== chip_top_nexys_video ===(.*?)(?=\n===|\nEnd of script)", log, re.S)
    if not m:
        return {}
    block = m.group(1)
    counts = {}
    for line in block.splitlines():
        parts = line.split()
        if len(parts) >= 2 and parts[-1].isdigit():
            counts[parts[0]] = int(parts[-1])
    return counts

out["cells"] = stat_block()
lut6 = len(re.findall(r"\\bLUT6_2\\b", log))
out["lut6_2_mentions_in_log"] = lut6
# exps_mem LUTRAM check from log
ram32m = out["cells"].get("RAM32M", 0) + out["cells"].get("RAM32X1D", 0)
out["distributed_ram_hint"] = {"RAM32M": out["cells"].get("RAM32M", 0), "RAM32X1D": out["cells"].get("RAM32X1D", 0)}
Path(sys.argv[2]).write_text(json.dumps(out, indent=2) + "\n")
print(json.dumps(out, indent=2))
PY

# LUT6_2 count from JSON (accurate)
"$PY" - "$OUT/chip.json" "$OUT/rom_lut6_count.json" <<'PY'
import json, sys
from pathlib import Path
with open(sys.argv[1]) as f:
    d = json.load(f)

def iter_cells(mod):
    for c in mod.get("cells", {}).values():
        yield c
    for sub in mod.get("modules", {}).values():
        yield from iter_cells(sub)

mods = d.get("modules", {})
top = mods.get("chip_top_nexys_video", d)
lut6 = [c for c in iter_cells(top) if c.get("type") == "LUT6_2"]
exps_ff = 0
exps_ram = 0
for name, c in top.get("cells", {}).items():
    if "u_core" in name and c.get("type") == "chip_core":
        cm = mods.get(c.get("attributes", {}).get("module", ""), {})
        # traverse u_core submodule in full design
        core = mods.get("chip_core", {})
        for cn, cc in core.get("cells", {}).items():
            t = cc.get("type", "")
            if t in ("FDRE", "FDSE", "FDCE", "FDPE"):
                if "exps" in cn.lower():
                    exps_ff += 1
            if t in ("RAM32M", "RAM32X1D", "RAM64M", "RAM128X1D"):
                if "exps" in cn.lower() or "mem" in cn.lower():
                    exps_ram += 1
out = {
    "lut6_2_cells": len(lut6),
    "exps_path_ff_cells_grep": exps_ff,
    "exps_path_ram_cells_grep": exps_ram,
}
Path(sys.argv[2]).write_text(json.dumps(out, indent=2) + "\n")
print(json.dumps(out, indent=2))
PY

echo "=== place ===" | tee -a "$LOG_DIR/flow.log"
MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$NEXYS_MEMCAP_KIB" \
  /usr/bin/time -v -o "$OUT/nextpnr-place.time" \
  nextpnr-xilinx --chipdb "$CHIPDB" --json "$OUT/chip.json" \
    --xdc "$ROOT/fpga/constraints/nexys_video.xdc" \
    --placer static --router router2 --no-route \
    "${PNR_EXTRA[@]}" \
    --write "$OUT/chip_placed.json" --timing-allow-fail -v \
    -l "$OUT/nextpnr-place.log"

"$PY" - "$OUT/chip_placed.json" "$OUT/place_stats.json" <<'PY'
import json, re, sys
from pathlib import Path
text = Path(sys.argv[1]).read_text()
# utilisation lines from nextpnr log are more readable — parse placed json cell types
with open(sys.argv[1]) as f:
    d = json.load(f)

def count_types(mod, tallies):
    for c in mod.get("cells", {}).values():
        t = c.get("type", "")
        tallies[t] = tallies.get(t, 0) + 1
    for sub in mod.get("modules", {}).values():
        count_types(sub, tallies)

t = {}
count_types(d.get("modules", {}).get("chip_top_nexys_video", d), t)
lut = sum(v for k, v in t.items() if k.startswith("LUT"))
ff = sum(v for k, v in t.items() if k.startswith("FD"))
ram = sum(v for k, v in t.items() if "RAMB" in k or k.startswith("RAM32"))
out = {"placed_cell_types": t, "lut_primitives": lut, "ff_primitives": ff, "ram_hint": ram}
Path(sys.argv[2]).write_text(json.dumps(out, indent=2) + "\n")
print(json.dumps(out, indent=2))
PY

grep -E "MHz|Max frequency|slack|SLICE_LUTX|utilisation" "$OUT/nextpnr-place.log" | tail -40 | tee "$OUT/place_timing_snippet.txt" || true

echo "=== route ===" | tee -a "$LOG_DIR/flow.log"
"$PY" - "$OUT/chip_placed.json" "$OUT/chip_route_in.json" << 'PY'
import json, sys
with open(sys.argv[1]) as f:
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
with open(sys.argv[2], "w") as f:
    json.dump(design, f)
    f.write("\n")
PY

route_router="router2"
if ! MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$NEXYS_MEMCAP_KIB" \
  /usr/bin/time -v -o "$OUT/nextpnr-route.time" \
  nextpnr-xilinx --chipdb "$CHIPDB" --json "$OUT/chip_route_in.json" \
    --no-pack --no-place --router router2 \
    "${PNR_EXTRA[@]}" \
    --write "$OUT/chip_routed.json" --fasm "$OUT/chip.fasm" --timing-allow-fail -v \
    -l "$OUT/nextpnr-route.log"; then
  echo "router2 failed; trying router1" | tee -a "$LOG_DIR/flow.log"
  route_router="router1"
  MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$NEXYS_MEMCAP_KIB" \
    /usr/bin/time -v -o "$OUT/nextpnr-route.time" \
    nextpnr-xilinx --chipdb "$CHIPDB" --json "$OUT/chip_route_in.json" \
      --no-pack --no-place --router router1 \
      "${PNR_EXTRA[@]}" \
      --write "$OUT/chip_routed.json" --fasm "$OUT/chip.fasm" --timing-allow-fail -v \
      -l "$OUT/nextpnr-route.log"
fi

grep -E "MHz|Max frequency|slack|Router.*done|overused" "$OUT/nextpnr-route.log" | tail -50 | tee "$OUT/route_timing_snippet.txt" || true

echo "=== bitstream ===" | tee -a "$LOG_DIR/flow.log"
bash "$ROOT/fpga/bitstream_init_gate.sh" --json "$OUT/chip_routed.json"

PART=xc7a200tsbg484-1
if [ -d "$PRJXRAY_DB_DIR/artix7" ]; then
  ARTIX=$PRJXRAY_DB_DIR/artix7
else
  ARTIX=$PRJXRAY_DB_DIR
fi
PART_YAML=$(find -L "$PRJXRAY_DB_DIR" -path "*$PART/part.yaml" | head -1)
test -f "$PART_YAML"
export VENV_FASM
fasm2frames --part "$PART" --db-root "$ARTIX" "$OUT/chip.fasm" > "$OUT/chip.frames"
xc7frames2bit --part_file "$PART_YAML" --part_name "$PART" \
  --frm_file "$OUT/chip.frames" --output_file "$OUT/chip.bit"
ls -lh "$OUT/chip.bit" "$OUT/chip.fasm"

# Receipt JSON (small, for PR / agent store)
"$PY" <<'PY' "$OUT" "$route_router" "$ROOT/results/cloud_nexys_video_receipt.json"
import json, re, subprocess, sys
from pathlib import Path
out = Path(sys.argv[1])
router = sys.argv[2]
root = Path(sys.argv[3])

def read_time(path):
    if not path.is_file():
        return {}
    t = path.read_text()
    m = re.search(r"Elapsed \\(wall clock\\) time.*: ([0-9:]+)", t)
    rss = re.search(r"Maximum resident set size \\(kbytes\\): (\\d+)", t)
    return {"wall": m.group(1) if m else None, "peak_rss_kib": int(rss.group(1)) if rss else None}

def tool_ver(cmd):
    try:
        return subprocess.check_output(cmd, shell=True, text=True, stderr=subprocess.STDOUT).strip().splitlines()[0]
    except Exception:
        return "unverified"

def parse_nextpnr_timing(log_path, label):
    if not log_path.is_file():
        return []
    lines = []
    for ln in log_path.read_text().splitlines():
        if "MHz" in ln or "frequency" in ln.lower() or "slack" in ln.lower():
            lines.append(ln.strip())
    return {"label": label, "log": str(log_path), "snippets": lines[-30:]}

receipt = {
    "design": "chip_top_nexys_video",
    "part": "xc7a200tsbg484-1",
    "board": "Digilent Nexys Video",
    "commit": subprocess.check_output(["git", "-C", str(root), "rev-parse", "HEAD"], text=True).strip(),
    "USE_PROTOCOL_V2": 0,
    "note": "Routed fmax values are nextpnr-timed estimates, not board-measured.",
    "tools": {
        "yosys": tool_ver("yosys -V"),
        "nextpnr": tool_ver("nextpnr-xilinx --version"),
    },
    "runtime": {
        "yosys": read_time(out / "yosys.time"),
        "nextpnr_place": read_time(out / "nextpnr-place.time"),
        "nextpnr_route": read_time(out / "nextpnr-route.time"),
        "router": router,
    },
    "artifacts": {
        "dir": str(out),
        "chip_placed_json": str(out / "chip_placed.json"),
        "chip_routed_json": str(out / "chip_routed.json"),
        "chip_fasm": str(out / "chip.fasm"),
        "chip_bit": str(out / "chip.bit"),
    },
    "timing": {
        "placement_pre_route": parse_nextpnr_timing(out / "nextpnr-place.log", "nextpnr-timed (post-place, pre-route)"),
        "routed": parse_nextpnr_timing(out / "nextpnr-route.log", "nextpnr-timed (post-route)"),
    },
}
for name in ("synth_verify.json", "rom_lut6_count.json", "place_stats.json"):
    p = out / name
    if p.is_file():
        receipt[name.replace(".json", "")] = json.loads(p.read_text())
Path(sys.argv[3]).write_text(json.dumps(receipt, indent=2) + "\n")
print("wrote", sys.argv[3])
PY

cp "$ROOT/results/cloud_nexys_video_receipt.json" /cursor/stores/self/cloud_nexys_video_receipt.json
cp "$OUT/chip.bit" /cursor/stores/self/chip_nexys_video.bit 2>/dev/null || true
echo "=== flow complete $(date -u +%FT%TZ) ===" | tee -a "$LOG_DIR/flow.log"