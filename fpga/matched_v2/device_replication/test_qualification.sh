#!/usr/bin/env bash
# CI / PR acceptance: qualification receipt exists and trivial route reported Fmax.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
Q="$ROOT/results/matched_v2/device_replication/qualification/qualification.json"
test -f "$Q"
python3 - <<'PY'
import json, sys
from pathlib import Path
q = json.loads(Path("results/matched_v2/device_replication/qualification/qualification.json").read_text())
if q.get("part_stem", "").startswith("xc7a100"):
    pass
else:
    print("unexpected part_stem", q.get("part_stem"), file=sys.stderr)
    sys.exit(1)
if q.get("trivial_route", {}).get("fmax_mhz") is None:
    print("missing trivial fmax", file=sys.stderr)
    sys.exit(1)
hr = q.get("historical_p8_bram", {}).get("receipt") or {}
if hr.get("nextpnr", {}).get("exit_code") not in (0, None):
    print("historical P8 nextpnr failed", hr.get("nextpnr"), file=sys.stderr)
    sys.exit(1)
print("wp11 qualification acceptance OK")
PY