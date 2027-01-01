#!/usr/bin/env bash
# One WP10 B2Q prospective cell: WP02 worktree @ 0a5d430, bound closure + B2Q memory gate.
set -euo pipefail
REPO_ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$REPO_ROOT"

WP02=0a5d4304530de95c5bf3864ae9bb1c7e67f97eea
FAMILY=${FAMILY:?FAMILY required}
P=${P:?P required}
SEED=${SEED:-7}
ATTEMPT_ID=${ATTEMPT_ID:-geometry_reuse_corrected_v1_P${P}_${FAMILY}_s${SEED}}
OUT_ROOT=${OUT_ROOT:-results/matched_v2/prospective/runs/_attempts}

bash "$REPO_ROOT/fpga/cloud_nexys_toolchain_install.sh" >/dev/null 2>&1 || true
TAALAS_WS=${TAALAS_WS:-/home/ubuntu/taalas-ws}
export YOSYS_NIX=${YOSYS_NIX:-$TAALAS_WS/yosys-nix}
export PATH="$REPO_ROOT/env/openxc7-bin:${YOSYS_NIX}/bin:${PATH:-}"
if [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
  export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
fi
if [ -f "$REPO_ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  set -a
  source "$REPO_ROOT/env/openxc7.sh"
  set +a
elif [ -z "${CHIPDB:-}" ] && [ -f /home/ubuntu/taalas-ws/openxc7-cloud.sh ]; then
  # shellcheck disable=SC1091
  set -a
  source /home/ubuntu/taalas-ws/openxc7-cloud.sh
  set +a
fi
# env/openxc7.sh defaults CHIPDB to fbg676; WP10 T16/B2Q cohort requires tsbg484 (L-187).
if [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
  export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
fi

PRED="$REPO_ROOT/results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_predictions.json"
if [ ! -f "$PRED" ]; then
  echo "missing frozen predictions seal $PRED" >&2
  exit 2
fi

PYTHON="${PYTHON:-$REPO_ROOT/.venv/bin/python}"
if [ ! -x "$PYTHON" ]; then
  PYTHON=python3
fi
export PYTHON PYTHONPATH="${REPO_ROOT}${PYTHONPATH:+:$PYTHONPATH}"
"$PYTHON" -m fpga.matched_v2.runner.cli run-single \
  --source-sha "$WP02" \
  --image B2Q \
  --family "$FAMILY" \
  --p "$P" \
  --seed "$SEED" \
  --attempt-id "$ATTEMPT_ID" \
  --out-root "$OUT_ROOT"

PYTHONPATH=. "$PYTHON" eval/matched_v2/prospective/publish_prospective_target_receipt.py \
  --attempt-root "$OUT_ROOT" \
  --attempt-id "$ATTEMPT_ID" \
  --image B2Q \
  --family "$FAMILY" \
  --p "$P" \
  --seed "$SEED"