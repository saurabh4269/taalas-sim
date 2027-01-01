#!/usr/bin/env bash
# Bounded audit reproduction (Icarus). Matches PR #176 corner + probe intent.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
RTL="$ROOT/fpga/matched_v2/rtl"
MAC="$ROOT/fpga/rtl/ternary_mac_p.sv"
STORE="$RTL/matched_weight_storage.sv"
UNIT="$RTL/matched_weight_unit.sv"
FORMAL="$ROOT/fpga/matched_v2/formal"
cd "$FORMAL"

patch_hex() {
  local tmp
  tmp="$(mktemp)"
  python3 - "$1" "$2" "$3" <<'PY'
import sys
from pathlib import Path
src, word_ix, hexval = sys.argv[1], int(sys.argv[2]), sys.argv[3]
lines = Path(src).read_text().splitlines()
out = []
for line in lines:
    if line.startswith("@") and line[1:].strip() == str(word_ix):
        out.append(f"@{word_ix}")
        out.append(hexval)
        continue
    if line.startswith("@") and int(line[1:], 16) == word_ix:
        out.append(line)
        continue
    out.append(line)
Path(tmp := sys.argv[0] + ".hex").write_text("\n".join(out) + "\n")
print(tmp)
PY
}

build_and_run() {
  local tb=$1 hex=$2
  shift 2
  export MATCHED_V2_USE_WORD_HEX=1
  cp "$hex" "$FORMAL/weight_words.hex"
  printf '`define MATCHED_V2_WORD_HEX "%s/weight_words.hex"\n' "$FORMAL" > "$FORMAL/word_hex.svh"
  iverilog -g2012 -DMATCHED_V2_USE_WORD_HEX=1 -o sim.out \
    -I "$FORMAL" -I "$ROOT/fpga/matched_v2/rtl" -I "$ROOT/fpga/rtl" \
    "$UNIT" "$STORE" "$MAC" "$tb"
  vvp sim.out
}

# P8 LUTRAM: corrupt last word (0xC001 has code 11 in lane)
GEN="$ROOT/runs/matched_v2_audit/t16_P8_lutram"
mkdir -p "$GEN"
PY="${ROOT}/.venv/bin/python"
PYTHONPATH="$ROOT" "$PY" "$ROOT/fpga/matched_v2/generator/generate.py" --image t16 --p 8 --family lutram --out-dir "$GEN"
export MATCHED_V2_WORD_HEX_INC="$GEN"
if [[ ! -f "$GEN/weight_words_P8.hex" && -f "$GEN/weight_words.hex" ]]; then
  ln -sf "$(basename "$GEN/weight_words.hex")" "$GEN/weight_words_P8.hex"
fi
PYTHONPATH="$ROOT" "$PY" -c "
from pathlib import Path
from fpga.matched_v2.generator.emit_cell import emit_word_hex_svh
gen = Path('$GEN')
hex_p = gen / 'weight_words_P8.hex'
emit_word_hex_svh(gen, hex_p, Path('$ROOT'))
"
if [[ ! -f "$GEN/weight_words.hex" && -f "$GEN/weight_words_P8.hex" ]]; then
  ln -sf weight_words_P8.hex "$GEN/weight_words.hex"
fi
if [[ ! -f "$GEN/weight_words.hex" && ! -f "$GEN/weight_words_P8.hex" ]]; then
  echo "skip fatal_corner: no hex (run generator)"
  exit 1
fi
"$PY" -c "
from pathlib import Path
src = Path('$GEN/weight_words.hex')
lines = src.read_text().splitlines()
words = []
for line in lines:
    if line.startswith('@'):
        continue
    words.append(line)
if len(words) < 2048:
    raise SystemExit(f'expected >=2048 words, got {len(words)}')
words[2047] = '00000003'  # stored code 2'b11 in lane 0
Path('$FORMAL/weight_words_fatal.hex').write_text('\n'.join(words) + '\n')
"
build_and_run fatal_corner_tb.sv weight_words_fatal.hex

# Shallow LUTRAM image (DEPTH=1000 in probe TB); reuse lutram hex head.
"$PY" -c "
from pathlib import Path
lines = Path('$GEN/weight_words.hex').read_text().splitlines()
out = ['@0']
word_ix = None
n = 0
for line in lines:
    if line.startswith('@'):
        word_ix = int(line[1:], 16)
        if word_ix != 0:
            break
        continue
    if n >= 1000:
        break
    out.append(line)
    n += 1
Path('$FORMAL/weight_words_probe.hex').write_text('\n'.join(out) + '\n')
"
build_and_run illegal_read_probe_tb.sv weight_words_probe.hex

echo "audit formal-ish probes: OK"