#!/usr/bin/env bash
# Copy allowlisted tree from tools/anon_mirror_manifest.txt (no .git).
# Prefer tools/make_anon_export.sh for scrub, fit-anchor snapshot, and tarball.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:?usage: make_anon_mirror.sh DEST_DIR}"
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
  line="${line%/}"
  src="${ROOT}/${line}"
  if [[ ! -e "$src" ]]; then
    echo "manifest entry missing from checkout: $line" >&2
    exit 1
  fi
  dest_parent="$(dirname "$DEST/$line")"
  mkdir -p "$dest_parent"
  if [[ -f "$src" ]]; then
    rsync -a "$src" "$DEST/$line"
  elif [[ -d "$src" ]]; then
    extra_exclude=()
    if [[ "$(basename "$line")" == "eval" ]]; then
      extra_exclude+=(--exclude 'test_anon_tools.py')
    fi
    if [[ "$(basename "$line")" == "fpga" ]]; then
      while IFS= read -r -d '' pyf; do
        rel="${pyf#"$src/"}"
        mkdir -p "$DEST/$line/$(dirname "$rel")"
        rsync -a "$pyf" "$DEST/$line/$rel"
      done < <(find "$src" -name '*.py' -print0)
    else
      rsync -a \
        --exclude '.git/' \
        --exclude '__pycache__/' \
        --exclude '*.pyc' \
        "${extra_exclude[@]}" \
        "$src/" "$DEST/$line/"
    fi
  else
    echo "manifest entry not file or dir: $line" >&2
    exit 1
  fi
done < "$MANIFEST"

find "$DEST" -name '.git' -prune -exec rm -rf {} + 2>/dev/null || true

# Receipt JSON for eval/pipeline (scrubbed later by tools/scrub_anon_mirror.sh).
mkdir -p "$DEST/results"
if [[ -d "$ROOT/results" ]]; then
  find "$ROOT/results" -maxdepth 1 \( -name 'p_storage_P*.json' -o -name '*_OP_*_P*.json' \) -print0 |
    while IFS= read -r -d '' jf; do
      cp -f "$jf" "$DEST/results/$(basename "$jf")"
    done
fi
# Matched-v2 reuse campaign receipts (independent verify, cosim, incremental benefit, frame audits).
if [[ -d "$ROOT/results/matched_v2/reuse/committed" ]]; then
  mkdir -p "$DEST/results/matched_v2/reuse/committed"
  find "$ROOT/results/matched_v2/reuse/committed" -maxdepth 1 -name '*.json' -print0 |
    while IFS= read -r -d '' jf; do
      cp -f "$jf" "$DEST/results/matched_v2/reuse/committed/$(basename "$jf")"
    done
fi
if [[ -d "$DEST/sealed/prospective_v1" ]]; then
  find "$DEST/sealed/prospective_v1" -name 'p_storage_*.json' -print0 |
    while IFS= read -r -d '' jf; do
      cp -f "$jf" "$DEST/results/$(basename "$jf")"
    done
fi

if [[ "${ANON_SCRUB_AFTER_MIRROR:-0}" == "1" ]]; then
  bash "${ROOT}/tools/scrub_anon_mirror.sh" "$DEST"
  echo "mirror tree scrubbed: $DEST"
else
  echo "mirror tree staged (not scrubbed): $DEST"
  echo "hint: tools/make_anon_export.sh scrubs; or ANON_SCRUB_AFTER_MIRROR=1" >&2
fi