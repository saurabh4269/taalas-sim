# OOC synth + place + route with explicit place_design -directive (vivado_timed / measured_eda).
# Usage:
#   vivado -mode batch -source tools/vivado_ooc_impl.tcl -tclargs MANIFEST.json [PLACE_DIRECTIVE] [RUN_SUFFIX]
# PLACE_DIRECTIVE defaults to Default; RUN_SUFFIX defaults to directive slug (for report dirs).

set manifest [lindex $argv 0]
set place_directive [lindex $argv 1]
if {$place_directive eq ""} {
  set place_directive "Default"
}
set run_suffix [lindex $argv 2]
if {$run_suffix eq ""} {
  set run_suffix [string tolower $place_directive]
  regsub -all {[^a-z0-9]+} $run_suffix _
}

if {$manifest eq ""} {
  error "usage: -tclargs MANIFEST.json ?PLACE_DIRECTIVE? ?RUN_SUFFIX?"
}

set repo [file normalize [file dirname [info script]]/..]
set py [file join $repo fpga vivado emit_tclvars.py]
set vars [file join $repo runs vivado _manifest_vars_[pid].tcl]
exec python3 $py $manifest $vars >&@stdout
source $vars

set manifest_base [file rootname [file tail $manifest]]
set run_root [file join $repo runs vivado_crosscheck ${manifest_base}_${run_suffix}_[clock seconds]]
file mkdir $run_root

create_project -force s0_vivado $run_root -part $M_PART
if {$M_BOARD_PART ne ""} {
  set_property board_part $M_BOARD_PART [current_project]
}

set fs [get_filesets sources_1]
add_files -norecurse $M_SOURCES
if {[info exists M_MEMORY_FILES]} {
  foreach mem $M_MEMORY_FILES {
    if {[file exists $mem]} {
      add_files -norecurse $mem
      set_property USED_IN synthesis 1 [get_files $mem]
    } else {
      puts "WARN: memory file missing: $mem"
    }
  }
}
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

source [file join $repo fpga vivado lib vivado_common.tcl]
vivado_assert_part $M_PART

set synth_dir [file join $run_root synth]
file mkdir $synth_dir
launch_runs synth_1 -jobs 2
wait_on_run synth_1
if {![vivado_run_success synth_1]} {
  puts "ERROR: synth_1 failed"
  close_project
  exit 1
}

open_run synth_1
set report_dir [file join $run_root reports]
file mkdir $report_dir

set synth_util [file join $report_dir synth_util.rpt]
catch {report_utilization -file $synth_util}
set gate_py [file join $repo fpga vivado post_synth_datapath_gate.py]
if {[catch {exec python3 $gate_py --legacy-manifest $manifest --synth-util $synth_util} gate_out]} {
  puts $gate_out
  puts "ERROR: post-synth datapath gate failed (legacy OOC)"
  close_project
  exit 1
}
puts $gate_out

opt_design
place_design -directive $place_directive
route_design
catch {phys_opt_design}

vivado_write_reports $report_dir

set timing_met "unverified"
if {[catch {set wns [get_property SLACK [get_timing_paths -max_paths 1 -nworst 1]]} err]} {
  puts "WARN: timing slack query: $err"
} else {
  if {$wns ne "" && $wns >= 0} {
    set timing_met "true"
  } else {
    set timing_met "false"
  }
}

set meta [open [file join $run_root run_meta.json] w]
puts $meta "\{"
puts $meta "  \"manifest\": \"$manifest\","
puts $meta "  \"place_directive\": \"$place_directive\","
puts $meta "  \"run_suffix\": \"$run_suffix\","
puts $meta "  \"part\": \"$M_PART\","
puts $meta "  \"top\": \"$M_TOP\","
puts $meta "  \"report_dir\": \"$report_dir\","
puts $meta "  \"timing_met\": \"$timing_met\","
puts $meta "  \"evidence_label\": \"measured_eda\","
puts $meta "  \"measurement_kind\": \"vivado_postroute_sta\","
puts $meta "  \"timing_label\": \"vivado_timed\""
puts $meta "\}"
close $meta

puts "INFO: reports -> $report_dir"
close_project
exit 0