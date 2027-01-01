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

# Measured on this VM (xc7a200t OOC P8 bram): nextpnr peak RSS ~2.2 GiB, Yosys ~0.14 GiB/cell.
# 4 vCPU / ~15 GiB RAM: default saturates cores without swap thrashing (memcap still 9 GiB/cell).
MAX_PARALLEL=${MAX_PARALLEL:-4}
SHARD=${SHARD:-1}
SHARD_TOTAL=${SHARD_TOTAL:-1}
JOB_SLICE="$ROOT/logs/prospective_v2_jobs.shard${SHARD}of${SHARD_TOTAL}.tsv"
if [ "$SHARD_TOTAL" -gt 1 ]; then
  lines=$(wc -l <"$JOBS")
  per=$(( (lines + SHARD_TOTAL - 1) / SHARD_TOTAL ))
  start=$(( (SHARD - 1) * per + 1 ))
  end=$(( SHARD * per ))
  [ "$end" -gt "$lines" ] && end="$lines"
  sed -n "${start},${end}p" "$JOBS" >"$JOB_SLICE"
  echo "shard $SHARD/$SHARD_TOTAL lines ${start}-${end} -> $JOB_SLICE" >&2
  JOBS="$JOB_SLICE"
fi
echo "max_parallel=$MAX_PARALLEL log_dir=$LOG_DIR shard=${SHARD}/${SHARD_TOTAL}" >&2

style_for_family() {
  case "$1" in
    bram) echo bram ;;
    lutram) echo dist ;;
    init_p) echo init_p ;;
    init_s) echo init_s ;;
    logic) echo logic_inferred ;;
    *) echo "$1" ;;
  esac
}

run_one() {
  local image=$1 fam=$2 p=$3 seed=$4
  local style
  style=$(style_for_family "$fam")
  local published="$ROOT/results/matched_v2/prospective_v2/runs/${image}/P${p}/s${seed}/p_storage_P${p}_${style}_s${seed}_prospective_multi_image_v2.json"
  if [ -f "$published" ]; then
    echo "skip published $published" >&2
    return 0
  fi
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

if [ "${PROSPECTIVE_V2_EXTRA_PASS:-1}" = 1 ]; then
  missing=0
  while IFS=$'\t' read -r image fam p seed; do
    style=$(style_for_family "$fam")
    published="$ROOT/results/matched_v2/prospective_v2/runs/${image}/P${p}/s${seed}/p_storage_P${p}_${style}_s${seed}_prospective_multi_image_v2.json"
    [ -f "$published" ] || missing=$((missing + 1))
  done <"$JOBS"
  if [ "$missing" -gt 0 ]; then
    echo "extra pass: $missing cells still without gated receipt" >&2
    : >>"$LOG_DIR/pids.txt"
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
  fi
fi
echo "all cells finished; see $LOG_DIR" >&2