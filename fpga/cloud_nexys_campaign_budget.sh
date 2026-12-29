#!/usr/bin/env bash
# Initialize or refresh ADR-095 campaign budget under runs/cloud_nexys_video/campaign_budget.json
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT="${CLOUD_NEXYS_OUT:-$ROOT/runs/cloud_nexys_video}"
mkdir -p "$OUT"

python3 - "$OUT" <<'PY'
import json, re, sys
from datetime import datetime, timezone
from pathlib import Path

out = Path(sys.argv[1])
budget = out / "campaign_budget.json"
existing = {}
if budget.is_file():
    existing = json.loads(budget.read_text())

def sum_time_hours(pattern: str, path: Path) -> float:
    if not path.is_file():
        return 0.0
    t = path.read_text()
    hours = 0.0
    for m in re.finditer(r"Elapsed \(wall clock\) time \(h:mm:ss or m:ss\): (\d+):(\d{2}):(\d{2})", t):
        hours += int(m.group(1)) + int(m.group(2)) / 60 + int(m.group(3)) / 3600
    for m in re.finditer(r"Elapsed \(wall clock\) time \(h:mm:ss or m:ss\): (\d+):(\d{2})", t):
        hours += int(m.group(1)) / 60 + int(m.group(2)) / 60
    return hours

logged = sum_time_hours("", out / "yosys.time")
logged += sum_time_hours("", out / "nextpnr-place.time")
logged += sum_time_hours("", out / "nextpnr-route.time")
logged = max(float(existing.get("vm_hours_logged", 0)), logged)

doc = {
    "schema": "cloud-nexys-campaign-budget-v1",
    "adr": "ADR-095",
    "vm_hours_limit": 36,
    "deadline_utc": "2026-12-31T18:29:00Z",
    "deadline_ist": "2026-12-31T23:59:00+05:30",
    "vm_hours_logged": round(logged, 3),
    "stop_early": [
        "repeated_memcap_oom (>=4 kills, cloud_nexys_stop_check.sh exit 3)",
        "route_stagnation (overuse not strictly falling over 5 consecutive log samples, exit 2)",
        "invalid_clock (no create_clock on board_clk, exit 4)",
        "budget_or_deadline (exit 1)",
    ],
    "success_requires": [
        "fpga/constraints/nexys_video.xdc create_clock on board_clk (100 MHz pin)",
        "legal route (wire overuse 0, post-route legalisation in nextpnr log)",
        "nextpnr-timed fmax reported at 25 MHz core target (not board-measured)",
        "chip.bit from fasm2frames + xc7frames2bit after INIT gate on chip_routed.json",
    ],
    "parallel_track": "reduced-board BRAM vs INIT-S fallback (separate agent; out of scope for this campaign)",
    "memcap_kills_measured_kib": existing.get("memcap_kills_measured_kib", [12601264, 16807504, 20984728]),
    "updated_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
}
if "campaign_started_utc" in existing:
    doc["campaign_started_utc"] = existing["campaign_started_utc"]
else:
    doc["campaign_started_utc"] = doc["updated_utc"]

budget.write_text(json.dumps(doc, indent=2) + "\n")
print(json.dumps(doc, indent=2))
PY