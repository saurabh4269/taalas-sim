#!/usr/bin/env bash
# Install a shard JSON if identity+FASM verify; skip if canonical shard is already valid.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
SRC=${1:?shard json path}
PY="${ROOT}/.venv/bin/python3"
[ -x "$PY" ] || PY=python3
SAFE=$(basename "$SRC")
DEST="$ROOT/results/matched_v2/reuse/p64_arbiter_full/shards/$SAFE"
WORK_ROOT="$ROOT/results/matched_v2/reuse/p64_arbiter_full"
if [ -f "$DEST" ] && "$PY" -c "
import json,sys
d=json.load(open('$DEST'))
c=d.get('probe_counts') or {}
n=int(c.get('n_probes',d.get('n_probes',0)))
sys.exit(0 if n>=256 and d.get('sample_step',1)==1 else 1)
" 2>/dev/null; then
  "$PY" -c "
import sys
from pathlib import Path
sys.path.insert(0,'$ROOT')
from fpga.matched_v2.reuse.p64_arbiter_shard_identity import check_shard_file
errs=check_shard_file(Path('$DEST'), work_root=Path('$WORK_ROOT'), check_fasm=True)
sys.exit(0 if not errs else 1)
" && { echo "Canonical $DEST already valid"; exit 0; }
fi
cp "$SRC" "$DEST"
"$PY" -c "
import sys
from pathlib import Path
sys.path.insert(0,'$ROOT')
from fpga.matched_v2.reuse.p64_arbiter_shard_identity import check_shard_file
errs=check_shard_file(Path('$DEST'), work_root=Path('$WORK_ROOT'), check_fasm=True)
if errs:
    for e in errs: print(e, file=sys.stderr)
    sys.exit(1)
print('OK installed', '$DEST')
"