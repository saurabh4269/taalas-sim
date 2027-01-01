#!/usr/bin/env bash
# Drop a ledger row when canonical receipt is missing locally and not on the archive branch.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
KEY=${1:?cell_key required e.g. MI2_B3Q/P8/s7/dist}
ARCHIVE_BRANCH=${PROSPECTIVE_V2_ARCHIVE_BRANCH:-cursor/prospective-v2-receipt-archive}
git fetch origin "$ARCHIVE_BRANCH" 2>/dev/null || true
PYTHONPATH="$ROOT" python3 - "$KEY" "$ARCHIVE_BRANCH" <<'PY'
import json, subprocess, sys
from pathlib import Path
from eval.matched_v2.prospective_v2.hash_ledger import GATED_HASH_LEDGER_PATH, ledger_lock, load_ledger, write_sha256_sidecar
from eval.matched_v2.prospective_v2.receipt_archive_paths import parse_cell_key, canonical_receipt_path
from eval.matched_v2.prospective_v2.ledger_publish_gate import FAMILY_TO_STYLE

key, branch = sys.argv[1], sys.argv[2]
image, p, seed, style = parse_cell_key(key)
family = {v: k for k, v in FAMILY_TO_STYLE.items()}[style]
receipt = canonical_receipt_path(image_id=image, family=family, p=p, seed=seed)
if receipt.is_file():
    print("receipt on disk; not orphan", file=sys.stderr)
    sys.exit(2)
try:
    tree = subprocess.check_output(["git", "ls-tree", "-r", f"origin/{branch}", "--name-only"], text=True)
except subprocess.CalledProcessError:
    tree = ""
rel = str(receipt.relative_to(Path.cwd()))
if rel in tree:
    print("receipt on archive branch; not orphan", file=sys.stderr)
    sys.exit(2)
with ledger_lock(GATED_HASH_LEDGER_PATH):
    doc = load_ledger()
    row = next((r for r in doc.get("entries", []) if r.get("cell_key") == key), None)
    if not row:
        print("no ledger row", file=sys.stderr)
        sys.exit(1)
    doc.setdefault("corrections", []).append(
        {
            "correction_id": "2027-01-01T13:15:00Z",
            "cell_key": key,
            "action": "retract_orphan_ledger_row",
            "prior_ledger_receipt_sha256": row.get("receipt_sha256"),
            "prior_ledger_nextpnr_log_sha256": row.get("nextpnr_log_sha256"),
            "reroute_reason": "receipt lost before archive existed, no metrics inspected",
            "note": "Ledger committed without durable archive copy; allow re-route.",
        }
    )
    doc["entries"] = [r for r in doc["entries"] if r.get("cell_key") != key]
    doc["entry_count"] = len(doc["entries"])
    GATED_HASH_LEDGER_PATH.write_text(json.dumps(doc, indent=2) + "\n")
    write_sha256_sidecar(GATED_HASH_LEDGER_PATH)
print("retracted", key)
PY
bash "$ROOT/scripts/commit_prospective_v2_gated_ledger.sh" "prospective v2: retract orphan ledger ${KEY}"