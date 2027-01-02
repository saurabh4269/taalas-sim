#!/usr/bin/env bash
# Independent physical verified update (BRAM zero-baseline FASM probes + INIT-P pin perm).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
OUT="${1:-$ROOT/results/matched_v2/reuse/committed/independent_physical_verified_update.json}"
exec python3 -m fpga.matched_v2.reuse.run_independent_physical_verified_update \
  --ps 8,64 \
  --seed 7 \
  --out "$OUT" \
  "${@:2}"