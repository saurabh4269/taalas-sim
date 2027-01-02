// Minimal RAMB36 SDP probe: INIT parameters supplied by Yosys attributes / parameters.
module bram_onehot_probe #(
    parameter integer READ_WIDTH = 18,
    parameter integer WRITE_WIDTH = 18
) (
    input  logic        clk,
    output logic [READ_WIDTH-1:0] dout
);
  logic [8:0] addr;
  always_ff @(posedge clk) addr <= addr + 9'd1;

  (* KEEP *)
  RAMB36E1 #(
    .READ_WIDTH_A(READ_WIDTH),
    .WRITE_WIDTH_A(WRITE_WIDTH),
    .READ_WIDTH_B(READ_WIDTH),
    .WRITE_WIDTH_B(WRITE_WIDTH),
    .RAM_MODE("TDP")
  ) u_ram (
    .CLKA(clk),
    .CLKB(clk),
    .ENA(1'b1),
    .ENB(1'b1),
    .REGCEA(1'b0),
    .REGCEB(1'b0),
    .RSTA(1'b0),
    .RSTB(1'b0),
    .WEA(2'b00),
    .WEB(2'b00),
    .ADDRA(addr),
    .ADDRB(9'd0),
    .DIA(0),
    .DIB(0),
    .DOA(dout),
    .DOB()
  );
endmodule