#!/usr/bin/env bash
# Fast static checks for FCCM artifact audits (no Yosys/nextpnr).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
PY=${PY:-python3}
if [ -x .venv/bin/python ]; then PY=.venv/bin/python; fi

EXPECTED_WEIGHTS=964fe29f262f415adea0e51d52a302c07aa4f73823d39e128db93652a3fcc03b

echo "=== digest: weights.hex ==="
if [ ! -f fpga/gen/weights.hex ]; then
  echo "missing fpga/gen/weights.hex (run: $PY fpga/gen_model.py --lut)" >&2
  exit 1
fi
got=$(sha256sum fpga/gen/weights.hex | awk '{print $1}')
if [ "$got" != "$EXPECTED_WEIGHTS" ]; then
  echo "FAIL weights.hex sha256 got=$got expected=$EXPECTED_WEIGHTS" >&2
  exit 1
fi
echo "PASS weights.hex"

echo "=== python integrity tests ==="
for t in \
  eval/test_experiment_receipt_integrity.py \
  eval/test_track_c.py \
  eval/test_receipts.py \
  model/test_s0_evaluation.py
do
  "$PY" "$t"
done

echo "=== track C pipeline ==="
make track-c-pipeline
"$PY" eval/lint_paper_numbers.py

echo "=== T2 timing_miss scan (informational) ==="
"$PY" - <<'PY'
import json, glob
from pathlib import Path
bad = []
for p in glob.glob("results/p_storage_*_t2_clean_v1.json"):
    r = json.loads(Path(p).read_text())
    if r.get("failure_class") or r.get("timing_met") is False:
        bad.append((p, r.get("failure_class"), r.get("timing_met")))
if bad:
    print("WARN committed t2_clean_v1 timing/accounting anomalies:")
    for row in bad:
        print(" ", row)
else:
    print("PASS no failure_class / timing_met=false in t2_clean_v1")
PY

echo "audit_static_checks: core checks passed"