# Resolve Xilinx simulation/blackbox libraries for Yosys Nexys / xc7 flows.
# Source from bash: `. fpga/yosys/xilinx_libs.sh`
set -eu
YO=${YOSYS_DATDIR:-/usr/share/yosys}
if [ -n "${YOSYS_XILINX_CELLS:-}" ] && [ -f "${YOSYS_XILINX_CELLS}" ]; then
  CELLS_SIM=$YOSYS_XILINX_CELLS
else
  for cand in \
    "$YO/xilinx/cells_sim.v" \
    /usr/share/yosys/xilinx/cells_sim.v
  do
    if [ -f "$cand" ]; then
      CELLS_SIM=$cand
      break
    fi
  done
fi
if [ -z "${CELLS_SIM:-}" ] || [ ! -f "$CELLS_SIM" ]; then
  echo "xilinx_libs: missing cells_sim.v (set YOSYS_XILINX_CELLS)" >&2
  return 2 2>/dev/null || exit 2
fi
if [ -n "${YOSYS_XILINX_CELLS_XTRA:-}" ] && [ -f "${YOSYS_XILINX_CELLS_XTRA}" ]; then
  CELLS_XTRA=$YOSYS_XILINX_CELLS_XTRA
else
  for cand in \
    "$(dirname "$CELLS_SIM")/cells_xtra.v" \
    "$YO/xilinx/cells_xtra.v"
  do
    if [ -f "$cand" ]; then
      CELLS_XTRA=$cand
      break
    fi
  done
fi
export YOSYS_XILINX_CELLS=$CELLS_SIM
export YOSYS_XILINX_CELLS_XTRA=${CELLS_XTRA:-}
export CELLS_SIM CELLS_XTRA