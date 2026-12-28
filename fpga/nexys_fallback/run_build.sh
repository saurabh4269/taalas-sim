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
TOP=nexys_fallback_board
PYTHON=${PYTHON:-python3}
OUT="$ROOT/runs/fpga/nexys_fallback/${IMAGE}_p${P}_${STORAGE}"
mkdir -p "$OUT"

bash "$ROOT/fpga/nexys_fallback/prepare_build.sh"
# shellcheck disable=SC1091
source "$ROOT/fpga/gen/nexys_fallback/build_params.env"

if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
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

if ! command -v nextpnr-xilinx >/dev/null 2>&1 || [ -z "${CHIPDB:-}" ] || [ ! -f "$CHIPDB" ]; then
  echo "openXC7 missing (nextpnr-xilinx or SBG484 chipdb); implementation unverified on this host" >&2
  echo "run fpga/cloud_nexys_toolchain_install.sh then retry" >&2
  exit 0
fi

# shellcheck disable=SC1091
. "$ROOT/fpga/yosys/xilinx_libs.sh"

"$PYTHON" "$ROOT/fpga/nexys_fallback/write_synth_ys.py" \
  --storage "$STORAGE" --p "$P" --out "$OUT/synth.ys"
{
  cat "$OUT/synth.ys"
  echo "chparam -set P ${FB_P} -set DEPTH ${FB_DEPTH} -set ADDR_W ${FB_ADDR_W} -set STYLE ${FB_STYLE} -set BUILD_ID ${FB_BUILD_ID} ${TOP}"
} > "$OUT/synth_ch.ys"

MEMCAP_KIB=${MEMCAP_KIB:-12582912}
MEMCAP="$ROOT/fpga/box_queue/run_memcap.sh"
TIME_WRAP=()
if command -v /usr/bin/time >/dev/null 2>&1; then
  TIME_WRAP=(/usr/bin/time -v -o "$OUT/yosys.time")
fi
MEMCAP_STAMP="$OUT/mem" "$MEMCAP" "$MEMCAP_KIB" "${TIME_WRAP[@]}" \
  yosys -q -l "$OUT/yosys.log" -s "$OUT/synth_ch.ys"

XDC="$ROOT/fpga/constraints/nexys_fallback.xdc"
FREQ_MHZ=$("$PYTHON" -c "print(1000.0/float('${CLK_NS%.*}'))")

MEMCAP_STAMP="$OUT/mem" "$MEMCAP" "$MEMCAP_KIB" nextpnr-xilinx \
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

ARTIX=${PRJXRAY_DB_DIR:-${ARTIX7_DB_DIR:-}}
if [ -z "$ARTIX" ]; then
  echo "PRJXRAY db dir unset; skip bitgen" >&2
  exit 1
fi
PART_YAML="$ARTIX/${PART}-Package-rgb4.yaml"
if command -v fasm2frames >/dev/null 2>&1; then
  fasm2frames --part "$PART" --db-root "$ARTIX" "$OUT/chip.fasm" > "$OUT/chip.frames"
else
  echo "fasm2frames missing" >&2
  exit 1
fi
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