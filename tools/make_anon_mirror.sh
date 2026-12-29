#!/usr/bin/env bash
# Export an anonymised source mirror (no git history) for external review or HotCRP upload prep.
# Usage: tools/make_anon_mirror.sh [DEST_DIR]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:-${ROOT}/../taalas-sim-anon-mirror}"

if [[ -e "$DEST" ]]; then
  echo "refusing to overwrite existing destination: $DEST" >&2
  exit 1
fi

mkdir -p "$DEST"

# Content tree without VCS, build junk, secrets, or box logs.
rsync -a \
  --exclude '.git/' \
  --exclude '.venv/' \
  --exclude 'runs/' \
  --exclude 'logs/' \
  --exclude 'env/openxc7.sh' \
  --exclude '**/*.log' \
  --exclude 'paper/track_c/main.pdf' \
  --exclude 'paper/track_c/main_anon.pdf' \
  --exclude 'paper/main_anon.pdf' \
  "$ROOT/" "$DEST/"

# Scrub host paths and identity strings from committed JSON receipts (best-effort).
find "$DEST/results" -name '*.json' -type f 2>/dev/null | while read -r f; do
  sed -i \
    -e 's#/home/[^/"]*#[REDACTED_HOME]#g' \
    -e 's#/workspace/[^/"]*#[REDACTED_WORKSPACE]#g' \
    -e 's#https://github.com/[^/]*/taalas-sim#[REDACTED_REPO]#g' \
    -e 's/saurabh4269/[REDACTED_USER]/gi' \
    -e 's/saurabh/[REDACTED]/gi' \
    -e 's/gupta/[REDACTED]/gi' \
    -e 's/iitb/[REDACTED]/gi' \
    "$f" 2>/dev/null || true
done

# Drop AI / machine identity from README-style paths if mirrored.
find "$DEST" -type f \( -name '*.md' -o -name '*.tex' -o -name '*.sh' \) \
  -print0 2>/dev/null | xargs -0 -r sed -i \
    -e 's#/home/[^ ]*#[REDACTED_HOME]#g' \
    -e 's#/workspace/[^ ]*#[REDACTED_WORKSPACE]#g' \
    -e 's#https://github.com/saurabh4269/taalas-sim#[REDACTED_REPO]#g' \
    2>/dev/null || true

printf 'Anonymised mirror written to: %s\n' "$DEST"
printf 'Rebuild anonymised PDF from mirror: make track-c-pipeline && make -C paper/track_c anon\n'