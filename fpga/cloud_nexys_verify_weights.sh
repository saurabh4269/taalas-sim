#!/usr/bin/env bash
# Fail closed if fpga/gen weights do not match the canonical primary checkpoint image.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
PY=${PYTHON:-$ROOT/.venv/bin/python3}
PINNED_WEIGHTS_HEX_SHA256="964fe29f262f415adea0e51d52a302c07aa4f73823d39e128db93652a3fcc03b"
HEX="$ROOT/fpga/gen/weights.hex"
LUT="$ROOT/fpga/gen/weight_rom_lut.sv"

fail() { echo "cloud_nexys_verify_weights: $*" >&2; exit 1; }

[ -f "$HEX" ] || fail "missing $HEX; run fpga/gen_model.py --lut"
[ -f "$LUT" ] || fail "missing $LUT; run fpga/gen_model.py --lut"

"$PY" - "$HEX" "$PINNED_WEIGHTS_HEX_SHA256" <<'PY'
import hashlib
import sys
from pathlib import Path

path = Path(sys.argv[1])
want = sys.argv[2]
got = hashlib.sha256(path.read_bytes()).hexdigest()
if got != want:
    raise SystemExit(
        f"weights.hex digest mismatch\n  got:  {got}\n  want: {want}"
    )
print(f"ok weights.hex sha256 {got[:12]}…")
PY

"$PY" "$ROOT/fpga/rom_integrity.py"
"$PY" "$ROOT/scripts/decode_init.py" --lut "$LUT" --check

echo "cloud_nexys_verify_weights: ok"