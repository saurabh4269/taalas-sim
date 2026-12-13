# Out-of-context synth (and optional impl) for one P-storage top.
# vivado -mode batch -source fpga/vivado/p_storage_ooc.tcl -tclargs lut 32
set style [lindex $argv 0]
set p [lindex $argv 1]
if {$style eq "" || $p eq ""} {
  error "usage: -tclargs <lut|dist|bram|const> <P>"
}
set root [file normalize [file join [file dirname [info script]] ../..]]
cd $root
exec python3 fpga/p_storage/emit.py --p $p --styles $style
set top "p_storage_${style}_P${p}"
set part xc7a200tfbg676-1
set outdir [file join $root runs fpga vivado_pstorage_${style}_P${p}]
file mkdir $outdir
create_project -force p_storage_ooc $outdir -part $part
set v [list \
  [file join $root fpga/rtl/lut6_trit_cell.sv] \
  [file join $root fpga/rtl/ternary_mac_p.sv] \
  [file join $root fpga/rtl/weight_unit_p.sv] \
  [file join $root fpga/rtl/weight_storage_mem_p.sv] \
  [file join $root fpga/gen/p_storage/weight_lut_read_P${p}.sv] \
  [file join $root fpga/gen/p_storage/weight_const_fold_P${p}.sv] \
  [file join $root fpga/gen/p_storage/top_${style}_P${p}.sv] \
]
add_files -norecurse $v
set_property top $top [current_fileset]
set_property verilog_define {WEIGHT_STORAGE_SLICE WEIGHT_STORAGE_USE_GEN_LUT} [current_fileset]
update_compile_order -fileset sources_1
create_clock -period 10 [get_ports clk]
synth_design -top $top -flatten_hierarchy rebuilt
write_json -force [file join $outdir post_synth.json]
report_utilization -file [file join $outdir util.rpt]
report_timing_summary -file [file join $outdir timing.rpt]
close_project