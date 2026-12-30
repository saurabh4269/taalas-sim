#!/usr/bin/env bash
# Scrub deanonymising strings from an exported mirror tree. Fails closed on residue.
set -euo pipefail

DEST="${1:?usage: scrub_anon_mirror.sh DEST_DIR}"
if [[ ! -d "$DEST" ]]; then
  echo "missing destination directory: $DEST" >&2
  exit 1
fi

MAIN_TEX="$DEST/paper/track_c/main.tex"
if [[ -f "$MAIN_TEX" ]]; then
  python3 - "$MAIN_TEX" <<'PY'
import re
import sys
from pathlib import Path

path = Path(sys.argv[1])
text = path.read_text()
anon_author = r"""\author{\IEEEauthorblockN{Anonymous submission}
\IEEEauthorblockA{FCCM 2027 long paper (Track~C)}}"""
text = re.sub(
    r"\\ifdefined\\ANON.*?\\fi",
    anon_author,
    text,
    count=1,
    flags=re.DOTALL,
)
text = text.replace(
    "Indian Institute of Technology Bombay",
    "[REDACTED INSTITUTION]",
)
text = text.replace("Saurabh Gupta", "[REDACTED]")
path.write_text(text)
PY
fi

FORBIDDEN=(
  'saurabh4269'
  'Saurabh Gupta'
  'Indian Institute of Technology Bombay'
  'iitb.ac.in'
  'Mumbai, India'
  '/home/'
  '/workspace/'
  'github.com/saurabh4269'
)

# Path and host redaction on text-bearing files only (not binary).
while IFS= read -r -d '' f; do
  if file -b --mime-type "$f" | grep -q '^text/'; then
    sed -i \
      -e 's#/home/[^"<> ]*#[REDACTED_HOME]#g' \
      -e 's#/workspace/[^"<> ]*#[REDACTED_WORKSPACE]#g' \
      -e 's#https://github.com/saurabh4269/taalas-sim#[REDACTED_REPO]#g' \
      -e 's/saurabh4269/[REDACTED_USER]/gi' \
      -e 's/Saurabh Gupta/[REDACTED]/g' \
      -e 's/Indian Institute of Technology Bombay/[REDACTED INSTITUTION]/g' \
      "$f"
  fi
done < <(find "$DEST" -type f -print0)

for needle in "${FORBIDDEN[@]}"; do
  if grep -RqiF "$needle" "$DEST" 2>/dev/null; then
    echo "scrub failed: forbidden string remains: $needle" >&2
    grep -RniF "$needle" "$DEST" | head -20 >&2 || true
    exit 1
  fi
done

echo "scrub ok: $DEST"