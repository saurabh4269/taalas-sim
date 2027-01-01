#!/usr/bin/env bash
# Push one or all gated cells to cursor/prospective-v2-receipt-archive (append-only, ADR-145).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
ARCHIVE_BRANCH=${PROSPECTIVE_V2_ARCHIVE_BRANCH:-cursor/prospective-v2-receipt-archive}
WT="$ROOT/.worktrees/prospective-v2-receipt-archive"
README=results/matched_v2/prospective_v2/RECEIPT_ARCHIVE_BRANCH.md

usage() {
  echo "usage: $0 --cell-key MI2_B0K/P64/s7/bram" >&2
  echo "       $0 --all-on-disk" >&2
  echo "       $0 --all-ledger" >&2
  exit 2
}

CELL_KEY=""
MODE=""
while [ $# -gt 0 ]; do
  case "$1" in
    --cell-key) CELL_KEY=$2; shift 2 ;;
    --all-on-disk) MODE=on_disk; shift ;;
    --all-ledger) MODE=ledger; shift ;;
    -h|--help) usage ;;
    *) echo "unknown arg $1" >&2; usage ;;
  esac
done

ensure_worktree() {
  mkdir -p "$ROOT/.worktrees"
  git fetch origin "$ARCHIVE_BRANCH" 2>/dev/null || true
  if [ -d "$WT/.git" ] || [ -f "$WT/.git" ]; then
    git -C "$WT" fetch origin "$ARCHIVE_BRANCH" 2>/dev/null || true
    git -C "$WT" checkout "$ARCHIVE_BRANCH" 2>/dev/null || git -C "$WT" checkout -B "$ARCHIVE_BRANCH" "origin/$ARCHIVE_BRANCH"
    git -C "$WT" reset --hard "origin/$ARCHIVE_BRANCH" 2>/dev/null || true
    return
  fi
  if git show-ref --verify --quiet "refs/remotes/origin/$ARCHIVE_BRANCH"; then
    git worktree add "$WT" "origin/$ARCHIVE_BRANCH"
    return
  fi
  git worktree add -b "$ARCHIVE_BRANCH" "$WT" "$(git rev-parse HEAD)"
  if [ ! -f "$WT/$README" ]; then
    mkdir -p "$(dirname "$WT/$README")"
    cp "$ROOT/$README" "$WT/$README" 2>/dev/null || cat >"$WT/$README" <<'EOF'
# Prospective v2 receipt archive branch

Append-only gated artifacts per cell. Not merged to `main` until 50/50.
`score.py` must not read this branch before the cohort is complete.
EOF
  fi
  if [ -f "$ROOT/$README" ]; then
    cp "$ROOT/$README" "$WT/$README"
  fi
  git -C "$WT" add -f "$README" 2>/dev/null || true
  git -C "$WT" diff --cached --quiet || git -C "$WT" commit -m "prospective v2: init receipt archive branch policy [skip ci]"
}

push_cell() {
  local key=$1
  mapfile -t rels < <(PYTHONPATH="$ROOT" python3 -c "
from eval.matched_v2.prospective_v2.receipt_archive_paths import all_paths_for_cell_key
from eval.matched_v2.prospective_v2.constants import ROOT
key = '''$key'''
for p in all_paths_for_cell_key(key):
    print(p.relative_to(ROOT))
")
  if [ "${#rels[@]}" -eq 0 ]; then
    echo "no files for $key" >&2
    return 1
  fi
  for rel in "${rels[@]}"; do
  mkdir -p "$WT/$(dirname "$rel")"
  cp -a "$ROOT/$rel" "$WT/$rel"
  done
  git -C "$WT" add -f "${rels[@]}"
  if git -C "$WT" diff --cached --quiet; then
    echo "archive unchanged $key"
    return 0
  fi
  git -C "$WT" commit -m "prospective v2 archive: ${key} [skip ci]"
}

ensure_worktree

keys=()
if [ -n "$CELL_KEY" ]; then
  keys=("$CELL_KEY")
elif [ "$MODE" = on_disk ]; then
  mapfile -t keys < <(PYTHONPATH="$ROOT" python3 -c "from eval.matched_v2.prospective_v2.receipt_archive_paths import published_cell_keys; print('\n'.join(published_cell_keys()))")
elif [ "$MODE" = ledger ]; then
  mapfile -t keys < <(PYTHONPATH="$ROOT" python3 -c "from eval.matched_v2.prospective_v2.receipt_archive_paths import ledger_cell_keys; print('\n'.join(ledger_cell_keys()))")
else
  usage
fi

failed=0
for k in "${keys[@]}"; do
  [ -z "$k" ] && continue
  push_cell "$k" || failed=1
done

attempt=0
max=8
until [ "$attempt" -ge "$max" ]; do
  if git -C "$WT" push origin "HEAD:$ARCHIVE_BRANCH"; then
    echo "pushed ${#keys[@]} cell(s) to origin/$ARCHIVE_BRANCH"
    exit "$failed"
  fi
  attempt=$((attempt + 1))
  git -C "$WT" fetch origin "$ARCHIVE_BRANCH"
  git -C "$WT" rebase "origin/$ARCHIVE_BRANCH" || git -C "$WT" rebase --abort
  sleep $((2 ** attempt))
done
echo "archive push failed" >&2
exit 1