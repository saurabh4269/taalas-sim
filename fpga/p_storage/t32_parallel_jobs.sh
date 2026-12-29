#!/usr/bin/env bash
# Suggest PARALLEL_JOBS for T32 OOC from MemAvailable and observed peak RSS per corner.
set -euo pipefail
MEMCAP_KIB=${MEMCAP_KIB:-9437184}
# Conservative planning peak (KiB): nextpnr on 1k-LUT6_2 INIT tops observed ~2–3 GiB RSS.
PEAK_KIB=${T32_PEAK_RSS_KIB:-3145728}
AVAIL_KIB=$(awk '/MemAvailable:/{print $2; exit}' /proc/meminfo)
HEADROOM_NUM=${T32_PARALLEL_HEADROOM_NUM:-9}
HEADROOM_DEN=${T32_PARALLEL_HEADROOM_DEN:-10}
JOBS=$(( (AVAIL_KIB * HEADROOM_NUM / HEADROOM_DEN) / PEAK_KIB ))
if [ "$JOBS" -lt 1 ]; then
  JOBS=1
fi
MAX=${T32_PARALLEL_JOBS_MAX:-4}
if [ "$JOBS" -gt "$MAX" ]; then
  JOBS=$MAX
fi
echo "$JOBS"