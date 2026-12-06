#!/bin/sh
# One 64x32 macro beside slice_ctrl. Aimed at placement. Does not start
# while the Artix full route is alive, and does not write runs/fpga/full.
# A missing OpenROAD or sky130A.magicrc is a recorded exit, not a layout.
# Liberty and SPICE are not in this probe, so a placed black box is not
# an extracted bitline result.
set -eu
HERE=$(CDPATH= cd "$(dirname "$0")" && pwd)
ROOT=$(CDPATH= cd "$HERE/.." && pwd)
if [ "${1:-}" = "list" ] || [ -z "${1:-}" ]; then
  echo "slice"
  exit 0
fi
if [ "${1:-slice}" != "slice" ]; then
  echo "this probe is the one-macro slice only" >&2
  exit 2
fi
# shellcheck disable=SC1091
. "$ROOT/fpga/box_queue/guard.sh"
box_queue_guard "$ROOT/runs/hier/slice"
set +e
bash "$ROOT/physical/run_hier_box.sh" slice
rc=$?
set -e
python3 - "$ROOT/results/hier_slice_probe.json" "$rc" "$ROOT/fpga/box_queue" << 'PY'
import json, sys
from pathlib import Path
sys.path.insert(0, sys.argv[3])
from manifest import attach
dest, rc = sys.argv[1], int(sys.argv[2])
doc = {
    "experiment": "sky130 one macro plus slice_ctrl",
    "target": "slice",
    "evidence": "see results/hier_status.json and, only if place finished, results/hier_slice.json",
    "liberty": "not included",
    "spice": "not included",
    "note": "Macro area in proj3r is still zero. This probe does not change that until hier_slice.json exists.",
}
Path(dest).write_text(json.dumps(attach(doc, exit_code=rc), indent=2) + "\n")
print(dest)
PY
exit "$rc"
