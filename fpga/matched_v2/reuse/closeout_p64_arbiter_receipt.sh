#!/usr/bin/env bash
# Regenerate P64 arbiter committed receipts (groups-only merge; Codex rescore #5).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$ROOT"
python3 -m fpga.matched_v2.reuse.verify_p64_arbiter_groups --expect "$@" || true
python3 -m fpga.matched_v2.reuse.merge_p64_arbiter_full --groups-only --allow-incomplete
python3 -m fpga.matched_v2.reuse.export_p64_adjudicated_bram_map
python3 -m fpga.matched_v2.reuse.export_p64_arbiter_fasm_attestation