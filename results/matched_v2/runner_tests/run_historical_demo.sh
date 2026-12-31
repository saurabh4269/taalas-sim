#!/usr/bin/env bash
# Ingest a small set of historical receipts into matched_v2 evidence summaries.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
OUT="$ROOT/results/matched_v2/runner_tests/historical_demo"
mkdir -p "$OUT"
RECEIPTS=(
  results/p_storage_P8_bram_s7_t16_clean_v1.json
  results/p_storage_P8_dist_s7_t16_clean_v1.json
  results/p_storage_P8_init_p_s7_t16_clean_v1.json
  results/p_storage_P8_bram_s7_pilot7_clean_v1.json
)
python3 -m fpga.matched_v2.runner.cli ingest-historical "${RECEIPTS[@]}" \
  --out-root "$OUT" \
  --ledger "$OUT/ledger.json"
python3 - <<'PY'
import json
from pathlib import Path

root = Path("results/matched_v2/runner_tests/historical_demo")
rows = []
for summary in sorted(root.glob("*/status_summary.json")):
    ev = json.loads(summary.read_text())
    stages = {s["name"]: s for s in ev.get("stages", [])}
    rows.append(
        {
            "receipt": summary.parent.name,
            "cell_id": ev.get("cell_id"),
            "terminal_status": ev.get("terminal_status"),
            "yosys_wall_s": stages.get("yosys", {}).get("wall_s"),
            "yosys_peak_rss_kib": stages.get("yosys", {}).get("peak_rss_kib"),
            "nextpnr_wall_s": stages.get("nextpnr", {}).get("wall_s"),
            "nextpnr_peak_rss_kib": stages.get("nextpnr", {}).get("peak_rss_kib"),
        }
    )
out = root / "historical_cells_wall_memory.json"
out.write_text(json.dumps(rows, indent=2) + "\n")
print(out)
PY