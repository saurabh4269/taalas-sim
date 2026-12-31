#!/usr/bin/env bash
# Copy allowlisted export tree from tools/anon_ship_manifest.txt (no .git).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:?usage: make_anon_mirror.sh DEST_DIR}"
MANIFEST="${ROOT}/tools/anon_ship_manifest.txt"

if [[ -e "$DEST" ]]; then
  echo "refusing to overwrite existing destination: $DEST" >&2
  exit 1
fi

if [[ ! -f "$MANIFEST" ]]; then
  echo "missing manifest: $MANIFEST" >&2
  exit 1
fi

mkdir -p "$DEST"

TRACK_C_BUILD_EXCLUDES=(
  --exclude '*.aux'
  --exclude '*.log'
  --exclude '*.out'
  --exclude '*.fls'
  --exclude '*.fdb_latexmk'
  --exclude '*.synctex.gz'
  --exclude '*.pdf'
  --exclude '__pycache__/'
  --exclude '*.pyc'
)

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
    extra_exclude=(--exclude '.git/' --exclude '__pycache__/' --exclude '*.pyc')
    if [[ "$(basename "$line")" == "eval" ]]; then
      extra_exclude+=(--exclude 'test_anon_tools.py')
    fi
    if [[ "$(basename "$line")" == "fpga" ]]; then
      while IFS= read -r -d '' pyf; do
        rel="${pyf#"$src/"}"
        mkdir -p "$DEST/$line/$(dirname "$rel")"
        rsync -a "$pyf" "$DEST/$line/$rel"
      done < <(find "$src" -name '*.py' -print0)
    elif [[ "$line" == "paper/track_c/generated" ]]; then
      rsync -a "${TRACK_C_BUILD_EXCLUDES[@]}" "$src/" "$DEST/$line/"
    else
      rsync -a "${extra_exclude[@]}" "$src/" "$DEST/$line/"
    fi
  else
    echo "manifest entry not file or dir: $line" >&2
    exit 1
  fi
done < "$MANIFEST"

find "$DEST" -name '.git' -prune -exec rm -rf {} + 2>/dev/null || true

mkdir -p "$DEST/results"
if [[ -d "$ROOT/results" ]]; then
  find "$ROOT/results" -maxdepth 1 \( -name 'p_storage_P*.json' -o -name '*_OP_*_P*.json' \) -print0 |
    while IFS= read -r -d '' jf; do
      cp -f "$jf" "$DEST/results/$(basename "$jf")"
    done
fi
if [[ -d "$DEST/sealed/prospective_v1" ]]; then
  find "$DEST/sealed/prospective_v1" -name 'p_storage_*.json' -print0 |
    while IFS= read -r -d '' jf; do
      cp -f "$jf" "$DEST/results/$(basename "$jf")"
    done
fi

# Export reviewers install analysis requirements (no scrubbed VCS line).
if [[ -f "$DEST/requirements-analysis.txt" ]]; then
  cp -f "$DEST/requirements-analysis.txt" "$DEST/requirements.txt"
fi

echo "export mirror staged: $DEST"