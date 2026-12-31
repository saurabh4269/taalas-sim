#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../../.."
ROOT="$(pwd)"
export PYTHONUNBUFFERED=1
LOGDIR="$ROOT/results/matched_v2/populations/checkpoints"
T0=$(date +%s)
for seed in 101 202 303; do
  echo "=== seed $seed start $(date -Is) ===" | tee -a "$LOGDIR/tinystories_sequential_wall.log"
  t_seed=$SECONDS
  python3 -u eval/matched_v2/populations/train_tinystories_indep.py --seed "$seed" --threads 8 \
    2>&1 | tee "$LOGDIR/tinystories_seed_${seed}.log"
  echo "seed_${seed}_wall_$((SECONDS - t_seed))_s" >> "$LOGDIR/tinystories_sequential_wall.log"
done
echo "total_wall_s=$(( $(date +%s) - T0 ))" | tee -a "$LOGDIR/tinystories_sequential_wall.log"