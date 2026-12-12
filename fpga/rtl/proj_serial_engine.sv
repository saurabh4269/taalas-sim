// Serial P=1 output-parallel degenerate schedule. Regression reference for Brief N.
// Implements the same contract as the historical chip_core S_MVM loop.
`default_nettype none

module proj_serial_engine #(
    parameter int MAX_IO = 256
) (
    input  wire                     clk,
    input  wire                     rst_n,
    input  wire                     start,
    output wire                     busy,
    output wire                     done,
    input  wire [8:0]               mbase,
    input  wire                     gc8,
    input  wire [8:0]               n_in,
    input  wire [8:0]               n_out,
    input  wire signed [7:0]        qmem [0:MAX_IO-1],
    output logic signed [31:0]      acc_mem [0:MAX_IO-1],
    output wire [31:0]              op_issue_cycles,
    output wire [31:0]              op_drain_cycles
);
    proj_op_engine #(
        .P(1),
        .MAX_IO(MAX_IO),
        .STORAGE_STYLE(0)
    ) u_p1 (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .busy(busy),
        .done(done),
        .mbase(mbase),
        .gc8(gc8),
        .n_in(n_in),
        .n_out(n_out),
        .qmem(qmem),
        .acc_mem(acc_mem),
        .op_issue_cycles(op_issue_cycles),
        .op_drain_cycles(op_drain_cycles)
    );
endmodule

`default_nettype wire