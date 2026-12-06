#!/usr/bin/env bash
# One entry point for board host tools (program, probe, golden test, benchmark).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PY="${PYTHON:-$ROOT/.venv/bin/python}"
if [[ ! -x "$PY" ]]; then
  PY=python3
fi
exec "$PY" "$ROOT/fpga/host/chip_uart_host.py" "$@"