#!/usr/bin/env bash
# Run all P64 arbiter (tile,key) shards with limited parallelism (measured_eda).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$ROOT"
source /home/ubuntu/taalas-ws/openxc7-cloud.sh 2>/dev/null || true
SHARD_DIR="$ROOT/results/matched_v2/reuse/p64_arbiter_full/shards"
mkdir -p "$SHARD_DIR"
PLAN="$ROOT/results/matched_v2/reuse/p64_arbiter_full/shard_plan.json"
PAR="${1:-1}"
run_one() {
  local tile="$1" key="$2"
  local safe="${tile}_${key}"
  local out="$SHARD_DIR/s_${safe}.json"
  if [[ -f "$out" ]] && python3 -c "import json,sys; d=json.load(open(sys.argv[1])); sys.exit(0 if (d.get('probe_counts') or {}).get('n_probes')==256 else 1)" "$out" 2>/dev/null; then
    echo "skip $safe"
    return 0
  fi
  echo "run $safe"
  python3 -u -m fpga.matched_v2.reuse.bram_p64_full_arbiter \
    --tile "$tile" --key "$key" --sample-y-step 1 --shard-out "$out"
}
export -f run_one
export ROOT SHARD_DIR
python3 - <<'PY' > /tmp/p64_shard_jobs.txt
import json
from pathlib import Path
p = json.loads(Path("results/matched_v2/reuse/p64_arbiter_full/shard_plan.json").read_text())
for t in p["tiles"]:
    for k in p["keys"]:
        print(t, k)
PY
xargs -P "$PAR" -n 2 bash -c 'run_one "$0" "$1"' < /tmp/p64_shard_jobs.txt
python3 -m fpga.matched_v2.reuse.merge_p64_arbiter_full --shard-dir "$SHARD_DIR"