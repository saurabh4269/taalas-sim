`default_nettype none
// Stub for manifest/fileset static tests only (not a qualified ROM image).
module weight_rom (
  input  logic [8:0]  macro_i,
  input  logic [10:0] addr,
  output logic [1:0]  trit
);
  assign trit = 2'b00;
endmodule