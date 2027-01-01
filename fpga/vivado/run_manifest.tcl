# Manifest-driven Vivado synthesis and implementation.
# Usage (external host only):
#   vivado -mode batch -source fpga/vivado/run_manifest.tcl -tclargs path/to/manifest.json

set manifest [lindex $argv 0]
if {$manifest eq ""} {
  error "usage: vivado -mode batch -source fpga/vivado/run_manifest.tcl -tclargs MANIFEST.json"
}

set repo [file normalize [file dirname [info script]]/../..]
set py [file join $repo fpga vivado emit_tclvars.py]
set vars [file join $repo runs vivado_manifest_vars.tcl]
exec python3 $py $manifest $vars >&@stdout
source $vars

set run_root [file join $repo runs vivado [file tail $manifest]_[clock seconds]]
file mkdir $run_root

create_project -force s0_vivado $run_root -part $M_PART
if {$M_BOARD_PART ne ""} {
  set_property board_part $M_BOARD_PART [current_project]
}

set fs [get_filesets sources_1]
add_files -norecurse $M_SOURCES
set_property file_type SystemVerilog [get_files -of_objects [get_filesets sources_1]]
foreach inc [list $repo/fpga/rtl $repo/fpga/gen $repo/fpga/gen/p_storage] {
  if {[file isdirectory $inc]} {
    set_property include_dirs $inc $fs
  }
}
if {$M_DEFINES ne ""} {
  set_property verilog_define $M_DEFINES $fs
}
add_files -fileset constrs_1 $M_CONSTRAINTS
set_property top $M_TOP [current_fileset]
update_compile_order -fileset sources_1

source [file join [file dirname [info script]] lib vivado_common.tcl]
vivado_assert_part $M_PART

launch_runs synth_1 -jobs 4
wait_on_run synth_1
if {![vivado_run_success synth_1]} {
  puts "ERROR: synth_1 failed"
  close_project
  exit 1
}

vivado_set_strategy $M_STRATEGY_ID
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
if {![vivado_run_success impl_1]} {
  puts "ERROR: impl_1 failed"
  close_project
  exit 1
}

open_run impl_1
vivado_write_reports [file join $run_root reports]

if {$M_BITSTREAM_ALLOWED} {
  write_bitstream -force [file join $run_root ${M_TOP}.bit]
} else {
  puts "INFO: bitstream generation gated off (D1/D2); reports only"
}

close_project
exit 0