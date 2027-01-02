#!/usr/bin/env bash
# Run one P64 full-arbiter shard group (four tile×key pairs from shard_plan.json).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
WS=${TAALAS_WS:-/home/ubuntu/taalas-ws}
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
elif [ -f "$WS/openxc7-cloud.sh" ]; then
  # shellcheck disable=SC1091
  source "$WS/openxc7-cloud.sh"
else
  echo "openXC7 env missing (expected $ROOT/env/openxc7.sh)" >&2
  exit 1
fi
export PYTHONPATH="$ROOT${PYTHONPATH:+:$PYTHONPATH}"
GROUP=${1:?group index 0-15}
WORK_ROOT="$ROOT/results/matched_v2/reuse/p64_arbiter_full"
SHARD_DIR="$WORK_ROOT/shards"
GROUP_DIR="$WORK_ROOT/groups"
LOG_DIR="$WORK_ROOT/logs"
mkdir -p "$SHARD_DIR" "$GROUP_DIR" "$LOG_DIR"
PLAN="$WORK_ROOT/shard_plan.json"
mapfile -t PAIRS < <(python3 - "$PLAN" "$GROUP" <<'PY'
import json, sys
plan = json.loads(open(sys.argv[1]).read())
g = int(sys.argv[2])
for tile, key in plan["groups"][g]:
    print(f"{tile}\t{key}")
PY
)
if [ "${#PAIRS[@]}" -ne 4 ]; then
  echo "expected 4 shard pairs, got ${#PAIRS[@]}" >&2
  exit 1
fi
t0=$(date +%s)
shards_json=()
for pair in "${PAIRS[@]}"; do
  tile=${pair%%$'\t'*}
  key=${pair#*$'\t'}
  safe=$(echo "${tile}_${key}" | tr '/' '_')
  out="$SHARD_DIR/${safe}.json"
  echo "=== shard $tile $key -> $out ==="
  /usr/bin/time -v -o "$LOG_DIR/group_${GROUP}_${safe}.time" \
    "$ROOT/.venv/bin/python3" -m fpga.matched_v2.reuse.bram_p64_full_arbiter \
    --tile "$tile" --key "$key" --sample-y-step 1 \
    --work "$WORK_ROOT/work/${safe}" \
    --shard-out "$out"
  shards_json+=("$out")
done
GROUP_OUT="$GROUP_DIR/group_$(printf '%02d' "$GROUP").json"
export GROUP_OUT GROUP SHARDS="${shards_json[*]}"
python3 - "$GROUP_OUT" "$GROUP" "$t0" "${shards_json[@]}" <<'PY'
import json, sys, time
from datetime import datetime, timezone
from pathlib import Path

group_out, gi, t0 = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
paths = sys.argv[4:]
import re

pat = re.compile(r"^(?P<tile>BRAM_R_X\\d+Y\\d+)_(?P<key>INITP?_[0-9A-F]{2})\\.json$")

def load_shard(p: str) -> dict:
    doc = json.loads(Path(p).read_text())
    m = pat.match(Path(p).name)
    if m:
        doc["tile"] = m.group("tile")
        doc["key"] = m.group("key")
    return doc

shards = [load_shard(p) for p in paths]
totals = {"n_probes": 0, "agree_learned": 0, "agree_indep_routed_convention": 0, "agree_indep_internal": 0}
for s in shards:
    c = s.get("probe_counts") or {}
    for k in totals:
        totals[k] += int(c.get(k, 0))
doc = {
    "schema": "p64_arbiter_shard_group_v1",
    "group_index": gi,
    "sample_y_step": 1,
    "label": "measured_eda",
    "generated_at": datetime.now(timezone.utc).isoformat(),
    "shard_paths": paths,
    "shards": shards,
    "totals": totals,
    "wall_s": time.time() - t0,
}
Path(group_out).parent.mkdir(parents=True, exist_ok=True)
Path(group_out).write_text(json.dumps(doc, indent=2) + "\n")
print(json.dumps(totals, indent=2))
print(f"Wrote {group_out}")
PY
echo "GROUP_${GROUP}_DONE"