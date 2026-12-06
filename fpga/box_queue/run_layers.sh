#!/bin/sh
# One isolated Artix layer run. `list` prints the order and starts nothing.
# Each id is one nextpnr. Directories are runs/fpga/boxq_*, never runs/fpga/full.
set -eu
HERE=$(CDPATH= cd "$(dirname "$0")" && pwd)
ROOT=$(CDPATH= cd "$HERE/../.." && pwd)
STEP=${1:-}
if [ "$STEP" = "list" ] || [ -z "$STEP" ]; then
  python3 "$HERE/steps.py" list
  exit 0
fi
CMD=$(python3 "$HERE/steps.py" command "$STEP")
case "$CMD" in
  *FPGA_RUN=full*|*FPGA_RUN=full\ *|*runs/fpga/full*)
    echo "refusing a step that writes runs/fpga/full" >&2
    exit 2
    ;;
esac
# shellcheck disable=SC1091
. "$HERE/guard.sh"
box_queue_guard "$ROOT/runs/fpga/boxq_placeholder"
echo "$CMD"
cd "$ROOT"
set +e
# shellcheck disable=SC2086
$CMD
rc=$?
set -e
python3 - "$ROOT/results/layer_$STEP.json" "$STEP" "$rc" "$HERE" "$ROOT" << 'PY'
import json, sys
from pathlib import Path
sys.path.insert(0, sys.argv[4])
from manifest import attach
from route_log import parse
from steps import by_id
dest, step, rc, root = sys.argv[1], sys.argv[2], int(sys.argv[3]), Path(sys.argv[5])
row = by_id(step)
logs = sorted((root / "runs" / "fpga" / row["fpga_run"]).glob("nextpnr*.log"))
parsed = [parse(p.read_text(errors="replace")) for p in logs]
doc = {
    "experiment": "isolated layer run",
    "step": step,
    "knob": row["knob"],
    "layers": row["layers"],
    "stage": row["stage"],
    "clk_ns": row["clk_ns"],
    "placer": row["placer"],
    "router": row["router"],
    "fpga_run": row["fpga_run"],
    "cap": "10h",
    "evidence": "measured" if logs else "not run",
    "logs": parsed or None,
    "note": "A 10h exit is censored. Null parser fields were not in the log. This directory is not runs/fpga/full.",
}
Path(dest).write_text(json.dumps(attach(doc, exit_code=rc), indent=2) + "\n")
print(dest)
PY
exit "$rc"
