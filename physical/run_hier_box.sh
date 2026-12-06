#!/usr/bin/env bash
# Hierarchical SKY130 run: mask-ROM macros on the die next to the controller.
#
# Do not run this in the checkout that is place-and-routing the Artix-7
# full model, and do not start it while that job is alive. Use a second
# worktree:
#
#   git worktree add /workspace/taalas-research/hier-asic main
#   cd /workspace/taalas-research/hier-asic
#   bash physical/run_hier_box.sh slice     # 1 macro, 2048 weights
#   bash physical/run_hier_box.sh proj      # b0_gate, 16 macros, 32768 weights
#
# slice wants MemAvailable >= 4 GB. proj wants >= 8 GB and is the largest
# target this script will start: one proj_ctrl-shaped controller already
# peaked at 12.3 GB with the ROM off the die. A layer (7 controllers) and
# the full model (28) are not started.
#
# Needs the LibreLane 3.0.3 devshell (source env/eda.sh), sky130A at
# PDK_ROOT, and the pinned Ankhdjet checkout at ANKHDJET_ROOT. The
# extrapolation JSON is written even when place-and-route cannot start.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
TARGET="${1:-slice}"
STATUS="$ROOT/results/hier_status.json"
mkdir -p "$ROOT/results" "$ROOT/runs/hier"

PY="$ROOT/.venv/bin/python"
if [ ! -x "$PY" ]; then
    PY=$(command -v python3)
fi

python3 "$ROOT/physical/hier_report.py"

if [ "$TARGET" != "slice" ] && [ "$TARGET" != "proj" ]; then
    "$PY" - "$STATUS" "$TARGET" <<'PY'
import json, sys
path, target = sys.argv[1], sys.argv[2]
json.dump({
    "target": target,
    "place_and_route": "not run",
    "reason": "layer and full are not started. proj_ctrl peaked at 12.3 GB for one controller with the ROM off the die. A layer is 7 controllers and the full model is 28. The ROM abutment is results/hier_extrapolation.json and is not a die.",
}, open(path, "w"), indent=2)
open(path, "a").write("\n")
print("refusing", target)
PY
    exit 2
fi

if [ -f "$ROOT/env/eda.sh" ]; then
    # shellcheck disable=SC1091
    source "$ROOT/env/eda.sh" || true
fi
export PDK_ROOT="${PDK_ROOT:-$HOME/.ciel}"
export ANKHDJET_ROOT="${ANKHDJET_ROOT:-$ROOT/third_party/ankhdjet}"

# Ubuntu's netgen-lvs package installs the binary as netgen-lvs, not netgen.
if ! command -v netgen >/dev/null 2>&1 && command -v netgen-lvs >/dev/null 2>&1; then
    mkdir -p "$ROOT/runs/hier/bin"
    ln -sfn "$(command -v netgen-lvs)" "$ROOT/runs/hier/bin/netgen"
    export PATH="$ROOT/runs/hier/bin:$PATH"
fi
missing=()
for tool in yosys openroad magic klayout netgen; do
    command -v "$tool" >/dev/null 2>&1 || missing+=("$tool")
done
rc=""
if [ -n "${PDK_ROOT:-}" ]; then
    rc=$(find "$PDK_ROOT" -path '*magic*' -name 'sky130A.magicrc' 2>/dev/null | head -1 || true)
fi
if [ -z "$rc" ]; then
    missing+=("sky130A.magicrc")
fi
mem_kb=$(awk '/MemAvailable/ {print $2}' /proc/meminfo)
need=4000000
if [ "$TARGET" = "proj" ]; then
    need=8000000
fi

"$PY" - "$STATUS" "$TARGET" "$mem_kb" "$need" "${missing[*]:-}" <<'PY'
import json, socket, sys
path, target, mem, need, missing = sys.argv[1:]
tools = [t for t in missing.split() if t]
doc = {
    "host": socket.gethostname(),
    "target": target,
    "mem_available_kb": int(mem or 0),
    "mem_required_kb": int(need),
    "missing": tools,
    "place_and_route": "not run",
    "note": "Written by whatever machine last ran physical/run_hier_box.sh.",
}
if tools or int(mem or 0) < int(need):
    doc["reason"] = (
        "Place-and-route did not start. Missing: "
        + (", ".join(tools) if tools else "nothing")
        + f". MemAvailable {mem} kB, want >= {need} kB."
    )
json.dump(doc, open(path, "w"), indent=2)
open(path, "a").write("\n")
print(json.dumps(doc, indent=2))
PY

if [ "${#missing[@]}" -gt 0 ] || [ "${mem_kb:-0}" -lt "$need" ]; then
    echo "not starting place-and-route (see $STATUS)"
    exit 2
fi

"$PY" "$ROOT/physical/prepare_hier.py" "$TARGET"
CHUNKS="$ROOT/runs/hier/$TARGET/chunks.json"
PIN=b9e364327afff441051560daf61434af6e3d95b2
if [ ! -f "$ANKHDJET_ROOT/tools/gen_macro.sh" ]; then
    git clone https://github.com/mpai17/ankhdjet.git "$ANKHDJET_ROOT"
    git -C "$ANKHDJET_ROOT" checkout "$PIN"
fi

# Ankhdjet's tile scripts call `uv run`. The devshell python is enough.
mkdir -p "$ANKHDJET_ROOT/build/bin"
cat > "$ANKHDJET_ROOT/build/bin/uv" <<'EOF'
#!/usr/bin/env bash
if [ "${1:-}" = "run" ]; then shift; fi
exec "$@"
EOF
chmod +x "$ANKHDJET_ROOT/build/bin/uv"
export PATH="$ANKHDJET_ROOT/build/bin:$PATH"

( cd "$ANKHDJET_ROOT" && bash tools/gen_cells.sh )

"$PY" - "$CHUNKS" "$ANKHDJET_ROOT" "$ROOT/runs/hier/$TARGET/macros" <<'PY'
import json, subprocess, sys
from pathlib import Path
chunks = json.loads(Path(sys.argv[1]).read_text())["chunks"]
ank, macros = Path(sys.argv[2]), Path(sys.argv[3])
for chunk in chunks:
    name = chunk["module"].removeprefix("macro_array_pc_64x32_")
    wmat = chunk["wmat"]
    subprocess.check_call(["bash", "tools/gen_macro.sh", "64", "32", name, wmat], cwd=ank)
    gds = ank / "cell" / "sky130" / "macro" / "build" / f"macro_array_pc_64x32_{name}.gds"
    if not gds.is_file():
        raise SystemExit(f"gen_macro did not write {gds}")
    dest = macros / f"{chunk['module']}.gds"
    dest.unlink(missing_ok=True)
    dest.symlink_to(gds)
print(f"hardened {len(chunks)} macros")
PY

python3 -m librelane \
    --pdk-root "$PDK_ROOT" \
    --pdk sky130A \
    --run-tag hier1 \
    "$ROOT/runs/hier/$TARGET/config.json"

"$PY" "$ROOT/physical/extract_results.py" \
    "$ROOT/runs/hier/$TARGET/runs" \
    "$ROOT/results/hier_${TARGET}.json" \
    40 \
    "$ROOT/results/hier_${TARGET}.png"

gds=$(find "$ROOT/runs/hier/$TARGET/runs" -name '*.gds' -printf '%T@ %p\n' | sort -n | tail -1 | cut -d' ' -f2-)
if [ -n "${gds:-}" ] && command -v klayout >/dev/null 2>&1; then
    GDS="$gds" PNG="$ROOT/results/hier_${TARGET}.png" klayout -b -zz -r "$ROOT/physical/render_gds.py" || \
        GDS="$gds" PNG="$ROOT/results/hier_${TARGET}.png" klayout -b -r "$ROOT/physical/render_gds.py"
fi

"$PY" - "$STATUS" "$TARGET" <<'PY'
import json, sys
path, target = sys.argv[1:]
doc = {
    "target": target,
    "place_and_route": f"results/hier_{target}.json",
    "note": "Read that file for die area, power, timing, and DRC/LVS. Do not copy the starting DIE_AREA from config.json.",
}
json.dump(doc, open(path, "w"), indent=2)
open(path, "a").write("\n")
PY
echo "hierarchical run finished: $STATUS"
