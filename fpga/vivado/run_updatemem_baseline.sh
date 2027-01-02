#!/usr/bin/env bash
# Timed AMD updatemem baseline on matched BRAM OOC designs (P=8, P=64).
# Requires: Vivado impl artifacts (.bit + .mmi), updatemem on PATH, B2Q/T16 weight MEM file.
# Records 5 outer wall-clock reps per design (fresh updatemem process each rep).
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"

REPS=${UPDATEMEM_REPS:-5}
OUT_JSON=${UPDATEMEM_OUT:-results/matched_v2/reuse/vivado_updatemem_timed.json}
LABEL=${UPDATEMEM_LABEL:-vivado_timed}

if ! command -v updatemem >/dev/null 2>&1; then
  echo "ERROR: updatemem not on PATH (source Vivado settings64.sh)" >&2
  exit 127
fi

BIT_P8=${UPDATEMEM_BIT_P8:-}
MMI_P8=${UPDATEMEM_MMI_P8:-}
DATA_P8=${UPDATEMEM_DATA_P8:-}
BIT_P64=${UPDATEMEM_BIT_P64:-}
MMI_P64=${UPDATEMEM_MMI_P64:-}
DATA_P64=${UPDATEMEM_DATA_P64:-}

if [[ -z "$BIT_P8" || -z "$MMI_P8" || -z "$DATA_P8" ]]; then
  echo "Set UPDATEMEM_BIT_P8, UPDATEMEM_MMI_P8, UPDATEMEM_DATA_P8 (and P64 vars)." >&2
  echo "See docs/matched_v2/vendor_updatemem_baseline.md" >&2
  exit 2
fi

append_row() {
  local key=$1 p=$2
  shift 2
  python3 - "$OUT_JSON" "$key" "$p" "$LABEL" "$@" <<'PY'
import json
import statistics
import sys
from pathlib import Path

out, key, p, label = sys.argv[1:5]
samples = [float(x) for x in sys.argv[5:]]
path = Path(out)
doc = json.loads(path.read_text()) if path.is_file() else {"schema": "vivado_updatemem_timed_v1", "rows": []}
doc.setdefault("rows", []).append(
    {
        "design": key,
        "p": int(p),
        "label": label,
        "reps": len(samples),
        "samples_s": samples,
        "mean_s": round(statistics.mean(samples), 4),
        "min_s": round(min(samples), 4),
        "max_s": round(max(samples), 4),
    }
)
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text(json.dumps(doc, indent=2) + "\n")
PY
}

run_reps() {
  local key=$1 bit=$2 mmi=$3 data=$4 p=$5
  local samples=() i outbit start end wall
  for ((i = 0; i < REPS; i++)); do
    outbit=$(mktemp --suffix=.bit)
    start=$(date +%s.%N)
    updatemem -meminfo "$mmi" -data "$data" -bit "$bit" -out "$outbit" >/dev/null
    end=$(date +%s.%N)
    wall=$(python3 -c "print(round(float('$end') - float('$start'), 4))")
    samples+=("$wall")
    rm -f "$outbit"
  done
  append_row "$key" "$p" "${samples[@]}"
}

echo '{"schema":"vivado_updatemem_timed_v1","recorded_at_utc":null,"rows":[]}' >"$OUT_JSON"

run_reps "T16_OP_bram_P8" "$BIT_P8" "$MMI_P8" "$DATA_P8" 8
if [[ -n "${BIT_P64:-}" && -n "${MMI_P64:-}" && -n "${DATA_P64:-}" ]]; then
  run_reps "T16_OP_bram_P64" "$BIT_P64" "$MMI_P64" "$DATA_P64" 64
fi

python3 -c "
import json
from datetime import datetime, timezone
from pathlib import Path
p = Path('$OUT_JSON')
doc = json.loads(p.read_text())
doc['recorded_at_utc'] = datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace('+00:00', 'Z')
p.write_text(json.dumps(doc, indent=2) + '\n')
"
echo "Wrote $OUT_JSON"