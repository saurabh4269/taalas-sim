#!/usr/bin/env bash
# Synth → place → route → bitgen for Nexys Video fallback board evidence.
# Heavy runs: cloud VM with fpga/restore_box_toolchain.sh or fpga/cloud_nexys_toolchain_install.sh.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
STORAGE=${STORAGE:-bram}
IMAGE=${IMAGE:-t16}
P=${P:-16}
IMPLEMENTATION_SEED=${IMPLEMENTATION_SEED:-7}
CLK_NS=${CLK_NS:-40}
PART=xc7a200tsbg484-1
TOP=nexys_fallback_core
PYTHON=${PYTHON:-python3}
OUT="$ROOT/runs/fpga/nexys_fallback/${IMAGE}_p${P}_${STORAGE}"
mkdir -p "$OUT"

bash "$ROOT/fpga/nexys_fallback/prepare_build.sh"
# shellcheck disable=SC1091
source "$ROOT/fpga/gen/nexys_fallback/build_params.env"

YOSYS_NIX=${YOSYS_NIX:-/workspace/taalas-research/yosys-nix}
if [ -x "$YOSYS_NIX/bin/yosys" ]; then
  export PATH="$YOSYS_NIX/bin:$PATH"
  export YOSYS_DATDIR="$YOSYS_NIX/share/yosys"
  export YOSYS_XILINX_CELLS="$YOSYS_NIX/share/yosys/xilinx/cells_sim.v"
  export YOSYS_XILINX_CELLS_XTRA="$YOSYS_NIX/share/yosys/xilinx/cells_xtra.v"
fi
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
fi
if [ -x "$ROOT/fpga/fasm2frames-wrap" ]; then
  export PATH="$ROOT/env/openxc7-bin:$PATH"
  mkdir -p "$ROOT/env/openxc7-bin"
  ln -sf "$ROOT/fpga/fasm2frames-wrap" "$ROOT/env/openxc7-bin/fasm2frames" 2>/dev/null || true
fi
CHIPDB_BIN="${CHIPDB:-}"
for cand in \
  "${CHIPDB_BIN%/*}/xc7a200tsbg484.bin" \
  "${CHIPDB_BIN%/*}/xc7a200tsbg484-1.bin"; do
  if [ -n "$cand" ] && [ -f "$cand" ]; then
    export CHIPDB="$cand"
    break
  fi
done

if ! command -v nextpnr-xilinx >/dev/null 2>&1 || ! command -v yosys >/dev/null 2>&1; then
  echo "openXC7/Yosys missing; run fpga/cloud_nexys_toolchain_install.sh" >&2
  exit 2
fi
if [ -z "${CHIPDB:-}" ] || [ ! -f "$CHIPDB" ]; then
  echo "SBG484 chipdb missing" >&2
  exit 2
fi
echo "CHIPDB=$CHIPDB yosys=$(yosys -V 2>&1 | head -1)"

# shellcheck disable=SC1091
. "$ROOT/fpga/yosys/xilinx_libs.sh"

"$PYTHON" "$ROOT/fpga/nexys_fallback/write_synth_ys.py" \
  --storage "$STORAGE" --p "$P" --out "$OUT/synth.ys"
JSON_FLAGS=""
if yosys -p 'help write_json' 2>/dev/null | grep -q -- '-noscopeinfo'; then
  JSON_FLAGS="-noscopeinfo"
fi
CHPARAM_LINE="chparam -set P ${FB_P} -set DEPTH ${FB_DEPTH} -set ADDR_W ${FB_ADDR_W} -set STYLE ${FB_STYLE} -set BUILD_ID 32'h${FB_BUILD_ID_HEX} ${TOP}"
{
  awk -v ch="$CHPARAM_LINE" '/^hierarchy -check -top/ { print ch; print; next } { print }' "$OUT/synth.ys"
  echo "hierarchy -check -top ${TOP} -purge_lib"
  echo "setattr -mod -unset src"
  echo "setattr -unset src"
  echo "write_json ${JSON_FLAGS} $OUT/chip.json.partial"
} > "$OUT/synth_ch.ys"

MEMCAP_KIB=${MEMCAP_KIB:-12582912}
MEMCAP="$ROOT/fpga/box_queue/run_memcap.sh"
TIME_WRAP=()
if command -v /usr/bin/time >/dev/null 2>&1; then
  TIME_WRAP=(/usr/bin/time -v -o "$OUT/yosys.time")
fi
MEMCAP_STAMP="$OUT/mem" "$MEMCAP" "$MEMCAP_KIB" "${TIME_WRAP[@]}" \
  yosys -q -l "$OUT/yosys.log" -s "$OUT/synth_ch.ys"

"$PYTHON" "$ROOT/fpga/parse_xilinx_stat.py" --check-netlist "$OUT/chip.json.partial" || {
  echo "chip.json.partial failed parse check" >&2
  exit 1
}
mv -f "$OUT/chip.json.partial" "$OUT/chip.json"
if ! "$PYTHON" "$ROOT/fpga/nexys_fallback/verify_checker_netlist.py" --json "$OUT/chip.json" --top "$TOP"; then
  echo "checker netlist gate failed (L-121)" >&2
  exit 1
fi

XDC="$ROOT/fpga/constraints/nexys_fallback.xdc"
FREQ_MHZ=$("$PYTHON" -c "print(1000.0/float('${CLK_NS%.*}'))")

MEMCAP_STAMP="$OUT/mem" "$MEMCAP" "$MEMCAP_KIB" nextpnr-xilinx \
  --top "$TOP" \
  --chipdb "$CHIPDB" --json "$OUT/chip.json" \
  --xdc "$XDC" \
  --placer static --router router2 --seed "$IMPLEMENTATION_SEED" \
  --freq "$FREQ_MHZ" \
  --timing-allow-fail -v \
  -l "$OUT/nextpnr-route.log" \
  --write "$OUT/chip_routed.json" --fasm "$OUT/chip.fasm"

if [ ! -f "$OUT/chip.fasm" ]; then
  echo "missing FASM after route" >&2
  exit 1
fi

DB_ROOT=${PRJXRAY_DB_DIR:-}
if [ -z "$DB_ROOT" ]; then
  echo "PRJXRAY db dir unset; skip bitgen" >&2
  exit 1
fi
if [ -d "$DB_ROOT/artix7" ]; then
  ARTIX="$DB_ROOT/artix7"
else
  ARTIX="$DB_ROOT"
fi
PART_YAML="$ARTIX/$PART/part.yaml"
if [ ! -f "$PART_YAML" ]; then
  PART_YAML=$(find -L "$DB_ROOT" -path "*/$PART/part.yaml" 2>/dev/null | head -1)
fi
if [ -z "$PART_YAML" ] || [ ! -f "$PART_YAML" ]; then
  echo "missing prjxray part.yaml for $PART under $DB_ROOT" >&2
  exit 1
fi
echo "part.yaml=$PART_YAML"
WRAP_F2F=fasm2frames
if [ -x "$ROOT/fpga/fasm2frames-wrap" ]; then
  WRAP_F2F="$ROOT/fpga/fasm2frames-wrap"
fi
"$WRAP_F2F" --part "$PART" --db-root "$ARTIX" "$OUT/chip.fasm" > "$OUT/chip.frames"
if ! command -v xc7frames2bit >/dev/null 2>&1; then
  echo "xc7frames2bit missing" >&2
  exit 1
fi
xc7frames2bit --part_file "$PART_YAML" --part_name "$PART" \
  --frm_file "$OUT/chip.frames" --output_file "$OUT/${IMAGE}_p${P}_${STORAGE}.bit"

SHA=$($PYTHON -c "import hashlib, pathlib; p=pathlib.Path('$OUT/${IMAGE}_p${P}_${STORAGE}.bit'); print(hashlib.sha256(p.read_bytes()).hexdigest())")
"$PYTHON" "$ROOT/fpga/nexys_fallback/write_receipt.py" \
  --out "$ROOT/results/nexys_fallback_${IMAGE}_p${P}_${STORAGE}.json" \
  --run-dir "$OUT" --storage "$STORAGE" --image "$IMAGE" --p "$P" \
  --sha256 "$SHA" --seed "$IMPLEMENTATION_SEED" --clk-ns "$CLK_NS"
echo "bitstream sha256=${SHA}"