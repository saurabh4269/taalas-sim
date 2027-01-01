# Post-route backpressure timing for matched_v2 dynamic_ready OOC (WP11).

proc matched_v2_unit_pins {} {
  set u [get_cells -quiet u_unit]
  if {$u eq ""} {
    set u [lindex [get_cells -hierarchical -quiet -filter {NAME =~ *u_unit*}] 0]
  }
  if {$u eq ""} {
    return {}
  }
  set req_pin [get_pins -quiet ${u}/req_ready]
  set rsp_pin [get_pins -quiet ${u}/rsp_ready]
  if {$req_pin eq "" || $rsp_pin eq ""} {
    return {}
  }
  set req_nets [get_nets -of_objects $req_pin -quiet]
  set rsp_nets [get_nets -of_objects $rsp_pin -quiet]
  return [list $u $req_pin $rsp_pin $req_nets $rsp_nets]
}

proc matched_v2_stall_launch_pins {rsp_nets} {
  set stim_ff [get_cells -hierarchical -quiet -filter {NAME =~ *rsp_ready_reg*}]
  if {[llength $stim_ff] > 0} {
    return [get_pins -of_objects $stim_ff -filter {REF_PIN_NAME == Q}]
  }
  set pins {}
  foreach n $rsp_nets {
    foreach p [get_pins -leaf -of_objects $n -quiet] {
      if {[get_property DIRECTION $p] eq "OUT"} {
        lappend pins $p
      }
    }
  }
  return $pins
}

proc matched_v2_handshake_ce_pins {} {
  set pins [get_pins -of_objects [get_cells -hierarchical -quiet -filter {NAME =~ *req_addr_reg*}] -filter {REF_PIN_NAME == CE}]
  if {[llength $pins] == 0} {
    set pins [get_pins -of_objects [get_cells -hierarchical -quiet -filter {NAME =~ *req_valid*}] -filter {REF_PIN_NAME == CE}]
  }
  return $pins
}

proc matched_v2_write_stall_backpressure_reports {report_dir} {
  file mkdir $report_dir
  set rpt_through [file join $report_dir stall_bp_through_req_ready.rpt]
  set rpt_rsp_through [file join $report_dir stall_bp_through_rsp_and_req.rpt]
  set rpt_endpoints [file join $report_dir stall_bp_from_launch_endpoints.rpt]
  set rpt_evidence [file join $report_dir stall_bp_netlist_evidence.rpt]
  set rpt_wns [file join $report_dir stall_bp_wns_path.rpt]

  set pininfo [matched_v2_unit_pins]
  set req_nets {}
  set rsp_nets {}
  set launch_pins {}
  if {[llength $pininfo] >= 5} {
    set req_nets [lindex $pininfo 3]
    set rsp_nets [lindex $pininfo 4]
    set launch_pins [matched_v2_stall_launch_pins $rsp_nets]
  }
  set ce_pins [matched_v2_handshake_ce_pins]

  set fp [open $rpt_evidence w]
  puts $fp "=== matched_v2 stall backpressure netlist evidence (post-route) ==="
  puts $fp "top: [get_property NAME [current_design]]"
  if {[llength $pininfo] >= 5} {
    puts $fp "u_unit: [lindex $pininfo 0]"
    puts $fp "req_ready pin: [lindex $pininfo 1] nets: $req_nets"
    puts $fp "rsp_ready pin: [lindex $pininfo 2] nets: $rsp_nets"
  }
  puts $fp "launch pin count: [llength $launch_pins]"
  foreach p $launch_pins {
    set c [get_cells -quiet -of_objects $p]
    puts $fp "  launch $p -> cell $c primitive [get_property PRIMITIVE_TYPE $c]"
  }
  puts $fp "handshake CE pin count: [llength $ce_pins]"
  if {[llength $req_nets] > 0} {
    catch {
      set tp [get_timing_paths -through $req_nets -max_paths 3]
      puts $fp "get_timing_paths -through req_ready: [llength $tp] paths (first slack: [get_property SLACK [lindex $tp 0]])"
    }
  }
  close $fp

  catch {report_timing -max_paths 1 -sort_by slack -delay_type max -file $rpt_wns -nworst 1}

  if {[llength $req_nets] > 0 && [llength $ce_pins] > 0} {
    catch {
      report_timing -from [all_registers] -through $req_nets -to $ce_pins \
        -max_paths 10 -sort_by slack -delay_type max -file $rpt_through -nworst 10
    }
  }
  if {[llength $rsp_nets] > 0 && [llength $req_nets] > 0 && [llength $ce_pins] > 0} {
    catch {
      report_timing -from [all_registers] -through $rsp_nets -through $req_nets -to $ce_pins \
        -max_paths 10 -sort_by slack -delay_type max -file $rpt_rsp_through -nworst 10
    }
  }
  if {[llength $launch_pins] > 0} {
    catch {
      report_timing -from $launch_pins -max_paths 10 -sort_by slack -delay_type max \
        -file $rpt_endpoints -nworst 10
    }
  }
}