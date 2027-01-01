#!/usr/bin/env bash
# Re-dispatch cells with no gated published receipt (idempotent with launch_prospective_v2_50.sh).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
export ROOT
exec bash "$ROOT/scripts/launch_prospective_v2_50.sh"