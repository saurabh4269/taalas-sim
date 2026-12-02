#!/usr/bin/env bash
# Place-and-route on the EDA box.
#
#   source is env/eda.sh (LibreLane 3.0.3 devshell: yosys 0.62, OpenROAD,
#   OpenSTA, Magic, netgen, KLayout, Verilator). This script creates the
#   openroad/yosys wrappers Ankhdjet's tile flow expects under
#   <ankhdjet>/build/openroad-wrap and build/yosys-wrap, then:
#     1. stdcell P&R of slice_ctrl (8-bit grid controller, ROM excluded)
#     2. yosys synthesis of proj_ctrl; P&R only with RUN_PROJ_PNR=1 and
#        MemAvailable >= 8 GB
#     3. tools/gen_macro.sh 64 32 tinychunk <wmat> and the tt_digital tile
#
# KLayout is invoked with -b -zz. Netgen -batch is inside gen_macro.sh.
# Measured numbers are written by physical/extract_results.py. A missing
# tool is recorded in results/physical_status.json and is not filled in.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
# shellcheck disable=SC1091
source "$ROOT/env/eda.sh"

export PDK_ROOT="${PDK_ROOT:-$HOME/.ciel}"
export OMP_NUM_THREADS="${OMP_NUM_THREADS:-4}"
export PHYSICAL_JOBS="${PHYSICAL_JOBS:-4}"

PIN=b9e364327afff441051560daf61434af6e3d95b2
ANKHDJET_ROOT="${ANKHDJET_ROOT:-$ROOT/third_party/ankhdjet}"
STATUS="$ROOT/results/physical_status.json"
mkdir -p "$ROOT/results" "$ROOT/runs/physical"

python_bin() {
    if [ -x "$ROOT/.venv/bin/python" ]; then
        echo "$ROOT/.venv/bin/python"
    else
        command -v python3
    fi
}
PY=$(python_bin)

note() { printf '%s\n' "$*"; }

missing=()
for tool in yosys openroad magic klayout netgen; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        missing+=("$tool")
    fi
done
if ! command -v sta >/dev/null 2>&1 && ! command -v opensta >/dev/null 2>&1; then
    missing+=("sta")
fi

python3 - "$STATUS" "${missing[*]:-}" <<'PY'
import json, sys
path, missing = sys.argv[1], sys.argv[2]
tools = [t for t in missing.split() if t]
doc = {
    "eda_env": "env/eda.sh",
    "missing_tools": tools,
    "slice": "not run",
    "proj_synth": "not run",
    "proj_pnr": "not run",
    "tile": "not run",
}
if tools:
    doc["blocker"] = (
        "Place-and-route did not run because these tools are not on PATH "
        "after sourcing env/eda.sh: " + ", ".join(tools) + ". "
        "env/eda.sh prepends the LibreLane 3.0.3 devshell "
        "(yosys, OpenROAD, OpenSTA, Magic, netgen, KLayout). "
        "Those names were not on PATH after sourcing it."
    )
json.dump(doc, open(path, "w"), indent=2)
open(path, "a").write("\n")
print(json.dumps(doc, indent=2))
PY

if [ "${#missing[@]}" -gt 0 ]; then
    note "blocked: ${missing[*]} not on PATH after source env/eda.sh"
    note "status: $STATUS"
    exit 2
fi

if [ ! -f "$ANKHDJET_ROOT/tools/gen_macro.sh" ]; then
    mkdir -p "$(dirname "$ANKHDJET_ROOT")"
    git clone https://github.com/mpai17/ankhdjet.git "$ANKHDJET_ROOT"
    git -C "$ANKHDJET_ROOT" checkout "$PIN"
fi
got=$(git -C "$ANKHDJET_ROOT" rev-parse HEAD)
if [ "$got" != "$PIN" ]; then
    git -C "$ANKHDJET_ROOT" fetch --all --tags
    git -C "$ANKHDJET_ROOT" checkout "$PIN"
fi

# Wrappers the Ankhdjet tile scripts put at the front of PATH.
# Captured before that, so the wrappers exec the devshell binaries.
REAL_OPENROAD=$(command -v openroad)
REAL_YOSYS=$(command -v yosys)
mkdir -p "$ANKHDJET_ROOT/build/openroad-wrap" "$ANKHDJET_ROOT/build/yosys-wrap/pyosys-deps"
cat > "$ANKHDJET_ROOT/build/openroad-wrap/openroad" <<EOF
#!/usr/bin/env bash
export PYTHONPATH="\${NIX_PYTHONPATH:-}\${PYTHONPATH:+:\$PYTHONPATH}"
exec "$REAL_OPENROAD" "\$@"
EOF
chmod +x "$ANKHDJET_ROOT/build/openroad-wrap/openroad"

CLICK_SRC=""
if [ -n "${NIX_PYTHONPATH:-}" ]; then
    CLICK_SRC=$(find "$NIX_PYTHONPATH" -maxdepth 2 -type d -name click | head -1 || true)
fi
if [ -z "$CLICK_SRC" ] && [ -d "$ROOT/.venv" ]; then
    CLICK_SRC=$(find "$ROOT/.venv" -maxdepth 4 -type d -path "*/site-packages/click" | head -1 || true)
fi
if [ -n "$CLICK_SRC" ]; then
    rm -rf "$ANKHDJET_ROOT/build/yosys-wrap/pyosys-deps/click"
    cp -a "$CLICK_SRC" "$ANKHDJET_ROOT/build/yosys-wrap/pyosys-deps/click"
fi
cat > "$ANKHDJET_ROOT/build/yosys-wrap/yosys" <<EOF
#!/usr/bin/env bash
HERE=\$(cd "\$(dirname "\$0")" && pwd)
export PYTHONPATH="\${PYTHONPATH:+\$PYTHONPATH:}\$HERE/pyosys-deps\${NIX_PYTHONPATH:+:\$NIX_PYTHONPATH}"
exec "$REAL_YOSYS" "\$@"
EOF
chmod +x "$ANKHDJET_ROOT/build/yosys-wrap/yosys"

export PATH="$ANKHDJET_ROOT/build/openroad-wrap:$PATH"
export _LLN_OVERRIDE_YOSYS="$ANKHDJET_ROOT/build/yosys-wrap/yosys"
unset PYTHONPATH || true

# Always shim `uv`: a real uv on PATH would try to sync Ankhdjet's lockfile.
mkdir -p "$ANKHDJET_ROOT/build/bin"
cat > "$ANKHDJET_ROOT/build/bin/uv" <<'EOF'
#!/usr/bin/env bash
# gen_macro.sh calls `uv run python3 ...`. The devshell python is enough.
if [ "${1:-}" = "run" ]; then shift; fi
exec "$@"
EOF
chmod +x "$ANKHDJET_ROOT/build/bin/uv"
export PATH="$ANKHDJET_ROOT/build/bin:$PATH"

ANKHDJET_ROOT="$ANKHDJET_ROOT" "$PY" "$ROOT/physical/prepare.py"

if ! python3 -c "import librelane" >/dev/null 2>&1; then
    if [ -n "${NIX_PYTHONPATH:-}" ]; then
        export PYTHONPATH="$NIX_PYTHONPATH"
    fi
fi

run_flow() {
    local design=$1 tag=$2
    note "== librelane $design ($tag) =="
    python3 -m librelane \
        --pdk-root "$PDK_ROOT" \
        --pdk sky130A \
        --run-tag "$tag" \
        "$design/config.json"
}

render_one() {
    local run_dir=$1 png=$2
    local gds
    gds=$(find "$run_dir" -name '*.gds' -printf '%T@ %p\n' | sort -n | tail -1 | cut -d' ' -f2-)
    if [ -z "${gds:-}" ]; then
        note "no GDS under $run_dir"
        return 0
    fi
    local kopt=(-b -zz -r "$ROOT/physical/render_gds.py")
    if ! klayout -b -zz -v >/dev/null 2>&1; then
        kopt=(-b -r "$ROOT/physical/render_gds.py")
    fi
    GDS="$gds" PNG="$png" klayout "${kopt[@]}"
}

note "== slice P&R =="
run_flow "$ROOT/runs/physical/slice" slice1
render_one "$ROOT/runs/physical/slice/runs" "$ROOT/results/slice_ctrl.png" || true
"$PY" "$ROOT/physical/extract_results.py" \
    "$ROOT/runs/physical/slice/runs" \
    "$ROOT/results/physical_slice.json" \
    25 \
    "$ROOT/results/slice_ctrl.png"

note "== proj synthesis =="
PROJ_LOG="$ROOT/runs/physical/proj/yosys.log"
mkdir -p "$ROOT/runs/physical/proj"
LIB=$(find "$PDK_ROOT" -name 'sky130_fd_sc_hd__tt_025C_1v80.lib' 2>/dev/null | head -1 || true)
set +e
if [ -n "$LIB" ]; then
    yosys -p "read_liberty -lib $LIB; read_verilog -sv $ROOT/runs/physical/proj/proj_ctrl.sv $ROOT/runs/physical/proj/cirom_grid_ctrl.sv; synth -top proj_ctrl; dfflibmap -liberty $LIB; abc -liberty $LIB; stat" \
        > "$PROJ_LOG"
    YS=$?
    MAPPED=1
else
    yosys -p "read_verilog -sv $ROOT/runs/physical/proj/proj_ctrl.sv $ROOT/runs/physical/proj/cirom_grid_ctrl.sv; synth -top proj_ctrl; stat" \
        > "$PROJ_LOG"
    YS=$?
    MAPPED=0
fi
set -e
if [ "${YS:-0}" -ne 0 ]; then
    note "proj synth failed with status $YS (see $PROJ_LOG); continuing to the tile"
    MAPPED=0
fi
"$PY" - <<PY
import json
from pathlib import Path
log = Path("$PROJ_LOG").read_text()
cells = None
for line in log.splitlines():
    if line.strip().startswith("Number of cells:"):
        cells = int(line.split()[-1])
Path("$ROOT/results/physical_proj_synth.json").write_text(json.dumps({
    "top": "proj_ctrl",
    "yosys_log": "runs/physical/proj/yosys.log",
    "liberty": "$LIB" if "$MAPPED" == "1" else "not used (generic yosys cells, not a sky130 area)",
    "cell_count": cells if cells is not None else "not reported",
    "place_and_route": "not run",
}, indent=2) + "\n")
print("proj synth cells", cells)
PY

mem_kb=$(awk '/MemAvailable/ {print $2}' /proc/meminfo)
if [ "${RUN_PROJ_PNR:-0}" = "1" ] && [ "${mem_kb:-0}" -ge 8000000 ]; then
    note "== proj P&R (MemAvailable ${mem_kb} kB) =="
    run_flow "$ROOT/runs/physical/proj" proj1
    render_one "$ROOT/runs/physical/proj/runs" "$ROOT/results/proj_ctrl.png" || true
    "$PY" "$ROOT/physical/extract_results.py" \
        "$ROOT/runs/physical/proj/runs" \
        "$ROOT/results/physical_proj.json" \
        25 \
        "$ROOT/results/proj_ctrl.png"
else
    note "proj P&R skipped (set RUN_PROJ_PNR=1 with MemAvailable >= 8 GB; now ${mem_kb:-unknown} kB)"
fi

WMAT="${CHUNK:-$ROOT/runs/tiny/bundle/b0_down/r0_c0.wmat}"
if [ ! -f "$WMAT" ]; then
    note "no wmat at $WMAT; run compile/compile_tiny.py before the tile"
    "$PY" - <<PY
import json
from pathlib import Path
p = Path("$STATUS")
doc = json.loads(p.read_text())
doc["missing_tools"] = []
doc["slice"] = "see results/physical_slice.json"
doc["proj_synth"] = "see results/physical_proj_synth.json"
doc["tile"] = "not run: missing $WMAT"
p.write_text(json.dumps(doc, indent=2) + "\n")
PY
    exit 0
fi

note "== gen_cells + gen_macro 64 32 tinychunk =="
( cd "$ANKHDJET_ROOT" && bash tools/gen_cells.sh && bash tools/gen_macro.sh 64 32 tinychunk "$WMAT" )

MACRO=macro_array_pc_64x32_tinychunk
mkdir -p "$ROOT/runs/physical/tile/macros" "$ROOT/runs/physical/tile/src"
ln -sfn "$ANKHDJET_ROOT/cell/sky130/macro/build/$MACRO.gds" "$ROOT/runs/physical/tile/macros/$MACRO.gds"
for ext in lef lib bb.v lvs.spice; do
    ln -sfn "$ANKHDJET_ROOT/macro/sky130/abstracts/$MACRO.$ext" \
        "$ROOT/runs/physical/tile/macros/$MACRO.$ext"
done
"$PY" - <<PY
import sys
sys.path.insert(0, "$ANKHDJET_ROOT")
from ankhdjet.backend.tt_digital import emit_tt_digital
r = emit_tt_digital(
    "$ROOT/runs/physical/tile/src",
    weights="tinychunk",
    top_name="tiny_cirom_tile",
    n_rows=64, n_cols=32, n_acc=4, acc_w=12, act_w=4, store_acts=0,
    macro_cols=32,
)
print(r["top"])
PY

note "== tile P&R =="
run_flow "$ROOT/runs/physical/tile" tile1
render_one "$ROOT/runs/physical/tile/runs" "$ROOT/results/tile.png" || true
"$PY" "$ROOT/physical/extract_results.py" \
    "$ROOT/runs/physical/tile/runs" \
    "$ROOT/results/physical_tile.json" \
    50 \
    "$ROOT/results/tile.png"

"$PY" - <<PY
import json
from pathlib import Path
p = Path("$STATUS")
doc = json.loads(p.read_text()) if p.is_file() else {}
doc.update({
    "missing_tools": [],
    "blocker": None,
    "slice": "results/physical_slice.json",
    "proj_synth": "results/physical_proj_synth.json",
    "tile": "results/physical_tile.json",
    "wmat": "$WMAT",
})
p.write_text(json.dumps(doc, indent=2) + "\n")
PY
note "physical flow finished"
