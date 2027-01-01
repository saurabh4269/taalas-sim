# matched_v2 OOC impl from synthesis_manifest.json (pre-acceptance or accepted WP02 cells).
# Usage:
#   vivado -mode batch -source tools/vivado_matched_v2_impl.tcl -tclargs MANIFEST.json [PLACE_DIRECTIVE] [RUN_TAG]

set manifest [lindex $argv 0]
set place_directive [lindex $argv 1]
if {$place_directive eq ""} { set place_directive "Default" }
set run_tag [lindex $argv 2]
if {$run_tag eq ""} {
  set run_tag "matched_v2"
  regsub -all {[^a-zA-Z0-9]+} $run_tag _
}

if {$manifest eq ""} {
  error "usage: -tclargs synthesis_manifest.json ?PLACE_DIRECTIVE? ?RUN_TAG?"
}

set repo [file normalize [file dirname [info script]]/..]
set py [file join $repo fpga matched_v2 vivado emit_tclvars.py]
set vars [file join $repo runs matched_v2_vivado _vars_[pid].tcl]
exec python3 $py $manifest $vars >&@stdout
source $vars

set mdir [file dirname [file normalize $manifest]]
set cell_name [file tail $mdir]
set run_root [file join $repo runs matched_v2_vivado ${cell_name}_${run_tag}_[clock seconds]]
file mkdir $run_root

create_project -force matched_v2 $run_root -part $M_PART

set fs [get_filesets sources_1]
add_files -norecurse $M_SOURCES
set_property file_type SystemVerilog [get_files -of_objects [get_filesets sources_1]]
foreach inc $M_INCLUDE_DIRS {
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

opt_design
place_design -directive $place_directive
route_design
catch {phys_opt_design}
vivado_write_reports $report_dir

if {[info exists env(MATCHED_V2_STALL_TIMING)] && $env(MATCHED_V2_STALL_TIMING) eq "1"} {
  set stall_rpt [file join $report_dir stall_rsp_ready_to_req_ready.rpt]
  set units [get_cells -hierarchical -quiet -filter {NAME =~ *u_unit*}]
  if {[llength $units] > 0} {
    set u [lindex $units 0]
    set rfrom [get_pins -quiet ${u}/rsp_ready]
    if {[llength $rfrom] == 0} {
      set rfrom [get_pins -quiet -of_objects $u -filter {REF_PIN_NAME =~ *rsp_ready*}]
    }
    set rto [get_pins -quiet ${u}/req_ready]
    if {[llength $rto] == 0} {
      set rto [get_pins -quiet -of_objects $u -filter {REF_PIN_NAME =~ *req_ready*}]
    }
    if {[llength $rfrom] > 0 && [llength $rto] > 0} {
      catch {report_timing -from $rfrom -to $rto -max_paths 12 -sort_by slack -delay_type max -file $stall_rpt -nworst 12}
      if {![file exists $stall_rpt] || [file size $stall_rpt] < 400} {
        catch {
          report_timing -through $rfrom -to $rto -max_paths 12 -sort_by slack -delay_type max -file $stall_rpt -nworst 12
        }
      }
    }
  }
}

set meta_fp [open [file join $run_root run_meta.json] w]
puts $meta_fp "{"
puts $meta_fp "  \"synthesis_manifest\": \"$manifest\","
puts $meta_fp "  \"place_directive\": \"$place_directive\","
puts $meta_fp "  \"part\": \"$M_PART\","
puts $meta_fp "  \"top\": \"$M_TOP\","
puts $meta_fp "  \"report_dir\": \"$report_dir\","
puts $meta_fp "  \"evidence_label\": \"measured_eda\","
puts $meta_fp "  \"measurement_kind\": \"vivado_postroute_sta\","
puts $meta_fp "  \"timing_label\": \"vivado_timed\","
if {[info exists env(MATCHED_V2_RELEASE_LABEL)] && $env(MATCHED_V2_RELEASE_LABEL) ne ""} {
  set _rl $env(MATCHED_V2_RELEASE_LABEL)
} else {
  set _rl "matched_v2_pre_acceptance_candidate"
}
if {[info exists env(WP02_SOURCE_COMMIT)] && $env(WP02_SOURCE_COMMIT) ne ""} {
  set _wc $env(WP02_SOURCE_COMMIT)
} else {
  set _wc "a2707890601b85bfd9ed3d2ec113faa1e48fdaf1"
}
puts $meta_fp "  \"release_label\": \"$_rl\","
puts $meta_fp "  \"wp02_source_commit\": \"$_wc\""
puts $meta_fp "}"
close $meta_fp

close_project
exit 0