#!/usr/bin/env bash
# Place/route/bitstream only (expects runs/cloud_nexys_video/chip.json).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
WS=${TAALAS_WS:-/home/ubuntu/taalas-ws}
# shellcheck disable=SC1091
source "$WS/openxc7-cloud.sh"
OUT="$ROOT/runs/cloud_nexys_video"
export NEXYS_MEMCAP_KIB=${NEXYS_MEMCAP_KIB:-12582912}
export CHIPDB="${ARTIX7_CHIPDB}/xc7a200tsbg484.bin"
PY=${PYTHON:-$ROOT/.venv/bin/python3}
MEMCAP="$ROOT/fpga/box_queue/run_memcap.sh"
test -f "$OUT/chip.json"

echo "=== place $(date -u +%FT%TZ) ==="
MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$NEXYS_MEMCAP_KIB" \
  /usr/bin/time -v -o "$OUT/nextpnr-place.time" \
  nextpnr-xilinx --chipdb "$CHIPDB" --json "$OUT/chip.json" \
    --xdc "$ROOT/fpga/constraints/nexys_video.xdc" \
    --placer static --router router2 --no-route \
    --write "$OUT/chip_placed.json" --timing-allow-fail -v \
    -l "$OUT/nextpnr-place.log"

echo "=== route $(date -u +%FT%TZ) ==="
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
    --write "$OUT/chip_routed.json" --fasm "$OUT/chip.fasm" --timing-allow-fail -v \
    -l "$OUT/nextpnr-route.log"; then
  route_router="router1"
  MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$NEXYS_MEMCAP_KIB" \
    /usr/bin/time -v -o "$OUT/nextpnr-route.time" \
    nextpnr-xilinx --chipdb "$CHIPDB" --json "$OUT/chip_route_in.json" \
      --no-pack --no-place --router router1 \
      --write "$OUT/chip_routed.json" --fasm "$OUT/chip.fasm" --timing-allow-fail -v \
      -l "$OUT/nextpnr-route.log"
fi

echo "router=$route_router"
PART=xc7a200tsbg484-1
ARTIX=${PRJXRAY_DB_DIR}/artix7
PART_YAML=$(find -L "$PRJXRAY_DB_DIR" -path "*$PART/part.yaml" | head -1)
export VENV_FASM
fasm2frames --part "$PART" --db-root "$ARTIX" "$OUT/chip.fasm" > "$OUT/chip.frames"
xc7frames2bit --part_file "$PART_YAML" --part_name "$PART" \
  --frm_file "$OUT/chip.frames" --output_file "$OUT/chip.bit"
ls -lh "$OUT/chip.bit"
echo "=== pnr done $(date -u +%FT%TZ) ==="