// Controller for one gate projection: 128 inputs, 256 outputs, tiled 2x8
// of 64x32. Same 8-bit / 16-bit contract as the simulated grids. The ROM
// is not in this netlist (512-wide bitline buses are ports). Default
// place-and-route of this block is off; synthesis is the cheap check,
// and RUN_PROJ_PNR=1 opts into place-and-route when MemAvailable is at
// least 8 GB.
`default_nettype none

module proj_ctrl (
    input  logic         clk,
    input  logic         rst_n,
    input  logic [7:0]   ui,
    input  logic         act_wr,
    input  logic         start,
    input  logic [511:0] blp,
    input  logic [511:0] bln,
    output logic [127:0] wl,
    output logic         pre_n,
    output logic [7:0]   result,
    output logic         result_valid,
    output logic         busy,
    output logic         done
);
    cirom_grid_ctrl #(
        .GRID_R(2), .GRID_C(8), .MR(64), .MC(32),
        .ACT_W(8), .ACC_W(16)
    ) u_ctrl (
        .clk(clk), .rst_n(rst_n), .ui(ui), .act_wr(act_wr), .start(start),
        .wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln),
        .result(result), .result_valid(result_valid), .busy(busy), .done(done)
    );
endmodule

`default_nettype wire
