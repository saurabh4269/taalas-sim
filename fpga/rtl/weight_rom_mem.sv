// Behavioral weight ROM for simulation. Synthesis uses fpga/gen/weight_rom_lut.sv
// (same module name, same trit codes). addr is {row[5:0], col[4:0]}.
`default_nettype none
module weight_rom (
  input  logic [8:0]  macro_i,
  input  logic [10:0] addr,
  output logic [1:0]  trit
);
  logic [1:0] weight_mem [0:655359];
  initial begin
    `include "weights_init.svh"
  end
  assign trit = weight_mem[{macro_i, addr}];
endmodule
`default_nettype wire
