# Re-run stall backpressure reports on an existing matched_v2 Vivado run.
# Usage: vivado -mode batch -source tools/vivado_reprobe_stall_backpressure.tcl -tclargs RUN_ROOT

set run_root [file normalize [lindex $argv 0]]
if {$run_root eq ""} {
  error "usage: -tclargs RUN_ROOT"
}
set proj [file join $run_root matched_v2.xpr]
if {![file exists $proj]} {
  error "missing project $proj"
}
set routed_dcp [file join $run_root post_route_routed.dcp]
open_project $proj
set repo [file normalize [file dirname [info script]]/..]
source [file join $repo fpga vivado matched_v2_stall_backpressure.tcl]
set report_dir [file join $run_root reports]
if {[file exists $routed_dcp]} {
  open_checkpoint $routed_dcp
} else {
  open_run synth_1
  opt_design
  place_design
  route_design
  catch {phys_opt_design}
  catch {write_checkpoint -force $routed_dcp}
}
matched_v2_write_stall_backpressure_reports $report_dir
close_project