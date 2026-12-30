#!/usr/bin/env bash
# Export an anonymised allowlisted source mirror (no git history) for external review.
# Usage: tools/make_anon_mirror.sh [DEST_DIR]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:-${ROOT}/../taalas-sim-anon-mirror}"
MANIFEST="${ROOT}/tools/anon_mirror_manifest.txt"

if [[ -e "$DEST" ]]; then
  echo "refusing to overwrite existing destination: $DEST" >&2
  exit 1
fi

if [[ ! -f "$MANIFEST" ]]; then
  echo "missing manifest: $MANIFEST" >&2
  exit 1
fi

mkdir -p "$DEST"

while IFS= read -r line || [[ -n "$line" ]]; do
  line="${line%%#*}"
  line="$(echo "$line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  [[ -z "$line" ]] && continue
  src="${ROOT}/${line}"
  if [[ ! -e "$src" ]]; then
    echo "manifest entry missing from checkout: $line" >&2
    exit 1
  fi
  dest_parent="$(dirname "$DEST/$line")"
  mkdir -p "$dest_parent"
  if [[ -d "$src" ]]; then
    rsync -a \
      --exclude '.git/' \
      --exclude '*.pdf' \
      --exclude '__pycache__/' \
      --exclude '*.pyc' \
      "$src/" "$DEST/$line/"
  else
    rsync -a "$src" "$DEST/$line"
  fi
done < "$MANIFEST"

# Never ship VCS metadata even if a manifest path is mis-edited.
find "$DEST" -name '.git' -prune -exec rm -rf {} + 2>/dev/null || true

bash "${ROOT}/tools/scrub_anon_mirror.sh" "$DEST"

cat >"$DEST/README_ANON_MIRROR.txt" <<'EOF'
Anonymised allowlisted export (no git history).

This tree is intentionally incomplete for EDA replay: T32 freeze verification uses
git worktrees at the fit anchor inside a full repository checkout.

Rebuild the anonymised PDF from a complete checkout with receipts:
  make track-c-pipeline && make -C paper/track_c anon
  bash tools/check_track_c_anon_pdf.sh paper/track_c/main_anon.pdf
EOF

printf 'Anonymised mirror written to: %s\n' "$DEST"