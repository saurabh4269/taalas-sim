# Nexys Video integrated model — manifest-driven Vivado flow (S0 E12).
# Do not glob fpga/rtl; the simulation ROM weight_rom_mem.sv is excluded.
#
# External host:
#   python3 fpga/vivado/generate_manifests.py write-integrated runs/vivado/manifest_integrated.json
#   vivado -mode batch -source fpga/vivado/run_manifest.tcl -tclargs runs/vivado/manifest_integrated.json
#
# Legacy one-liner (writes manifest then runs):
#   vivado -mode batch -source fpga/vivado/nexys_video.tcl

set repo [file normalize [file dirname [info script]]/../..]
set manifest [file join $repo runs vivado manifest_integrated_nexys.json]
file mkdir [file dirname $manifest]
if {![file exists $manifest]} {
  exec python3 [file join $repo fpga vivado generate_manifests.py] write-integrated $manifest >&@stdout
}
set argv [list $manifest]
source [file join $repo fpga/vivado/run_manifest.tcl]