// One 64x32, 8-bit grid controller with the mask ROM left outside.
//
// This is the digital MAC that the Verilator bench clocks. Place-and-route
// of the full 320-macro model does not fit the 15 GB box, so this block is
// the stdcell half of one chunk: GRID_R=1, GRID_C=1, MR=64, MC=32,
// ACT_W=8, ACC_W=16. Bitlines are ports, so synthesis cannot delete the
// add/sub. cirom_grid_ctrl.sv is copied beside this file at run time from
// the pinned Ankhdjet tree; it is not vendored here.
`default_nettype none

module slice_ctrl (
    input  logic        clk,
    input  logic        rst_n,
    input  logic [7:0]  ui,
    input  logic        act_wr,
    input  logic        start,
    input  logic [31:0] blp,
    input  logic [31:0] bln,
    output logic [63:0] wl,
    output logic        pre_n,
    output logic [7:0]  result,
    output logic        result_valid,
    output logic        busy,
    output logic        done
);
    cirom_grid_ctrl #(
        .GRID_R(1), .GRID_C(1), .MR(64), .MC(32),
        .ACT_W(8), .ACC_W(16)
    ) u_ctrl (
        .clk(clk), .rst_n(rst_n), .ui(ui), .act_wr(act_wr), .start(start),
        .wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln),
        .result(result), .result_valid(result_valid), .busy(busy), .done(done)
    );
endmodule

`default_nettype wire
