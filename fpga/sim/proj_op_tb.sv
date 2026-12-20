// Verilator harness top for proj_op_engine (one projection multiply).
`default_nettype none

module proj_op_tb #(
    parameter int P = 1,
    parameter int N_IN = 128,
    parameter int N_OUT = 128,
    parameter int MAX_IO = 256
) (
    input logic clk
);
    logic rst_n;
    logic start, busy, done;
    logic [8:0] mbase;
    logic gc8;
    logic [8:0] n_in, n_out;
    logic signed [7:0] qmem [0:MAX_IO-1];
    logic signed [31:0] acc_mem [0:MAX_IO-1];
    logic [31:0] op_issue_cycles, op_drain_cycles;

    proj_op_engine #(
        .P(P),
        .MAX_IO(MAX_IO),
        .STORAGE_STYLE(0)
    ) u_dut (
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

    initial begin
        int gc8_i;
        rst_n = 0;
        start = 0;
        mbase = 0;
        gc8 = 0;
        n_in = N_IN[8:0];
        n_out = N_OUT[8:0];
        for (int k = 0; k < MAX_IO; k++) qmem[k] = 0;
        if ($value$plusargs("MBASE=%d", mbase)) ;
        if ($value$plusargs("GC8=%d", gc8_i)) gc8 = gc8_i[0];
        if ($test$plusargs("qfile")) begin
            string qpath;
            void'($value$plusargs("qfile=%s", qpath));
            $readmemh(qpath, qmem);
        end
        repeat (4) @(posedge clk);
        rst_n = 1;
        repeat (2) @(posedge clk);
        start = 1;
        @(posedge clk);
        start = 0;
        while (!done) @(posedge clk);
        $display("CYCLES issue=%0d drain=%0d", op_issue_cycles, op_drain_cycles);
        for (int j = 0; j < N_OUT; j++)
            $display("ACC %0d %0d", j, acc_mem[j]);
        $finish(0);
    end
endmodule

`default_nettype wire