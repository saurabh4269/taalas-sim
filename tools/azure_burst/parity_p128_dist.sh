#!/usr/bin/env bash
# Parity job: rerun the box's P=128 dist OOC storage build on the farm. MODE=A routes the box's own
# netlist.json; MODE=B re-synthesises with the same synth.ys, then routes. Same nextpnr command as the box
# (default seed, no --threads), so identical tools + inputs should give identical outputs.
set -uo pipefail
MODE=$1; R=runs/fpga/p_storage_P128_dist; W=runs/parity_$MODE; mkdir -p $W
sha256sum $R/netlist.json > $W/box_netlist.sha256
if [ "$MODE" = B ]; then
  cp $R/netlist.json $W/box_netlist.json
  /usr/bin/time -v -o $W/yosys.time yosys -l $W/yosys.log -s $R/synth.ys > /dev/null; echo "yosys_rc=$?" >> $W/rc
  sha256sum $R/netlist.json > $W/farm_netlist.sha256
fi
cp $R/netlist.json $W/netlist.json
/usr/bin/time -v -o $W/nextpnr.time nextpnr-xilinx --xdc fpga/constraints/p_storage_ooc.xdc --freq 100000000 \
  --chipdb $ARTIX7_CHIPDB/xc7a200tsbg484.bin --json $W/netlist.json --write $W/routed.json --fasm $W/routed.fasm \
  > $W/nextpnr.log 2>&1; rc=$?; echo "nextpnr_rc=$rc" >> $W/rc
sha256sum $W/routed.json $W/routed.fasm > $W/routed.sha256
grep -E "Max frequency|SLICE_LUTX|LUT" $W/nextpnr.log | tail -12 > $W/summary.txt
grep -q '=[^0]' $W/rc && exit 1
[ -s $W/routed.json ] || exit 1
exit 0
