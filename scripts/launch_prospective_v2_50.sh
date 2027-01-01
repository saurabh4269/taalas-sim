#!/usr/bin/env bash
# Dispatch all 50 v2 cells with a bounded parallel worker pool.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
LOG_DIR="$ROOT/logs/prospective_v2_routing"
mkdir -p "$LOG_DIR"
JOBS="$ROOT/logs/prospective_v2_jobs.tsv"

PYTHONPATH=. python3 <<'PY'
import json
from pathlib import Path

from eval.matched_v2.prospective_v2.constants import STYLE_TO_FAMILY, WIDTHS_P
from eval.matched_v2.prospective_v2.images import HOLDOUT_IMAGE_SPECS

rows = []
for spec in HOLDOUT_IMAGE_SPECS:
    for p in WIDTHS_P:
        for style in ("bram", "dist", "init_p", "init_s", "logic_inferred"):
            fam = STYLE_TO_FAMILY[style]
            rows.append((spec.image_id, fam, p, 7))
Path("logs/prospective_v2_jobs.tsv").write_text(
    "\n".join("\t".join(map(str, r)) for r in rows) + "\n"
)
print(f"planned {len(rows)} cells")
PY

MAX_PARALLEL=${MAX_PARALLEL:-4}
echo "max_parallel=$MAX_PARALLEL log_dir=$LOG_DIR" >&2

run_one() {
  local image=$1 fam=$2 p=$3 seed=$4
  local tag="${image}_P${p}_${fam}_s${seed}"
  local log="$LOG_DIR/${tag}.log"
  local tlog="$LOG_DIR/${tag}.time"
  setsid nohup /usr/bin/time -v -o "$tlog" \
    env IMAGE_ID="$image" FAMILY="$fam" P="$p" SEED="$seed" \
    bash "$ROOT/fpga/matched_v2/runner/run_prospective_v2_cell.sh" \
    >"$log" 2>&1 &
  echo "$tag pid=$!" >>"$LOG_DIR/pids.txt"
}

export ROOT LOG_DIR
: >"$LOG_DIR/pids.txt"
running=0
while IFS=$'\t' read -r image fam p seed; do
  run_one "$image" "$fam" "$p" "$seed"
  running=$((running + 1))
  if [ "$running" -ge "$MAX_PARALLEL" ]; then
  wait -n 2>/dev/null || wait
  running=$((running - 1))
  fi
done <"$JOBS"
wait
echo "all cells finished; see $LOG_DIR" >&2