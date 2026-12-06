#!/bin/sh
# Prints the 2-layer Artix commands. Does not start nextpnr.
# Run them on the box only after the full-model job has exited, in a
# second worktree. Do not run them in the checkout that owns runs/fpga/full.
set -eu
cat <<'EOF'
git worktree add /workspace/taalas-research/slice2 main
cd /workspace/taalas-research/slice2
# Place writes runs/fpga/slice2/chip_placed.json at 40 ns.
# CLK_NS is the XDC period. STAGE=route does not read the XDC again.
LAYERS=2 STAGE=place CLK_NS=40 PLACER=static fpga/run_xc7_box.sh slice
# router1 has not been tried. CLK_NS on this line does not retarget the
# clock; the placed JSON already has 40 ns. The line refuses to start
# if chip_placed.json is missing.
LAYERS=2 STAGE=route CLK_NS=40 ROUTER=router1 fpga/run_xc7_box.sh slice
EOF
