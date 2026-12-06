#!/bin/sh
# Refuse bitstream packing/programming unless decoded INIT matches intended checkpoint.
set -eu
ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
PY=${PYTHON:-python3}
NETLIST=""
LUT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --json) NETLIST=$2; shift 2 ;;
    --lut) LUT=$2; shift 2 ;;
    *) echo "usage: $0 --json PATH | --lut PATH" >&2; exit 2 ;;
  esac
done
if [ -n "$NETLIST" ]; then
  exec "$PY" "$ROOT/scripts/decode_init.py" --json "$NETLIST" --check
fi
if [ -n "$LUT" ]; then
  exec "$PY" "$ROOT/scripts/decode_init.py" --lut "$LUT" --check
fi
echo "bitstream_init_gate: need --json or --lut" >&2
exit 2