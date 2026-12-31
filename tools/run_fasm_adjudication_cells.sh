#!/usr/bin/env bash
# Route matched_v2 WP02 cells with --fasm for independent T16/PR16 adjudication.
# Default: commit a270789 tree via fpga/matched_v2, P=16, placement seed 7.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
WP02_ROOT=${WP02_ROOT:-$ROOT}
if [ ! -f "$WP02_ROOT/fpga/matched_v2/generator/emit_cell.py" ]; then
  echo "Set WP02_ROOT to checkout containing fpga/matched_v2 (e.g. a270789 worktree)" >&2
  exit 2
fi
P=${P:-16}
PLACE_SEED=${PLACE_SEED:-7}
DEVICE=${DEVICE:-xc7a200tsbg484}
case "$DEVICE" in
  xc7a200tsbg484) CHIPDB_NAME=xc7a200tsbg484.bin ;;
  xc7a100tcsg324) CHIPDB_NAME=xc7a100tcsg324.bin ;;
  *) echo "unknown DEVICE $DEVICE" >&2; exit 2 ;;
esac
OUT_ROOT="${OUT_ROOT:-$ROOT/runs/matched_v2/adjudication/a270789/$DEVICE}"
export PATH="${YOSYS_NIX:-/home/ubuntu/taalas-ws/yosys-nix}/bin:${PATH}"
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
  export CHIPDB="${ARTIX7_CHIPDB}/${CHIPDB_NAME}"
fi
PYTHON=${PYTHON:-$([ -x "$ROOT/.venv/bin/python" ] && echo "$ROOT/.venv/bin/python" || echo python3)}
GEN="$WP02_ROOT/fpga/matched_v2/generator"
case "$DEVICE" in
  xc7a200tsbg484) XDC="$ROOT/fpga/constraints/p_storage_ooc.xdc" ;;
  xc7a100tcsg324) XDC="$ROOT/fpga/constraints/p_storage_ooc_a100.xdc" ;;
  *) echo "unknown DEVICE for XDC: $DEVICE" >&2; exit 2 ;;
esac
FAMILIES=(lutram bram init_p init_s logic)
route_one() {
  local image=$1 fam=$2
  local IMAGE_UP
  IMAGE_UP=$(echo "$image" | tr '[:lower:]' '[:upper:]')
  local tag="${IMAGE_UP}_P${P}_${fam}_s${PLACE_SEED}"
  local cell="$OUT_ROOT/$tag"
  mkdir -p "$cell"
  if [ ! -f "$cell/netlist.json" ]; then
    (cd "$WP02_ROOT" && PYTHONPATH="$WP02_ROOT" "$PYTHON" -c \
      "from pathlib import Path; from fpga.matched_v2.generator.emit_cell import emit_one_cell; emit_one_cell(image='$image', p=$P, family='$fam', out_dir=Path('$cell'), source_commit='fasm_adjudication')")
    "$PYTHON" "$GEN/write_synth_ys.py" --manifest "$cell/synthesis_manifest.json" --out "$cell/synth.ys"
    echo 'write_json netlist.json' >>"$cell/synth.ys"
    (cd "$cell" && yosys -l yosys.log -q -s synth.ys)
  fi
  if [ ! -f "$cell/routed.fasm" ]; then
    unset FASM
    nextpnr-xilinx --chipdb "$CHIPDB" --json "$cell/netlist.json" \
      --write "$cell/routed.json" --fasm "$cell/routed.fasm" --seed "$PLACE_SEED" \
      --xdc "$XDC" >"$cell/nextpnr.log" 2>&1
  fi
  echo "done $tag"
}
export -f route_one
export ROOT WP02_ROOT P PLACE_SEED OUT_ROOT CHIPDB PYTHON GEN XDC
PARALLEL_JOBS=${PARALLEL_JOBS:-4}
pids=()
for image in t16 pr16; do
  for fam in "${FAMILIES[@]}"; do
    if [ "${#pids[@]}" -ge "$PARALLEL_JOBS" ]; then
      wait "${pids[0]}" || true
      pids=("${pids[@]:1}")
    fi
    route_one "$image" "$fam" &
    pids+=("$!")
  done
done
for pid in "${pids[@]}"; do wait "$pid" || true; done
MANIFEST="$OUT_ROOT/manifest_s${PLACE_SEED}.json"
"$PYTHON" <<PY
import json
from pathlib import Path
out = Path("$OUT_ROOT")
rows = []
for fam in "lutram bram init_p init_s logic".split():
    rows.append({
        "family": fam,
        "device": "$DEVICE",
        "seed": $PLACE_SEED,
        "t16_dir": str(out / f"T16_P${P}_{fam}_s${PLACE_SEED}"),
        "pr16_dir": str(out / f"PR16_P${P}_{fam}_s${PLACE_SEED}"),
    })
out.joinpath("manifest_s${PLACE_SEED}.json").write_text(json.dumps(rows, indent=2) + "\n")
print(out / "manifest_s${PLACE_SEED}.json")
PY
"$PYTHON" -m eval.matched_v2.topology.fasm_adjudication \
  --manifest "$MANIFEST" \
  --out "$ROOT/results/matched_v2/topology/fasm_adjudication_${DEVICE}_P${P}_s${PLACE_SEED}.json"