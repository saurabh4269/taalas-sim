// Reduced stand-in for weight_rom_lut.sv: two kept LUT6_2 INIT cells
// plus a little non-ROM logic. Used only to smoke the memory-lean Nexys
// synth flow. Not a board build and not the full TinyStories ROM.
`timescale 1ns/1ps

(* keep_hierarchy = "yes" *)
module wmacro_000 (
  input  [4:0] addr,
  output [1:0] trit
);
  wire vcc;
  (* keep *) VCC u_vcc (.P(vcc));
  wire [1:0] b0, b1;
  (* keep *) LUT6_2 #(.INIT(64'h0123456789abcdef)) u00 (
    .I0(addr[0]), .I1(addr[1]), .I2(addr[2]), .I3(addr[3]), .I4(addr[4]), .I5(vcc),
    .O5(b0[0]), .O6(b1[0])
  );
  (* keep *) LUT6_2 #(.INIT(64'hfedcba9876543210)) u01 (
    .I0(addr[0]), .I1(addr[1]), .I2(addr[2]), .I3(addr[3]), .I4(addr[4]), .I5(vcc),
    .O5(b0[1]), .O6(b1[1])
  );
  assign trit = {b1[0], b0[0]} ^ {b1[1], b0[1]};
endmodule

module weight_rom (
  input  [4:0] addr,
  output [1:0] trit
);
  wmacro_000 u_000 (.addr(addr), .trit(trit));
endmodule

module tiny_logic (
  input  [4:0] a,
  output [1:0] y
);
  assign y = a[1:0] ^ a[3:2] ^ {a[4], a[0]};
endmodule

module tiny_nexys_top (
  input        clk,
  input  [4:0] addr,
  output [1:0] q
);
  wire [1:0] t, s;
  weight_rom u_rom (.addr(addr), .trit(t));
  tiny_logic u_log (.a(addr), .y(s));
  assign q = t ^ s;
endmodule
