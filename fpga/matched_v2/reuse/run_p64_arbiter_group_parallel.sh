#!/usr/bin/env bash
# Run one shard group's tile×key pairs with limited parallelism (default 2).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
GROUP="${1:?group index 0-15}"
PAR="${2:-2}"
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
elif [ -f "${TAALAS_WS:-/home/ubuntu/taalas-ws}/openxc7-cloud.sh" ]; then
  # shellcheck disable=SC1091
  source "${TAALAS_WS:-/home/ubuntu/taalas-ws}/openxc7-cloud.sh"
fi
export PYTHONPATH="$ROOT${PYTHONPATH:+:$PYTHONPATH}"
WORK_ROOT="$ROOT/results/matched_v2/reuse/p64_arbiter_full"
SHARD_DIR="$WORK_ROOT/shards"
GROUP_DIR="$WORK_ROOT/groups"
LOG_DIR="$WORK_ROOT/logs"
mkdir -p "$SHARD_DIR" "$GROUP_DIR" "$LOG_DIR"
PLAN="$WORK_ROOT/shard_plan.json"
t0=$(date +%s)
mapfile -t PAIRS < <(python3 - "$PLAN" "$GROUP" <<'PY'
import json, sys
plan = json.loads(open(sys.argv[1]).read())
g = int(sys.argv[2])
for tile, key in plan["groups"][g]:
    print(f"{tile}\t{key}")
PY
)
run_one() {
  local tile="$1" key="$2"
  local safe="${tile}_${key}"
  local out="$SHARD_DIR/${safe}.json"
  if python3 -c "import json,sys; d=json.load(open(sys.argv[1])); c=d.get('probe_counts') or {}; sys.exit(0 if int(c.get('n_probes',d.get('n_probes',0)))>=256 and d.get('sample_step',1)==1 else 1)" "$out" 2>/dev/null; then
    echo "skip $safe"
    return 0
  fi
  echo "run $tile $key"
  /usr/bin/time -v -o "$LOG_DIR/group_${GROUP}_${safe}.time" \
    "$ROOT/.venv/bin/python3" -m fpga.matched_v2.reuse.bram_p64_full_arbiter \
    --tile "$tile" --key "$key" --sample-y-step 1 \
    --work "$WORK_ROOT/work/${safe}" \
    --shard-out "$out"
}
export -f run_one
export ROOT WORK_ROOT SHARD_DIR LOG_DIR GROUP
active=0
for pair in "${PAIRS[@]}"; do
  tile="${pair%%	*}"
  key="${pair#*	}"
  while [ "$active" -ge "$PAR" ]; do
    wait -n 2>/dev/null || wait
    active=$((active - 1))
  done
  run_one "$tile" "$key" &
  active=$((active + 1))
done
wait
GROUP_OUT="$GROUP_DIR/group_$(printf '%02d' "$GROUP").json"
export GROUP_OUT GROUP t0
python3 - <<'PY'
import json, re, sys, time
from datetime import datetime, timezone
from pathlib import Path

group_out, gi, t0 = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
plan = json.loads(Path("results/matched_v2/reuse/p64_arbiter_full/shard_plan.json").read_text())
paths = []
for tile, key in plan["groups"][gi]:
    paths.append(Path("results/matched_v2/reuse/p64_arbiter_full/shards") / f"{tile}_{key}.json")
pat = re.compile(r"^(?P<tile>BRAM_R_X\d+Y\d+)_(?P<key>INITP?_[0-9A-F]{2})\.json$")

def load_shard(p: Path) -> dict:
    doc = json.loads(p.read_text())
    m = pat.match(p.name)
    if m:
        doc.setdefault("tile", m.group("tile"))
        doc.setdefault("key", m.group("key"))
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
    "shard_paths": [str(p) for p in paths],
    "shards": shards,
    "totals": totals,
    "wall_s": time.time() - t0,
}
Path(group_out).write_text(json.dumps(doc, indent=2) + "\n")
print(json.dumps(totals, indent=2))
print(f"Wrote {group_out}")
PY
echo "GROUP_${GROUP}_DONE"