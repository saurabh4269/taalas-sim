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
  echo "== $n $(date)"
  /usr/bin/time -v -o "$LOGS/fpga_$n.time" "$@" > "$LOGS/fpga_$n.log" 2>&1
  local rc=$?
  echo "$n exit $rc"
  rec "$n" "$rc" "$LOGS/fpga_$n.log"
  return 0
}
cd "$ROOT"
step openxc7_install "$ROOT/fpga/install_openxc7.sh"
step xc7a200t_full "$ROOT/fpga/run_xc7_box.sh"
echo ALL_DONE "$(date)"
