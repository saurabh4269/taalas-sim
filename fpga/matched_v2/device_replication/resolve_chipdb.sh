#!/usr/bin/env bash
# Emit CHIPDB path for a part stem (e.g. xc7a100tcsg324) from ARTIX7_CHIPDB.
set -euo pipefail
STEM=${1:?part stem like xc7a100tcsg324}
DIR=${ARTIX7_CHIPDB:?ARTIX7_CHIPDB not set}
for cand in \
  "$DIR/${STEM}.bin" \
  "$DIR/${STEM}-1.bin" \
  "$DIR/${STEM}c.bin" \
  "$DIR/${STEM}c-1.bin"
do
  if [ -f "$cand" ]; then
    echo "$cand"
    exit 0
  fi
done
echo "no chipdb for ${STEM} under $DIR" >&2
ls -1 "$DIR" 2>/dev/null | head -20 >&2 || true
exit 1