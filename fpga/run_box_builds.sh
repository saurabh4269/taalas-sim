#!/usr/bin/env bash
# Sequential box FPGA builds. Each step logs to logs/fpga_<step>.log, records
# results/fpga_box_status.json, and the script continues on failure.
#  1. ECP5 pipelined proj_ctrl on LFE5U-45F
#  2. openXC7 install via nix (toolchain-nix devshell + prebuilt-by-nix artix7 chipdb)
#  3. xc7a200t full-model synth (yosys 0.62) + nextpnr-xilinx + bitstream
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd); LOGS=/workspace/taalas-research/logs; mkdir -p $LOGS
ST=$ROOT/results/fpga_box_status.json; echo '{}' > $ST
export GITHUB_TOKEN=$(gh auth token 2>/dev/null)
rec(){ python3 - "$ST" "$1" "$2" "$3" <<'P'
import json,sys,time
p,k,rc,log=sys.argv[1:]; d=json.load(open(p)); d[k]={"exit":int(rc),"log":log,"time":time.strftime("%F %T %Z")}; json.dump(d,open(p,"w"),indent=2)
P
}
step(){ n=$1; shift; echo "== $n $(date)" ; /usr/bin/time -v -o $LOGS/fpga_$n.time "$@" > $LOGS/fpga_$n.log 2>&1; rc=$?; echo "$n exit $rc"; rec $n $rc $LOGS/fpga_$n.log; }
cd $ROOT
# 1
step ecp5_proj_pipe env PIPE=1 fpga/run_fpga.sh proj 45k 100
[ -f runs/fpga/proj_45k_pipe/report.json ] && python3 fpga/summarize.py proj 45k_pipe >> $LOGS/fpga_ecp5_proj_pipe.log 2>&1 || true
# 2
EXC=$ROOT/env/openxc7.sh
inst(){ sudo -E env "PATH=$PATH" NIX_CONFIG="access-tokens = github.com=$GITHUB_TOKEN
experimental-features = nix-command flakes" nix print-dev-env "git+https://github.com/openXC7/toolchain-nix" > $EXC.tmp && mv $EXC.tmp $EXC; }
step openxc7_install inst
# 3
full(){
  source $ROOT/env/eda.sh
  CELLS=$DEVSHELL_DIR/share/yosys/xilinx/cells_sim.v
  YOSYS_XILINX_CELLS=$CELLS fpga/run_full.sh synth || echo "synth failed"
  ( set -e; source $EXC
    command -v nextpnr-xilinx; echo "ARTIX7_CHIPDB=${ARTIX7_CHIPDB:-}"
    CHIPDB=$(find -L ${ARTIX7_CHIPDB:-/nonexistent} -name 'xc7a200tfbg676*.bin' | head -1); echo "CHIPDB=$CHIPDB"
    test -f "$CHIPDB"
    export CHIPDB YOSYS_XILINX_CELLS=$CELLS REUSE_SYNTH=1
    fpga/run_full.sh pnr
    O=runs/fpga/full
    PYTHONPATH=${PYTHONPATH:-} python3 -m fasm2frames --part xc7a200tfbg676-1 --db-root "${PRJXRAY_DB_DIR:-}/artix7" $O/chip.fasm > $O/chip.frames \
      || fasm2frames --part xc7a200tfbg676-1 --db-root "${PRJXRAY_DB_DIR:-}/artix7" $O/chip.fasm $O/chip.frames
    xc7frames2bit --part_file "${PRJXRAY_DB_DIR:-}/artix7/xc7a200tfbg676-1/part.yaml" --part_name xc7a200tfbg676-1 --frm_file $O/chip.frames --output_file $O/chip.bit
    ls -l $O/chip.bit
  )
}
step xc7a200t_full full
echo ALL_DONE $(date)
