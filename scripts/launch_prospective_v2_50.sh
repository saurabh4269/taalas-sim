#!/usr/bin/env bash
# Dispatch all 50 v2 cells with a bounded parallel worker pool.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
LOG_DIR="$ROOT/logs/prospective_v2_routing"
mkdir -p "$LOG_DIR"
JOBS="$ROOT/logs/prospective_v2_jobs.tsv"

MAX_PARALLEL=${MAX_PARALLEL:-4}
SHARD=${SHARD:-1}
SHARD_TOTAL=${SHARD_TOTAL:-1}
export SHARD SHARD_TOTAL
PYTHONPATH=. python3 <<'PY'
from pathlib import Path

from eval.matched_v2.prospective_v2.hash_ledger import cell_key
from eval.matched_v2.prospective_v2.shard_cells import FAMILY_TO_STYLE, all_routing_rows, shard_rows
import os

shard = int(os.environ["SHARD"])
shard_total = int(os.environ["SHARD_TOTAL"])
only_missing = os.environ.get("ONLY_MISSING", "0") == "1"
rows = all_routing_rows()
if only_missing:
    from eval.matched_v2.prospective_v2.hash_ledger import load_ledger

    have = {e["cell_key"] for e in load_ledger().get("entries", [])}
    rows = [
        r
        for r in rows
        if cell_key(image_id=r[0], p=r[2], seed=r[3], style=FAMILY_TO_STYLE[r[1]])
        not in have
    ]
Path("logs/prospective_v2_jobs.tsv").write_text(
    "\n".join("\t".join(map(str, r)) for r in all_routing_rows()) + "\n"
)
subset = shard_rows(rows, shard=shard, shard_total=shard_total) if shard_total > 1 else rows
slice_path = Path(f"logs/prospective_v2_jobs.shard{shard}of{shard_total}.tsv")
slice_path.write_text("\n".join("\t".join(map(str, r)) for r in subset) + "\n")
keys = [
    cell_key(image_id=r[0], p=r[2], seed=r[3], style=FAMILY_TO_STYLE[r[1]]) for r in subset
]
label = "missing" if only_missing else "planned"
print(f"{label} {len(rows)} cells; shard {shard}/{shard_total} -> {len(subset)} cells")
if keys:
    print(f"shard_keys {keys[0]} .. {keys[-1]}")
PY

# Measured on this VM (xc7a200t OOC P8 bram): nextpnr peak RSS ~2.2 GiB, Yosys ~0.14 GiB/cell.
# 4 vCPU / ~15 GiB RAM: default saturates cores without swap thrashing (memcap still 9 GiB/cell).
JOBS="$ROOT/logs/prospective_v2_jobs.shard${SHARD}of${SHARD_TOTAL}.tsv"
if [ "$SHARD_TOTAL" -eq 1 ]; then
  JOBS="$ROOT/logs/prospective_v2_jobs.tsv"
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
  local   gate=$(PYTHONPATH="$ROOT" python3 -m eval.matched_v2.prospective_v2.ledger_publish_gate \
    --image-id "$image" --family "$fam" --p "$p" --seed "$seed")
  case "$gate" in
    skip|skip_published_no_ledger)
      echo "skip $gate ${image}_P${p}_${fam}_s${seed}" >&2
      return 0
      ;;
    refuse_ledger_mismatch)
      echo "refuse republish: ledger/hash mismatch ${image}_P${p}_${fam}_s${seed}" >&2
      return 0
      ;;
    run) ;;
    *)
      echo "unknown ledger gate $gate" >&2
      return 1
      ;;
  esac
  local tag="${image}_P${p}_${fam}_s${seed}"
  local log="$LOG_DIR/${tag}.log"
  local tlog="$LOG_DIR/${tag}.time"
  local attempt_id="prospective_multi_image_v2_${image}_P${p}_${fam}_s${seed}"
  run_cell() {
    /usr/bin/time -v -o "$tlog" \
      env IMAGE_ID="$image" FAMILY="$fam" P="$p" SEED="$seed" \
      bash "$ROOT/fpga/matched_v2/runner/run_prospective_v2_cell.sh"
  }
  if [ "${PROSPECTIVE_V2_BACKGROUND:-0}" = 1 ]; then
    setsid nohup bash -c "run_cell >\"$log\" 2>&1" &
    echo "$tag pid=$!" >>"$LOG_DIR/pids.txt"
    return 0
  fi
  set +e
  run_cell >"$log" 2>&1
  local ec=$?
  set -e
  if [ "$ec" -eq 0 ]; then
    return 0
  fi
  echo "cell failed $tag exit $ec" >&2
  tail -40 "$log" | head -20 >>"$log" || true
  PYTHONPATH="$ROOT" python3 -m eval.matched_v2.prospective_v2.record_routing_failure \
    --image-id "$image" --family "$fam" --p "$p" --seed "$seed" \
    --attempt-id "$attempt_id" --exit-code "$ec" --log-path "$log" \
    --summary "$(tail -5 "$log" | tr '\n' ' ')" || true
  bash "$ROOT/scripts/commit_prospective_v2_gated_ledger.sh" \
    "prospective v2: routing failure ${image}/P${p}/s${seed}/${style}" || true
  return "$ec"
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