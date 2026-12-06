# Vivado batch fallback for Nexys Video when openXC7 chipdb is unavailable.
set repo [file normalize [file dirname [info script]]/../..]
set part xc7a200tsbg484-1
set top chip_top_nexys_video

create_project -force nexys_video $repo/runs/fpga/nexys_video_vivado -part $part
set_property board_part digilentinc.com:nexys_video:part0:1.1 [current_project]
add_files [glob $repo/fpga/rtl/*.sv]
add_files $repo/fpga/rtl/q16_funcs.svh
add_files -fileset constrs_1 $repo/fpga/constraints/nexys_video.xdc
set_property top $top [current_fileset]
update_compile_order -fileset sources_1
launch_runs synth_1 -jobs 4
wait_on_run synth_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {
  launch_runs impl_1 -to_step write_bitstream -jobs 4
  wait_on_run impl_1
}
report_timing_summary -file $repo/runs/fpga/nexys_video_vivado/timing.rpt
write_bitstream -force $repo/runs/fpga/nexys_video_vivado/nexys_video.bit