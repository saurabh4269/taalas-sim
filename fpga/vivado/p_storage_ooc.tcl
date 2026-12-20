# Out-of-context P-storage — manifest-driven, primary part xc7a200tsbg484-1 (not FBG676).
#
# Preferred:
#   python3 fpga/p_storage/emit.py --p 32 --styles lut
#   python3 fpga/vivado/generate_manifests.py write-ooc --storage INIT-P --p 32 runs/vivado/ooc.json
#   vivado -mode batch -source fpga/vivado/run_manifest.tcl -tclargs runs/vivado/ooc.json
#
# Compatibility shim (style P):
#   vivado -mode batch -source fpga/vivado/p_storage_ooc.tcl -tclargs lut 32

set repo [file normalize [file dirname [info script]]/../..]
set arg0 [lindex $argv 0]
set arg1 [lindex $argv 1]

if {$arg0 ne "" && [string match *.json $arg0]} {
  set manifest $arg0
} else {
  set style $arg0
  set p $arg1
  if {$style eq "" || $p eq ""} {
    error "usage: -tclargs MANIFEST.json | -tclargs <lut|dist|bram|const> <P>"
  }
  cd $repo
  exec python3 fpga/p_storage/emit.py --p $p --styles $style >&@stdout
  set storage "INIT-P"
  switch -- $style {
    lut { set storage "INIT-P" }
    dist { set storage "LUTRAM" }
    bram { set storage "BRAM" }
    const { set storage "LOGIC" }
    default { error "unknown style $style" }
  }
  set manifest [file join $repo runs vivado manifest_ooc_${style}_P${p}.json]
  file mkdir [file dirname $manifest]
  exec python3 fpga/vivado/generate_manifests.py write-ooc --storage $storage --p $p $manifest >&@stdout
}

set argv [list $manifest]
source [file join $repo fpga/vivado run_manifest.tcl]
