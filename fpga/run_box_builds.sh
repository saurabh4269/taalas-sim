#!/usr/bin/env bash
# Sequential box FPGA builds. Each step is a real executable timed with
# /usr/bin/time -v (not a bash function: /usr/bin/time cannot exec those,
# which is why openxc7_install and xc7a200t_full exited 127). The script
# continues on failure and records results/fpga_box_status.json.
#
# The pipelined ECP5 proj_ctrl step is skipped: nextpnr did not converge
# after ~7.5 h at ~20k overused wires. The unpipelined 54.5 MHz result stands.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
LOGS=/workspace/taalas-research/logs
mkdir -p "$LOGS"
ST=$ROOT/results/fpga_box_status.json
echo '{}' > "$ST"
export GITHUB_TOKEN=$(gh auth token 2>/dev/null || true)
rec(){ python3 - "$ST" "$1" "$2" "$3" <<'P'
import json,sys,time
p,k,rc,log=sys.argv[1:]
d=json.load(open(p))
d[k]={"exit":int(rc),"log":log,"time":time.strftime("%F %T %Z")}
json.dump(d,open(p,"w"),indent=2)
open(p,"a").write("\n")
P
}
step(){
  local n=$1; shift
  # The step log lives under runs/ and is line-buffered. The 00:30 IST
  # logs/fpga_xc7a200t_full.log stopped at exactly 4096 bytes (one stdio
  # block). These scripts do not cap it; a copy is still written to logs/
  # after the step so a truncated live file is not the only record.
  local runlog="$ROOT/runs/fpga/step_${n}.log"
  mkdir -p "$ROOT/runs/fpga"
  echo "== $n $(date)" | tee -a "$ROOT/runs/fpga/status.log"
  local rc=0
  if command -v stdbuf >/dev/null 2>&1; then
    /usr/bin/time -v -o "$LOGS/fpga_$n.time" stdbuf -oL -eL "$@" > "$runlog" 2>&1
    rc=$?
  else
    /usr/bin/time -v -o "$LOGS/fpga_$n.time" "$@" > "$runlog" 2>&1
    rc=$?
  fi
  cp -f "$runlog" "$LOGS/fpga_$n.log" 2>/dev/null || true
  if [ ! -s "$LOGS/fpga_$n.time" ]; then
    echo "warning: $LOGS/fpga_$n.time is empty (exit $rc); step log is $runlog" | tee -a "$ROOT/runs/fpga/status.log"
  fi
  echo "$n exit $rc" | tee -a "$ROOT/runs/fpga/status.log"
  rec "$n" "$rc" "$runlog"
  return 0
}
cd "$ROOT"
step openxc7_install "$ROOT/fpga/install_openxc7.sh"
# pack, not place. The 01:37 IST netlist was 208% SLICE_LUTX (L-30).
# Place is fpga/run_xc7_box.sh with no argument, and only after pack is under 100%.
step xc7a200t_full "$ROOT/fpga/run_xc7_box.sh" pack
echo ALL_DONE "$(date)"
