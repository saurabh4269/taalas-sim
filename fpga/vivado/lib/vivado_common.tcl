# Shared manifest-driven Vivado procedures for S0 external implementation.

proc vivado_assert_part {expected} {
  set got [get_property PART [current_project]]
  if {$got ne $expected} {
    error "part mismatch: project $got expected $expected"
  }
}

proc vivado_set_strategy {strategy_id} {
  switch -- $strategy_id {
    vivado_default {
      set_property strategy Flow_PerfOptimized_High [get_runs impl_1]
    }
    vivado_explore_place {
      set_property strategy Performance_Explore [get_runs impl_1]
    }
    vivado_explore_place_route {
      set_property strategy Performance_ExplorePostRoutePhysOpt [get_runs impl_1]
    }
    default {
      error "unknown strategy_id $strategy_id"
    }
  }
}

proc vivado_run_success {run_name} {
  set prog [get_property PROGRESS [get_runs $run_name]]
  set status [get_property STATUS [get_runs $run_name]]
  if {$prog ne "100%"} {
    return 0
  }
  if {[string match -nocase "*Failed*" $status]} {
    return 0
  }
  return 1
}

proc vivado_write_reports {outdir} {
  file mkdir $outdir
  report_utilization -file [file join $outdir util.rpt]
  report_timing_summary -file [file join $outdir timing_summary.rpt]
  report_timing -sort_by group -max_paths 10 -path_type summary \
    -file [file join $outdir timing_paths.rpt]
  report_methodology -file [file join $outdir methodology.rpt]
  report_drc -file [file join $outdir drc.rpt]
  report_clock_interaction -file [file join $outdir clock_interaction.rpt]
  catch {report_high_fanout_nets -max_fanout 200 -file [file join $outdir high_fanout.rpt]}
  report_pulse_width -file [file join $outdir pulse_width.rpt]
}