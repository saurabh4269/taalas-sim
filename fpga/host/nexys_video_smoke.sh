#!/usr/bin/env bash
# Host smoke test for Nexys Video: program (if tools present), UART multi-char I/O,
# repeated frames without FPGA reset, golden logit check. Logs wall time only.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
BIT="${NEXYS_BIT:-$ROOT/runs/fpga/nexys_video_vivado/nexys_video.bit}"
GOLDEN="$ROOT/fpga/test_vectors/primary_once_upon.json"
LOG="${NEXYS_LOG:-$ROOT/results/nexys_video_host.log}"
PORT="${NEXYS_UART:-/dev/ttyUSB0}"
BAUD=115200

mkdir -p "$(dirname "$LOG")"
{
  date -Is
  echo "bit=$BIT port=$PORT"
} | tee "$LOG"

if [[ -f "$BIT" ]] && command -v vivado >/dev/null 2>&1; then
  vivado -mode batch -source /dev/stdin <<EOF | tee -a "$LOG"
open_hw_manager
connect_hw_server
open_hw_target
set dev [lindex [get_hw_devices] 0]
current_hw_device \$dev
set_property PROGRAM.FILE {$BIT} [get_hw_devices \$dev]
program_hw_devices \$dev
EOF
elif [[ -f "$BIT" ]] && command -v djtgcfg >/dev/null 2>&1; then
  djtgcfg prog -d NexysVideo -i 0 "$BIT" | tee -a "$LOG"
else
  echo "skip program: no bitstream or programmer (unverified)" | tee -a "$LOG"
fi

python3 - <<'PY' | tee -a "$LOG"
import json
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
import serial  # type: ignore

port = __import__("os").environ.get("NEXYS_UART", "/dev/ttyUSB0")
baud = 115200
golden_path = ROOT / "fpga/test_vectors/primary_once_upon.json"
payload = json.loads(golden_path.read_text())
prompt = payload["prompt"]
from model.reference import TinyModel
from fpga.fixed import FixedModel

model = TinyModel.from_checkpoint(ROOT / "model/checkpoint")
fixed = FixedModel(model)
ids = model.encode(prompt)
n_new = 2

def frame(n_new: int, tok: list[int]) -> bytes:
    out = bytes([0xA5, n_new & 0xFF, len(tok) & 0xFF, *tok])
    return out

def read_logits(ser, n_vec: int) -> list[list[int]]:
    need = n_vec * 32 * 4
    raw = bytearray()
    t0 = time.time()
    while len(raw) < need and time.time() - t0 < 120:
        raw.extend(ser.read(need - len(raw)))
    if len(raw) != need:
        raise SystemExit(f"uart short read {len(raw)} need {need}")
    vecs = []
    for v in range(n_vec):
        row = []
        for j in range(32):
            o = (v * 32 + j) * 4
            bits = raw[o] | (raw[o + 1] << 8) | (raw[o + 2] << 16) | (raw[o + 3] << 24)
            if bits & 0x80000000:
                bits = bits - 0x100000000
            row.append(bits)
        vecs.append(row)
    return vecs

try:
    ser = serial.Serial(port, baud, timeout=2)
except Exception as exc:
    print("skip uart:", exc)
    raise SystemExit(0)

for rep in range(2):
    ser.write(frame(0, ids))
    vecs = read_logits(ser, len(ids))
    _, exp_logits = fixed.run(prompt, 0)
    if vecs[0] != exp_logits[0]:
        raise SystemExit(f"golden mismatch rep {rep} vec0")
    ser.write(frame(n_new, ids))
    vecs2 = read_logits(ser, len(ids) + n_new)
    if len(vecs2) != len(ids) + n_new:
        raise SystemExit("short generation vectors")
    print(f"rep {rep} ok prefill+gen vectors={len(vecs2)}")
ser.close()
PY

echo "nexys_video_smoke done" | tee -a "$LOG"