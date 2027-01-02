#!/usr/bin/env bash
# Run sealed scorer after 50/50 ledger (restore gated receipts from archive branch).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
ARCHIVE_BRANCH=${PROSPECTIVE_V2_ARCHIVE_BRANCH:-cursor/prospective-v2-receipt-archive}
OUT=results/matched_v2/prospective_v2/seals/prospective_multi_image_v2_score.json

git fetch origin "$ARCHIVE_BRANCH"
paths=$(PYTHONPATH="$ROOT" python3 -c "
from eval.matched_v2.prospective_v2.constants import PLANNED_CELLS
from eval.matched_v2.prospective_v2.hash_ledger import load_ledger
doc = load_ledger()
n = len(doc.get('entries', []))
if n < PLANNED_CELLS:
    raise SystemExit(f'ledger has {n}/{PLANNED_CELLS} entries; refusing score')
paths = []
for row in doc['entries']:
    paths.append(row['receipt_path'])
    paths.append(row['nextpnr_log_path'])
print(' '.join(paths))
")

# shellcheck disable=SC2086
git checkout "origin/$ARCHIVE_BRANCH" -- $paths

extra_paths=$(PYTHONPATH="$ROOT" python3 -c "
from eval.matched_v2.prospective_v2.constants import ROOT
from eval.matched_v2.prospective_v2.hash_ledger import load_ledger
from eval.matched_v2.prospective_v2.receipt_archive_paths import all_paths_for_cell_key
seen = set()
out = []
for row in load_ledger().get('entries', []):
    for p in all_paths_for_cell_key(row['cell_key']):
        rel = str(p.relative_to(ROOT))
        if rel not in seen:
            seen.add(rel)
            out.append(rel)
print(' '.join(out))
")
git checkout "origin/$ARCHIVE_BRANCH" -- results/matched_v2/prospective_v2/memory_archives 2>/dev/null || true
audit_paths=$(git ls-tree -r --name-only "origin/$ARCHIVE_BRANCH" -- 'results/matched_v2/prospective_v2/runs' | grep -F '.loaded_memory_audit.json' || true)
if [ -n "$audit_paths" ]; then
  # shellcheck disable=SC2086
  git checkout "origin/$ARCHIVE_BRANCH" -- $audit_paths 2>/dev/null || true
fi
if [ -n "$extra_paths" ]; then
  # shellcheck disable=SC2086
  git checkout "origin/$ARCHIVE_BRANCH" -- $extra_paths 2>/dev/null || true
fi

PYTHONPATH="$ROOT" python3 -m eval.matched_v2.prospective_v2.backfill_loaded_memory_audits

PRIMARY_OUT="${OUT%.json}_primary_frozen.json"
PYTHONPATH="$ROOT" python3 -m eval.matched_v2.prospective_v2.score --score-out "$PRIMARY_OUT"
PYTHONPATH="$ROOT" python3 -m eval.matched_v2.prospective_v2.reconcile_gated_memory_archives
PYTHONPATH="$ROOT" python3 -m eval.matched_v2.prospective_v2.score_integrity_sidecar \
  --score-in "$PRIMARY_OUT" --score-out "$OUT"
PYTHONPATH="$ROOT" python3 -m eval.matched_v2.prospective_v2.score_supplementary_wp02_matched_reference \
  --primary-score "$PRIMARY_OUT"
echo "primary frozen score: $PRIMARY_OUT"
echo "annotated score: $OUT"