// Minimal 8N1 UART transmitter (byte queue).
`default_nettype none

module nexys_fallback_uart_tx #(
    parameter int CLKS_PER_BIT = 217
)(
    input  wire       clk,
    input  wire       rst_n,
    input  wire       send,
    input  wire [7:0] data,
    output wire       busy,
    output reg        tx
);
    typedef enum logic [1:0] {IDLE, START, DATA, STOP} st_e;
    st_e st;
    logic [15:0] cnt;
    logic [2:0] bit;
    logic [7:0] sh;

    assign busy = (st != IDLE);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st <= IDLE;
            cnt <= '0;
            bit <= '0;
            sh <= '0;
            tx <= 1'b1;
        end else begin
            case (st)
                IDLE: if (send) begin
                    sh <= data;
                    tx <= 1'b0;
                    cnt <= '0;
                    bit <= '0;
                    st <= START;
                end
                START: if (cnt == CLKS_PER_BIT - 1) begin
                    cnt <= '0;
                    tx <= sh[0];
                    st <= DATA;
                end else cnt <= cnt + 1'b1;
                DATA: if (cnt == CLKS_PER_BIT - 1) begin
                    cnt <= '0;
                    if (bit == 3'd7) begin
                        tx <= 1'b1;
                        st <= STOP;
                    end else begin
                        bit <= bit + 3'd1;
                        tx <= sh[bit + 3'd1];
                    end
                end else cnt <= cnt + 1'b1;
                STOP: if (cnt == CLKS_PER_BIT - 1) begin
                    cnt <= '0;
                    st <= IDLE;
                    tx <= 1'b1;
                end else cnt <= cnt + 1'b1;
                default: st <= IDLE;
            endcase
        end
    end
endmodule

`default_nettype wire