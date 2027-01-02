#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT"
source "${TAALAS_WS:-/home/ubuntu/taalas-ws}/openxc7-cloud.sh"
WORK_ROOT="$ROOT/results/matched_v2/reuse/p64_arbiter_full"
SHARD_DIR="$WORK_ROOT/shards"
LOG_DIR="$WORK_ROOT/logs"
mkdir -p "$SHARD_DIR" "$LOG_DIR"
run_one() {
  local tile="$1" key="$2"
  local safe="${tile}_${key}"
  local out="$SHARD_DIR/${safe}.json"
  if python3 -c "import json,sys; d=json.load(open(sys.argv[1])); c=d.get('probe_counts') or {}; sys.exit(0 if int(c.get('n_probes',d.get('n_probes',0)))>=256 and int(d.get('sample_step',1))==1 else 1)" "$out" 2>/dev/null; then
    echo "skip $safe"
    return 0
  fi
  echo "run $safe"
  /usr/bin/time -v -o "$LOG_DIR/group_9_${safe}.time" \
    "$ROOT/.venv/bin/python3" -m fpga.matched_v2.reuse.bram_p64_full_arbiter \
    --tile "$tile" --key "$key" --sample-y-step 1 \
    --work "$WORK_ROOT/work/${safe}" \
    --shard-out "$out"
}
export -f run_one
export ROOT WORK_ROOT SHARD_DIR LOG_DIR
# Y130 INIT_48 may already be running from an earlier coordinator attempt.
while python3 -c "import json,sys; d=json.load(open('$SHARD_DIR/BRAM_R_X51Y130_INIT_48.json')); c=d.get('probe_counts') or {}; sys.exit(0 if int(c.get('n_probes',0))>=256 else 1)" 2>/dev/null; do
  if ! pgrep -f 'bram_p64_full_arbiter.*INIT_48.*BRAM_R_X51Y130' >/dev/null; then
    run_one BRAM_R_X51Y130 INIT_48 &
    break
  fi
  echo "wait in-flight BRAM_R_X51Y130 INIT_48"
  sleep 30
done
printf '%s\n' "BRAM_R_X51Y130	INITP_09" "BRAM_R_X51Y125	INIT_48" "BRAM_R_X51Y125	INITP_09" \
  | xargs -P 3 -I {} bash -c 'pair="$1"; run_one "${pair%%	*}" "${pair#*	}"' _ {}
wait
bash "$ROOT/fpga/matched_v2/reuse/run_p64_arbiter_group_parallel.sh" 9 1