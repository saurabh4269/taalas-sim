// Single LUT6_2 with programmable INIT (walking-one probe).
module lut6_onehot_probe #(
    parameter [63:0] INIT = 64'h0
) (
    input  logic [5:0] i,
    output logic       o
);
  (* KEEP *)
  LUT6_2 #(
    .INIT(INIT)
  ) u_lut (
    .I0(i[0]),
    .I1(i[1]),
    .I2(i[2]),
    .I3(i[3]),
    .I4(i[4]),
    .I5(i[5]),
    .O5(o),
    .O6(o)
  );
endmodule