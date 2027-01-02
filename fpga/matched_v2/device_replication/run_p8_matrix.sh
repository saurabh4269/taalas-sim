#!/usr/bin/env bash
# WP11 Step 2: ten P8 cells (T16 + PR16 × five families) on XC7A100T via WP03 runner + WP02 RC.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT"

# shellcheck disable=SC1091
source "$ROOT/fpga/matched_v2/device_replication/source_toolchain.sh"
export CHIPDB
CHIPDB=$(bash "$ROOT/fpga/matched_v2/device_replication/resolve_chipdb.sh" "${PART_STEM:-xc7a100tcsg324}")
export CHIPDB
export PATH="${YOSYS_NIX:+$YOSYS_NIX/bin:}$PATH"
export MATCHED_CELL_SCRIPT="$ROOT/fpga/matched_v2/device_replication/run_matched_cell_device.sh"
export OPENXC7_ENV="${OPENXC7_ENV:-$ROOT/env/openxc7.sh}"
export PYTHON="${PYTHON:-$ROOT/.venv/bin/python3}"

SOURCE_SHA=${WP02_SOURCE_SHA:-a2707890601b85bfd9ed3d2ec113faa1e48fdaf1}
SOURCE_SHA=$(cd "$ROOT" && git rev-parse "${SOURCE_SHA}^{commit}" 2>/dev/null || echo "$SOURCE_SHA")
OUT_ROOT=${WP11_OUT_ROOT:-$ROOT/results/matched_v2/device_replication/runs/wp02_preaccept}
CANDIDATE_LABEL=${CANDIDATE_LABEL:-pre-acceptance candidate}
SEEDS=${WP11_SEEDS:-7 13 29}
IMAGES=${WP11_IMAGES:-T16 PR16}
FAMILIES=${WP11_FAMILIES:-bram lutram init_p init_s logic}

mkdir -p "$OUT_ROOT"
exec "$PYTHON" "$ROOT/fpga/matched_v2/device_replication/run_p8_matrix.py" \
  --source-sha "$SOURCE_SHA" \
  --out-root "$OUT_ROOT" \
  --candidate-label "$CANDIDATE_LABEL" \
  --seeds $SEEDS \
  --images $IMAGES \
  --families $FAMILIES