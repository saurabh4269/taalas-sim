#!/bin/sh
# Go/no-go before full Nexys Video chip_top_nexys_video P&R (ADR-041).
# Requires a built bringup bitstream and a recorded *board* smoke receipt.
set -eu
ROOT=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
if [ -n "${NEXYS_BRINGUP_BIT:-}" ]; then
  BIT=$NEXYS_BRINGUP_BIT
elif [ -f "$ROOT/runs/fpga/nexys_bringup/nexys_bringup.bit" ]; then
  BIT=$ROOT/runs/fpga/nexys_bringup/nexys_bringup.bit
else
  BIT=$ROOT/runs/fpga/nexys_bringup_vivado/nexys_bringup.bit
fi
RECEIPT=${NEXYS_SMOKE_RECEIPT:-$ROOT/results/stage_receipts/nexys_bringup_smoke.json}
if [ ! -f "$BIT" ]; then
  echo "nexys smoke gate FAIL: missing bringup bit $BIT" >&2
  echo "build the open flow (see results/nexys_bringup_openxc7.json) or: vivado -mode batch -source fpga/vivado/nexys_bringup.tcl" >&2
  exit 1
fi
if [ ! -f "$RECEIPT" ]; then
  echo "nexys smoke gate FAIL: missing receipt $RECEIPT" >&2
  echo "program the bringup bit, run UART smoke, write receipt with board_capture_id" >&2
  exit 1
fi
python3 - "$RECEIPT" "$BIT" <<'PY'
import hashlib
import json
import sys

receipt_path, bit_path = sys.argv[1:3]
doc = json.load(open(receipt_path))
if doc.get("stage") not in ("nexys_bringup_smoke", "nexys_bringup"):
    raise SystemExit(f"unexpected stage {doc.get('stage')}")
if doc.get("outcome") != "pass":
    raise SystemExit(f"smoke outcome {doc.get('outcome')}")
cap = doc.get("board_capture_id") or doc.get("BOARD_CAPTURE_ID")
if not cap or not str(cap).strip():
    raise SystemExit("missing or empty board_capture_id")
exp = doc.get("bitstream_sha256")
if not exp:
    prov = doc.get("provenance") or {}
    exp = prov.get("bitstream_sha256")
if not exp:
    raise SystemExit("missing bitstream_sha256 in receipt")
got = hashlib.sha256(open(bit_path, "rb").read()).hexdigest()
if got.lower() != str(exp).lower():
    raise SystemExit(f"bitstream sha256 mismatch: file {got} receipt {exp}")
print("nexys smoke gate ok", cap)
PY