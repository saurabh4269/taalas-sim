// Layer-local ternary weight read for the output-parallel projection engine.
// P adjacent output columns at input row i, with macro addressing matching chip_core.
// Registered read (one cycle) before ternary_mac_p (one cycle) → L_r = 2.
`default_nettype none

module proj_layer_store #(
    parameter int P = 1,
    parameter int STORAGE_STYLE = 0 // 0=INIT/behavioral ROM, 1=mem distributed, 2=mem block
) (
    input  wire              clk,
    input  wire [8:0]        mbase,
    input  wire              gc8,
    input  wire [8:0]        n_in, // sizing only; addresses use i, j directly
    input  wire [8:0]        i_row,
    input  wire [8:0]        g_grp, // output group index (columns g*P .. g*P+P-1)
    output logic [2*P-1:0]   trit_pack,
    output logic             valid
);
    localparam int MAX_P = 128;
    if (P < 1 || P > MAX_P) begin : g_bad_p
        initial $fatal(1, "proj_layer_store: illegal P=%0d", P);
    end

    function automatic void addr_for(
        input logic [8:0] mbase_i,
        input logic gc8_i,
        input logic [8:0] i_r,
        input logic [8:0] j_col,
        output logic [8:0] macro_o,
        output logic [10:0] waddr_o
    );
        logic [2:0] ir3;
        logic [8:0] ir_gc;
        begin
            ir3 = i_r[8:6];
            ir_gc = gc8_i ? {3'b0, ir3, 3'b0} : {4'b0, ir3, 2'b0};
            macro_o = mbase_i + ir_gc + {5'b0, j_col[7:5]};
            waddr_o = {i_r[5:0], j_col[4:0]};
        end
    endfunction

    logic [8:0] macro_idx [0:MAX_P-1];
    logic [10:0] word_idx [0:MAX_P-1];
    logic [19:0] flat_idx [0:MAX_P-1];
    logic [2*P-1:0] trit_next;

    integer k;
    always_comb begin
        for (k = 0; k < P; k = k + 1) begin
            logic [8:0] j_k;
            j_k = g_grp * P + k;
            addr_for(mbase, gc8, i_row, j_k, macro_idx[k], word_idx[k]);
            flat_idx[k] = {macro_idx[k], word_idx[k]};
        end
    end

    generate
        if (STORAGE_STYLE == 0) begin : g_init
            logic [1:0] weight_mem [0:655359];
            initial begin
                `include "weights_init.svh"
            end
            always_comb begin
                trit_next = '0;
                for (k = 0; k < P; k = k + 1)
                    trit_next[2*k +: 2] = weight_mem[flat_idx[k]];
            end
        end else begin : g_mem_p
            wire [19:0] base_linear = flat_idx[0];
            weight_storage_mem_p #(
                .P(P),
                .DEPTH(655360),
                .ADDR_W(20),
                .ROM_STYLE(STORAGE_STYLE == 2 ? "block" : "distributed")
            ) u_wide (
                .clk(clk),
                .base_addr(base_linear[19:0]),
                .trit_pack(trit_next)
            );
            // When P>1 and columns cross packed-word boundaries, behavioral INIT
            // path above is authoritative; wide mem uses aligned linear base at k=0.
            if (P != 1) begin : g_warn
                initial $display(
                    "proj_layer_store: STORAGE_STYLE!=0 with P=%0d uses aligned linear base only",
                    P
                );
            end
        end
    endgenerate

    always_ff @(posedge clk) begin
        trit_pack <= trit_next;
        valid <= 1'b1;
    end
endmodule

`default_nettype wire