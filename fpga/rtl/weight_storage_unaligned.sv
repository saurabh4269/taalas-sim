// S0 family U: arbitrary-base reads, even/odd bank striping, Lr=2.
`default_nettype none

module weight_storage_unaligned_p #(
    parameter int P = 8,
`ifdef WEIGHT_STORAGE_SLICE
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
`else
    parameter int DEPTH = 655360,
    parameter int ADDR_W = 20,
`endif
    parameter bit USE_BRAM = 0
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire              req_valid,
    output wire              req_ready,
    input  wire [ADDR_W-1:0] base_addr,
    output logic [2*P-1:0]   trit_pack,
    output logic             rsp_valid,
    output logic             addr_illegal
);
    localparam int NWORDS = DEPTH / P;
    localparam int WWORD = 2 * P;
    localparam int EVEN_DEPTH = (NWORDS + 1) / 2;
    localparam int ODD_DEPTH = NWORDS / 2;
    localparam int BANK_AW = (EVEN_DEPTH <= 1) ? 1 : $clog2(EVEN_DEPTH);

    wire advance = rst_n && req_valid && req_ready;
    assign req_ready = rst_n;
    assign addr_illegal = (base_addr > DEPTH - P);

    (* ram_style = USE_BRAM ? "block" : "distributed",
       rom_style = USE_BRAM ? "block" : "distributed" *)
    logic [WWORD-1:0] mem_even [0:EVEN_DEPTH-1];
    (* ram_style = USE_BRAM ? "block" : "distributed",
       rom_style = USE_BRAM ? "block" : "distributed" *)
    logic [WWORD-1:0] mem_odd [0:ODD_DEPTH-1];

    initial begin
        logic [1:0] raw [0:DEPTH-1];
        integer i, k, wi;
        logic [WWORD-1:0] wordv;
`ifdef WEIGHT_STORAGE_SLICE
        $readmemh("fpga/sim/weight_slice2048.hex", raw);
`else
        $readmemh("fpga/gen/weights.hex", raw);
`endif
        for (wi = 0; wi < NWORDS; wi = wi + 1) begin
            for (k = 0; k < P; k = k + 1)
                wordv[2*k +: 2] = raw[wi * P + k];
            if (wi % 2 == 0)
                mem_even[wi/2] = wordv;
            else
                mem_odd[wi/2] = wordv;
        end
    end

    function automatic logic [ADDR_W-1:0] clamp_base(input logic [ADDR_W-1:0] a);
        if (a > DEPTH - P)
            clamp_base = DEPTH - P;
        else
            clamp_base = a;
    endfunction

    wire [ADDR_W-1:0] a_eff = clamp_base(base_addr);
    wire [ADDR_W-1:0] w_idx = a_eff / P[ADDR_W-1:0];
    wire [ADDR_W-1:0] r_mod = a_eff % P[ADDR_W-1:0];
    wire need_hi = (r_mod != 0);
    wire w_parity = w_idx[0];

    wire [ADDR_W-1:0] w_next = w_idx + 1'b1;
    wire [BANK_AW-1:0] even_addr = BANK_AW'((w_idx >> 1) + w_idx[0]);
    wire [BANK_AW-1:0] odd_addr = BANK_AW'(w_idx >> 1);
    wire [BANK_AW-1:0] even_addr_hi = BANK_AW'((w_next >> 1) + w_next[0]);
    wire [BANK_AW-1:0] odd_addr_hi = BANK_AW'(w_next >> 1);

    logic [WWORD-1:0] lo_word, hi_word;
    always_comb begin
        if (w_parity == 0)
            lo_word = mem_even[even_addr];
        else
            lo_word = mem_odd[odd_addr];
        if (!need_hi) begin
            hi_word = '0;
        end else if (w_parity == 0) begin
            if (w_idx + 1 >= NWORDS)
                hi_word = '0;
            else if ((w_idx + 1) % 2 == 0)
                hi_word = mem_even[even_addr_hi];
            else
                hi_word = mem_odd[odd_addr_hi];
        end else begin
            if (w_idx + 1 >= NWORDS)
                hi_word = '0;
            else if ((w_idx + 1) % 2 == 0)
                hi_word = mem_even[even_addr_hi];
            else
                hi_word = mem_odd[odd_addr_hi];
        end
    end

    logic [WWORD-1:0] s1_lo, s1_hi;
    logic [ADDR_W-1:0] s1_shift;
    logic s1_need_hi;
    logic s1_illegal;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            s1_lo <= '0;
            s1_hi <= '0;
            s1_shift <= '0;
            s1_need_hi <= 1'b0;
            s1_illegal <= 1'b0;
        end else if (advance) begin
            s1_lo <= lo_word;
            s1_hi <= hi_word;
            s1_shift <= r_mod * 2;
            s1_need_hi <= need_hi;
            s1_illegal <= addr_illegal;
        end
    end

    logic [4*P-1:0] concat;
    logic [4*P-1:0] shifted;
    logic s1_valid;
    always_comb begin
        concat = {s1_hi, s1_lo};
        shifted = concat >> s1_shift[4*P:0];
    end

    always_ff @(posedge clk) begin
        if (!rst_n)
            s1_valid <= 1'b0;
        else
            s1_valid <= advance;
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            trit_pack <= '0;
            rsp_valid <= 1'b0;
        end else if (s1_valid) begin
            trit_pack <= shifted[2*P-1:0];
            rsp_valid <= 1'b1;
        end else begin
            rsp_valid <= 1'b0;
        end
    end
endmodule

`default_nettype wire