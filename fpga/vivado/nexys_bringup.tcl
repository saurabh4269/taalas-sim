set repo [file normalize [file dirname [info script]]/../..]
set part xc7a200tsbg484-1
set top nexys_bringup_board
set rom_sig 32'h00000000
if {[file exists $repo/fpga/gen/weights.hex]} {
  set fh [open $repo/fpga/gen/weights.hex r]
  set line [gets $fh]
  close $fh
  scan $line %x rom_sig
}
create_project -force nexys_bringup $repo/runs/fpga/nexys_bringup_vivado -part $part
set_property board_part digilentinc.com:nexys_video:part0:1.1 [current_project]
add_files $repo/fpga/rtl/board_clk_div.sv
add_files $repo/fpga/rtl/nexys_bringup_top.sv
add_files $repo/fpga/rtl/nexys_bringup_board.sv
set_property generic ROM_SIG=$rom_sig [get_files nexys_bringup_top.sv]
set_property generic ROM_SIG=$rom_sig [get_files nexys_bringup_board.sv]
add_files -fileset constrs_1 $repo/fpga/constraints/nexys_bringup.xdc
set_property top $top [current_fileset]
update_compile_order -fileset sources_1
launch_runs synth_1 -jobs 4
wait_on_run synth_1
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
write_bitstream -force $repo/runs/fpga/nexys_bringup_vivado/nexys_bringup.bit