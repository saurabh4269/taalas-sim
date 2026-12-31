#!/usr/bin/env bash
# Exit codes: 0=ok; 1=budget/deadline; 2=route stagnation; 3=repeated memcap OOM; 4=clock XDC invalid
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT="${CLOUD_NEXYS_OUT:-$ROOT/runs/cloud_nexys_video}"
XDC="$ROOT/fpga/constraints/nexys_video.xdc"
BUDGET="$OUT/campaign_budget.json"
NOHUP="${CLOUD_NEXYS_NOHUP_LOG:-${TAALAS_WS:-/home/ubuntu/taalas-ws}/nexys-full-flow.nohup.log}"

msg() { echo "cloud_nexys_stop_check: $*" >&2; }

if ! grep -qE 'create_clock.*board_clk' "$XDC" 2>/dev/null; then
  msg "missing create_clock on board_clk in $XDC"
  exit 4
fi

kills=0
[ -f "$NOHUP" ] && kills=$(grep -c 'run_memcap: tree RSS+swap' "$NOHUP" || true)
if [ -f "$BUDGET" ]; then
  doc_kills=$(python3 -c "import json;print(len(json.load(open('$BUDGET')).get('memcap_kills_measured_kib',[])))" 2>/dev/null || echo 0)
  kills=$((kills + doc_kills))
fi
MAX_MEMCAP_KILLS=${CLOUD_NEXYS_MAX_MEMCAP_KILLS:-4}
if [ "$kills" -ge "$MAX_MEMCAP_KILLS" ]; then
  msg "memcap kills=$kills >= $MAX_MEMCAP_KILLS (stop repeated OOM)"
  exit 3
fi

python3 - "$BUDGET" "$OUT/nextpnr-route.log" <<'PY'
import json, re, sys
from datetime import datetime, timezone
from pathlib import Path

budget_path = Path(sys.argv[1])
route_log = Path(sys.argv[2])

if budget_path.is_file():
    b = json.loads(budget_path.read_text())
    deadline = datetime.fromisoformat(b["deadline_utc"].replace("Z", "+00:00"))
    if datetime.now(timezone.utc) >= deadline:
        sys.exit(1)
    if float(b.get("vm_hours_logged", 0)) >= float(b["vm_hours_limit"]):
        sys.exit(1)

if route_log.is_file():
    text = route_log.read_text()
    nums = [int(x) for x in re.findall(r"(?i)overuse\D+(\d+)", text)]
    if len(nums) >= 5:
        last5 = nums[-5:]
        if all(last5[i] >= last5[i + 1] for i in range(4)):
            # strictly non-increasing with no drop in 5 iters
            if last5[0] == last5[4] or all(last5[i] >= last5[i + 1] for i in range(4)):
                drops = sum(1 for i in range(4) if last5[i + 1] < last5[i])
                if drops == 0:
                    sys.exit(2)
PY
rc=$?
case $rc in
  0) exit 0 ;;
  1) msg "budget/deadline (ADR-095)"; exit 1 ;;
  2) msg "route stagnation"; exit 2 ;;
  *) msg "checker failed rc=$rc"; exit "$rc" ;;
esac