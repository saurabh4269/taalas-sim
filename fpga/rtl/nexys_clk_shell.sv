// Nexys Video clock shell: 100 MHz reference and B25/B20/B12P5 processing cohorts (S0 §11.2).
// Synthesis targets MMCME2_BASE; Verilator uses an equivalent integer divider (simulated).
`default_nettype none
module nexys_clk_shell #(
    parameter int COHORT = 0, // 0=B25 25 MHz, 1=B20 20 MHz, 2=B12P5 12.5 MHz
    parameter logic FORCE_LOCK_LOSS = 1'b0
)(
    input  wire board_clk,
    input  wire rst, // active high from board button inversion
    output wire core_clk,
    output wire locked,
    output wire [15:0] clks_per_bit
);
    // MMCM CLKOUT0_DIVIDE_F uses 40/50/80 for 25/20/12.5 MHz from 100 MHz in synthesis.
    localparam int DIV_B25   = 40;
    localparam int DIV_B20   = 50;
    localparam int DIV_B12P5 = 80;
    localparam int SIM_HALF_DIV_B25   = 2; // toggle every 2 board cycles -> 25 MHz
    localparam int SIM_HALF_DIV_B20   = 2; // Verilator approximates ~25 MHz; MMCM is exact at 20 MHz
    localparam int SIM_HALF_DIV_B12P5 = 4; // 100/8=12.5 MHz -> half period 4 board cycles

    wire [15:0] cpb =
        (COHORT == 0) ? 16'd217 :
        (COHORT == 1) ? 16'd174 :
        16'd109;
    assign clks_per_bit = cpb;

`ifdef VERILATOR
    localparam int DIV =
        (COHORT == 0) ? SIM_HALF_DIV_B25 :
        (COHORT == 1) ? SIM_HALF_DIV_B20 :
        SIM_HALF_DIV_B12P5;
    logic [7:0] cnt;
    logic [7:0] lock_wait;
    logic lock_r;
    always_ff @(posedge board_clk or posedge rst) begin
        if (rst) begin
            cnt <= '0;
            core_clk <= 1'b0;
            lock_r <= 1'b0;
            lock_wait <= '0;
        end else begin
            if (FORCE_LOCK_LOSS) begin
                lock_r <= 1'b0;
                lock_wait <= '0;
            end else if (!lock_r) begin
                if (lock_wait >= 8'd32)
                    lock_r <= 1'b1;
                else
                    lock_wait <= lock_wait + 8'd1;
            end
            if (cnt == DIV - 1) begin
                cnt <= '0;
                core_clk <= ~core_clk;
            end else
                cnt <= cnt + 8'd1;
        end
    end
    assign locked = lock_r;
`else
    wire clkfb;
    wire mmcm_rst = rst;
    wire mmcm_locked;
    wire mmcm_clk0;

    generate
        if (COHORT == 0) begin : gen_mmcm_b25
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
                .RST(mmcm_rst)
            );
        end else if (COHORT == 1) begin : gen_mmcm_b20
            MMCME2_BASE #(
                .BANDWIDTH("OPTIMIZED"),
                .CLKFBOUT_MULT_F(10.0),
                .CLKFBOUT_PHASE(0.0),
                .CLKIN1_PERIOD(10.0),
                .DIVCLK_DIVIDE(1),
                .CLKOUT0_DIVIDE_F(50.0),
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
                .RST(mmcm_rst)
            );
        end else begin : gen_mmcm_b12p5
            MMCME2_BASE #(
                .BANDWIDTH("OPTIMIZED"),
                .CLKFBOUT_MULT_F(10.0),
                .CLKFBOUT_PHASE(0.0),
                .CLKIN1_PERIOD(10.0),
                .DIVCLK_DIVIDE(1),
                .CLKOUT0_DIVIDE_F(80.0),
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
                .RST(mmcm_rst)
            );
        end
    endgenerate

    BUFG u_bufg (.I(mmcm_clk0), .O(core_clk));
    assign locked = mmcm_locked && !FORCE_LOCK_LOSS;
`endif
endmodule
`default_nettype wire