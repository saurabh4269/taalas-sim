#!/usr/bin/env bash
# One prospective_multi_image_v2 cell: WP02 @ 0a5d430, ADR-130 publish + memory archive.
set -euo pipefail
REPO_ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$REPO_ROOT"

WP02=0a5d4304530de95c5bf3864ae9bb1c7e67f97eea
IMAGE_ID=${IMAGE_ID:?IMAGE_ID required e.g. MI2_B0K}
FAMILY=${FAMILY:?FAMILY required}
P=${P:?P required}
SEED=${SEED:-7}
ATTEMPT_ID=${ATTEMPT_ID:-prospective_multi_image_v2_${IMAGE_ID}_P${P}_${FAMILY}_s${SEED}}
OUT_ROOT=${OUT_ROOT:-results/matched_v2/prospective_v2/runs/_attempts}

if [ "${TAALAS_SKIP_CLOUD_TOOLCHAIN_INSTALL:-}" != 1 ]; then
  bash "$REPO_ROOT/fpga/cloud_nexys_toolchain_install.sh" >/dev/null 2>&1 || true
fi
TAALAS_WS=${TAALAS_WS:-/home/ubuntu/taalas-ws}
export YOSYS_NIX=${YOSYS_NIX:-$TAALAS_WS/yosys-nix}
export PATH="$REPO_ROOT/env/openxc7-bin:${YOSYS_NIX}/bin:${PATH:-}"
if [ -f "$REPO_ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  set -a
  source "$REPO_ROOT/env/openxc7.sh"
  set +a
elif [ -f /home/ubuntu/taalas-ws/openxc7-cloud.sh ]; then
  # shellcheck disable=SC1091
  set -a
  source /home/ubuntu/taalas-ws/openxc7-cloud.sh
  set +a
fi
if [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
  export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
fi

PRED="$REPO_ROOT/results/matched_v2/prospective_v2/seals/prospective_multi_image_v2_predictions.json"
if [ ! -f "$PRED" ]; then
  echo "missing frozen predictions $PRED" >&2
  exit 2
fi

PYTHON="${PYTHON:-$REPO_ROOT/.venv/bin/python}"
if [ ! -x "$PYTHON" ]; then
  PYTHON=python3
fi
export PYTHON PYTHONPATH="${REPO_ROOT}${PYTHONPATH:+:$PYTHONPATH}" PROSPECTIVE_V2_PUBLISH=1
if [ "$IMAGE_ID" = "MI2_DEG_Z" ] && [ "$FAMILY" = "bram" ]; then
  export MATCHED_V2_DEGENERATE_BRAM_BOUNDARY=${MATCHED_V2_DEGENERATE_BRAM_BOUNDARY:-1}
fi

"$PYTHON" -m fpga.matched_v2.runner.cli run-single \
  --source-sha "$WP02" \
  --image "$IMAGE_ID" \
  --family "$FAMILY" \
  --p "$P" \
  --seed "$SEED" \
  --attempt-id "$ATTEMPT_ID" \
  --out-root "$OUT_ROOT"

attempt_dir="$OUT_ROOT/${IMAGE_ID}_OP_${FAMILY}_P${P}__seed${SEED}/$ATTEMPT_ID"
pub_out=$("$PYTHON" eval/matched_v2/prospective_v2/publish_target_receipt.py \
  --attempt-dir "$attempt_dir" \
  --attempt-id "$ATTEMPT_ID" \
  --image-id "$IMAGE_ID" \
  --family "$FAMILY" \
  --p "$P" \
  --seed "$SEED" 2>&1) || { echo "$pub_out" >&2; exit 1; }
echo "$pub_out" >&2
style=$(case "$FAMILY" in bram) echo bram;; lutram) echo dist;; logic) echo logic_inferred;; *) echo "$FAMILY";; esac)
archive_key=$("$PYTHON" -c "from eval.matched_v2.prospective_v2.hash_ledger import cell_key; print(cell_key(image_id='$IMAGE_ID', p=$P, seed=$SEED, style='$style'))")
if [ "${PROSPECTIVE_V2_ARCHIVE_PUSH:-1}" = 1 ]; then
  bash "$REPO_ROOT/scripts/push_prospective_v2_receipt_archive.sh" \
    --cell-key "$archive_key" || {
    echo "receipt archive push failed for ${archive_key}; refusing ledger commit" >&2
    exit 1
  }
fi
if [ "${PROSPECTIVE_V2_LEDGER_COMMIT:-1}" = 1 ]; then
  if echo "$pub_out" | grep -q 'ledger_append '; then
    key=$(echo "$pub_out" | sed -n 's/.*ledger_append //p' | head -1)
    bash "$REPO_ROOT/scripts/commit_prospective_v2_gated_ledger.sh" \
      "prospective v2: ledger gated ${key}" || {
      echo "ledger commit failed after archive push for ${archive_key}" >&2
      exit 1
    }
  fi
fi