# Nexys Video bring-up smoke — manifest-driven (S0 smoke cohort).
set repo [file normalize [file dirname [info script]]/../..]
set manifest [file join $repo runs vivado manifest_nexys_bringup.json]
file mkdir [file dirname $manifest]
if {![file exists $manifest]} {
  exec python3 [file join $repo fpga/vivado generate_manifests.py] write-bringup $manifest >&@stdout
}
set argv [list $manifest]
source [file join $repo fpga/vivado/run_manifest.tcl]