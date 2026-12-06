# Source from a box-queue script. Does not start a tool.
# box_queue_guard <output-dir>
box_queue_guard() {
  out=${1:-}
  case "$out" in
    ""|*/runs/fpga/full|*/runs/fpga/full/*)
      echo "refusing output path: ${out:-<empty>}" >&2
      exit 2
      ;;
  esac
  if ps -eo args 2>/dev/null | grep -E '[n]extpnr.*runs/fpga/full|[y]osys.*runs/fpga/full' >/dev/null 2>&1; then
    echo "a tool is still using runs/fpga/full. Not starting." >&2
    exit 2
  fi
}
