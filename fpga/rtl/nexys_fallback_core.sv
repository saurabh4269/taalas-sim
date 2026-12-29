// On-chip golden-vector checker for one T16/T2 projection slice (S0 weight_unit_p).
`default_nettype none

module nexys_fallback_core #(
    parameter int P = 16,
    parameter int DEPTH = 16384,
    parameter int ADDR_W = 14,
    parameter int STYLE = 2, // 2=BRAM, 4=INIT-S
    parameter logic [31:0] BUILD_ID = 32'hFB16_0001
)(
    input  wire       board_clk,
    input  wire       cpu_resetn,
    input  wire       uart_rx,
    output wire       uart_tx,
    output wire [7:0] status_led
);
    `include "golden_params.svh"

    wire board_rst = ~cpu_resetn;
    wire core_clk;
    wire locked;
    wire core_rst_n;
    wire clkfb;
    wire mmcm_clk0;
    wire mmcm_locked;
    MMCME2_BASE #(
        .BANDWIDTH("OPTIMIZED"),
        .CLKFBOUT_MULT_F(10.0),
        .CLKFBOUT_PHASE(0.0),
        .CLKIN1_PERIOD(10.0),
        .DIVCLK_DIVIDE(1),
        .CLKOUT0_DIVIDE_F(40.0),
        .CLKOUT0_PHASE(0.0),
        .CLKOUT0_DUTY_CYCLE(0.5),
        .STARTUP_WAIT("FALSE")
    ) u_mmcm (
        .CLKIN1(board_clk),
        .CLKFBIN(clkfb),
        .CLKFBOUT(clkfb),
        .CLKOUT0(mmcm_clk0),
        .CLKOUT0B(),
        .CLKOUT1(),
        .CLKOUT1B(),
        .CLKOUT2(),
        .CLKOUT2B(),
        .CLKOUT3(),
        .CLKOUT3B(),
        .CLKOUT4(),
        .CLKOUT5(),
        .CLKOUT6(),
        .LOCKED(mmcm_locked),
        .PWRDWN(1'b0),
        .RST(board_rst)
    );
    BUFG u_bufg (.I(mmcm_clk0), .O(core_clk));
    assign locked = mmcm_locked;
    wire raw_rst_n = !board_rst && locked;
    logic [1:0] rst_pipe;
    always_ff @(posedge core_clk or negedge raw_rst_n) begin
        if (!raw_rst_n)
            rst_pipe <= 2'b00;
        else
            rst_pipe <= {rst_pipe[0], 1'b1};
    end
    assign core_rst_n = rst_pipe[1];

    localparam int ACT_W = 8;
    localparam int UART_CPB = 217; // B25 @ 25 MHz → ~115200 baud (projected)

    wire tx_busy;
    wire tx_send;
    logic [7:0] tx_byte;

    nexys_fallback_uart_tx #(.CLKS_PER_BIT(UART_CPB)) u_uart (
        .clk(core_clk),
        .rst_n(core_rst_n),
        .send(tx_send),
        .data(tx_byte),
        .busy(tx_busy),
        .tx(uart_tx)
    );

    wire req_valid, req_ready;
    logic [ADDR_W-1:0] req_addr;
    logic [7:0] req_tag;
    logic signed [ACT_W-1:0] req_act_op;
    logic signed [ACT_W*P-1:0] req_act_ip;
    logic req_first, req_last;
    logic rsp_valid;
    wire  rsp_ready;
    logic signed [31:0] rsp_partial_ip;
    logic signed [32*P-1:0] rsp_partial_op;
    logic [7:0] rsp_tag;
    logic rsp_error;
    logic fatal_error;

    assign rsp_ready = 1'b1;

    weight_unit_p #(
        .P(P),
        .DEPTH(DEPTH),
        .ADDR_W(ADDR_W),
        .ACT_W(ACT_W),
        .STYLE(STYLE),
        .SCHEDULE_IP(1'b1)
    ) u_unit (
        .clk(core_clk),
        .rst_n(core_rst_n),
        .req_valid(req_valid),
        .req_ready(req_ready),
        .req_addr(req_addr),
        .req_tag(req_tag),
        .req_act_op(req_act_op),
        .req_act_ip(req_act_ip),
        .req_first(req_first),
        .req_last(req_last),
        .rsp_valid(rsp_valid),
        .rsp_ready(rsp_ready),
        .rsp_partial_ip(rsp_partial_ip),
        .rsp_partial_op(rsp_partial_op),
        .rsp_trits(),
        .rsp_tag(rsp_tag),
        .rsp_first(),
        .rsp_last(),
        .rsp_error(rsp_error),
        .rsp_error_code(),
        .diagnostic_error(),
        .fatal_error(fatal_error)
    );

    localparam [2:0] S_BOOT = 3'd0;
    localparam [2:0] S_ARM = 3'd1;
    localparam [2:0] S_ISSUE = 3'd2;
    localparam [2:0] S_WAIT_RSP = 3'd3;
    localparam [2:0] S_ADV = 3'd4;
    localparam [2:0] S_REPORT = 3'd5;
    localparam [2:0] S_HOLD = 3'd6;

    logic [2:0] st;
    logic [15:0] boot_cnt;
    logic [7:0] vec_idx;
    logic [63:0] cycle_ctr;
    logic [63:0] cycles_at_start;
    logic pass_flag;
    logic [7:0] mism_idx;

    logic [7:0] tx_msg [0:127];
    logic [7:0] tx_len;
    logic [7:0] tx_pos;
    logic tx_arm;
    assign tx_send = tx_arm && !tx_busy;
    assign tx_byte = tx_msg[tx_pos];

    function automatic logic signed [ACT_W*P-1:0] pack_ip(input int idx);
        integer k;
        begin
            pack_ip = '0;
            for (k = 0; k < P; k = k + 1)
                pack_ip[ACT_W*k +: ACT_W] = fb_act_ip_at(idx, k);
        end
    endfunction

    function automatic logic vec_match(input int idx);
        integer lane;
        begin
            vec_match = 1'b1;
            if (rsp_partial_ip != fb_exp_ip_at(idx))
                vec_match = 1'b0;
            for (lane = 0; lane < P; lane = lane + 1)
                if (rsp_partial_op[32*lane +: 32] != fb_exp_op_at(idx, lane))
                    vec_match = 1'b0;
        end
    endfunction

    task automatic load_banner;
        integer i;
        begin
            for (i = 0; i < 128; i = i + 1)
                tx_msg[i] = 8'h00;
            tx_msg[0] = 8'h46; tx_msg[1] = 8'h43; tx_msg[2] = 8'h43; tx_msg[3] = 8'h4D;
            tx_msg[4] = 8'h2D; tx_msg[5] = 8'h46; tx_msg[6] = 8'h42; tx_msg[7] = 8'h20;
            tx_msg[8] = 8'h50; tx_msg[9] = 8'h20;
            tx_msg[10] = 8'h30 + ((P / 10) % 10);
            tx_msg[11] = 8'h30 + (P % 10);
            tx_msg[12] = 8'h20;
            tx_msg[13] = 8'h53; tx_msg[14] = 8'h54; tx_msg[15] = 8'h3D;
            tx_msg[16] = 8'h30 + STYLE;
            tx_msg[17] = 8'h0A;
            tx_len = 18;
        end
    endtask

    task automatic load_result;
        integer i;
        logic [15:0] cyc_lo;
        begin
            cyc_lo = cycle_ctr[15:0];
            for (i = 0; i < 128; i = i + 1)
                tx_msg[i] = 8'h00;
            tx_msg[0] = 8'h52; tx_msg[1] = 8'h45; tx_msg[2] = 8'h53; tx_msg[3] = 8'h55;
            tx_msg[4] = 8'h4C; tx_msg[5] = 8'h54; tx_msg[6] = 8'h20;
            tx_msg[7] = 8'h70; tx_msg[8] = 8'h61; tx_msg[9] = 8'h73; tx_msg[10] = 8'h73;
            tx_msg[11] = 8'h3D;
            tx_msg[12] = pass_flag ? 8'h31 : 8'h30;
            tx_msg[13] = 8'h20;
            tx_msg[14] = 8'h63; tx_msg[15] = 8'h79; tx_msg[16] = 8'h63; tx_msg[17] = 8'h6C;
            tx_msg[18] = 8'h65; tx_msg[19] = 8'h73; tx_msg[20] = 8'h3D;
            tx_msg[21] = 8'h30 + ((cyc_lo / 10000) % 10);
            tx_msg[22] = 8'h30 + ((cyc_lo / 1000) % 10);
            tx_msg[23] = 8'h30 + ((cyc_lo / 100) % 10);
            tx_msg[24] = 8'h30 + ((cyc_lo / 10) % 10);
            tx_msg[25] = 8'h30 + (cyc_lo % 10);
            tx_msg[26] = 8'h20;
            tx_msg[27] = 8'h76; tx_msg[28] = 8'h65; tx_msg[29] = 8'h63; tx_msg[30] = 8'h3D;
            tx_msg[31] = 8'h30 + (FB_N_VEC / 10);
            tx_msg[32] = 8'h30 + (FB_N_VEC % 10);
            tx_msg[33] = 8'h0A;
            tx_len = 34;
        end
    endtask

    always_ff @(posedge core_clk or negedge core_rst_n) begin
        if (!core_rst_n) begin
            st <= S_BOOT;
            boot_cnt <= '0;
            vec_idx <= '0;
            cycle_ctr <= '0;
            pass_flag <= 1'b1;
            mism_idx <= 8'hFF;
            req_valid <= 1'b0;
            req_addr <= '0;
            req_act_op <= '0;
            req_act_ip <= '0;
            req_tag <= '0;
            req_first <= 1'b0;
            req_last <= 1'b0;
            tx_pos <= '0;
            tx_arm <= 1'b0;
        end else begin
            cycle_ctr <= cycle_ctr + 64'd1;
            req_valid <= 1'b0;
            tx_arm <= 1'b0;
            if ((st == S_BOOT || st == S_HOLD) && !tx_busy && tx_pos < tx_len)
                tx_arm <= 1'b1;

            case (st)
                S_BOOT: begin
                    if (boot_cnt == 16'd0) begin
                        load_banner();
                        tx_pos <= '0;
                    end
                    if (tx_send)
                        tx_pos <= tx_pos + 8'd1;
                    if (tx_len != 0 && tx_pos >= tx_len && !tx_busy) begin
                        st <= S_ARM;
                        cycles_at_start <= cycle_ctr;
                    end
                    boot_cnt <= boot_cnt + 16'd1;
                end
                S_ARM: begin
                    vec_idx <= '0;
                    pass_flag <= 1'b1;
                    mism_idx <= 8'hFF;
                    st <= S_ISSUE;
                end
                S_ISSUE: begin
                    if (!fatal_error && vec_idx < FB_N_VEC) begin
                        req_valid <= 1'b1;
                        req_addr <= fb_base_at(vec_idx);
                        req_act_op <= fb_act_op_at(vec_idx);
                        req_act_ip <= pack_ip(vec_idx);
                        req_tag <= vec_idx;
                        req_first <= (vec_idx == 0);
                        req_last <= (vec_idx == FB_N_VEC - 1);
                        if (req_ready) begin
                            req_valid <= 1'b0;
                            st <= S_WAIT_RSP;
                        end
                    end else
                        st <= S_REPORT;
                end
                S_WAIT_RSP: begin
                    if (rsp_valid) begin
                        if (!vec_match(vec_idx)) begin
                            pass_flag <= 1'b0;
                            mism_idx <= vec_idx;
                        end
                        st <= S_ADV;
                    end
                end
                S_ADV: begin
                    if (vec_idx + 1 >= FB_N_VEC)
                        st <= S_REPORT;
                    else begin
                        vec_idx <= vec_idx + 8'd1;
                        st <= S_ISSUE;
                    end
                end
                S_REPORT: begin
                    cycle_ctr <= cycle_ctr - cycles_at_start;
                    load_result();
                    tx_pos <= '0;
                    st <= S_HOLD;
                end
                S_HOLD: begin
                    if (tx_send)
                        tx_pos <= tx_pos + 8'd1;
                end
                default: st <= S_HOLD;
            endcase
        end
    end

    assign status_led = {pass_flag, mism_idx[6:0], 1'b0};
endmodule

`default_nettype wire