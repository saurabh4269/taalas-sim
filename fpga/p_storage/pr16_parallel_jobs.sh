#!/usr/bin/env bash
# Suggest PARALLEL_JOBS for PR16 (128×128, N=16384) OOC from MemAvailable (same scale as T16).
set -euo pipefail
MEMCAP_KIB=${MEMCAP_KIB:-9437184}
PEAK_KIB=${PR16_PEAK_RSS_KIB:-3145728}
AVAIL_KIB=$(awk '/MemAvailable:/{print $2; exit}' /proc/meminfo)
HEADROOM_NUM=${PR16_PARALLEL_HEADROOM_NUM:-9}
HEADROOM_DEN=${PR16_PARALLEL_HEADROOM_DEN:-10}
JOBS=$(( (AVAIL_KIB * HEADROOM_NUM / HEADROOM_DEN) / PEAK_KIB ))
if [ "$JOBS" -lt 1 ]; then
  JOBS=1
fi
MAX=${PR16_PARALLEL_JOBS_MAX:-4}
if [ "$JOBS" -gt "$MAX" ]; then
  JOBS=$MAX
fi
echo "$JOBS"