#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT"
for d in "$ROOT/results/matched_v2/device_replication/runs/wp02_accepted_0a5d430"/*_*bram* "$ROOT/results/matched_v2/device_replication/runs/wp02_accepted_0a5d430"/*_*lutram*; do
  [ -d "$d" ] || continue
  rm -rf "$d"
done
export WP02_SOURCE_SHA=0a5d4304530de95c5bf3864ae9bb1c7e67f97eea
export WP11_OUT_ROOT="$ROOT/results/matched_v2/device_replication/runs/wp02_accepted_0a5d430"
export CANDIDATE_LABEL="matched_v2_accepted (rtl_commit 0a5d430)"
export WP11_FAMILIES="bram lutram"
bash "$ROOT/fpga/matched_v2/device_replication/run_accepted_matrix.sh"