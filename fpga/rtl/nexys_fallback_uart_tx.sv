// Minimal 8N1 UART transmitter (byte queue).
`default_nettype none

module nexys_fallback_uart_tx #(
    parameter int CLKS_PER_BIT = 217
)(
    input  logic       clk,
    input  logic       rst_n,
    input  logic       send,
    input  logic [7:0] data,
    output logic       busy,
    output logic       tx
);
    localparam [1:0] ST_IDLE = 2'd0;
    localparam [1:0] ST_START = 2'd1;
    localparam [1:0] ST_DATA = 2'd2;
    localparam [1:0] ST_STOP = 2'd3;
    logic [1:0] st;
    logic [15:0] cnt;
    logic [2:0] bit_idx;
    logic [7:0] sh;

    assign busy = (st != ST_IDLE);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st <= ST_IDLE;
            cnt <= '0;
            bit_idx <= '0;
            sh <= '0;
            tx <= 1'b1;
        end else begin
            case (st)
                ST_IDLE: if (send) begin
                    sh <= data;
                    tx <= 1'b0;
                    cnt <= '0;
                    bit_idx <= '0;
                    st <= ST_START;
                end
                ST_START: if (cnt == CLKS_PER_BIT - 1) begin
                    cnt <= '0;
                    tx <= sh[0];
                    st <= ST_DATA;
                end else cnt <= cnt + 1'b1;
                ST_DATA: if (cnt == CLKS_PER_BIT - 1) begin
                    cnt <= '0;
                    if (bit_idx == 3'd7) begin
                        tx <= 1'b1;
                        st <= ST_STOP;
                    end else begin
                        bit_idx <= bit_idx + 3'd1;
                        tx <= sh[bit_idx + 3'd1];
                    end
                end else cnt <= cnt + 1'b1;
                ST_STOP: if (cnt == CLKS_PER_BIT - 1) begin
                    cnt <= '0;
                    st <= ST_IDLE;
                    tx <= 1'b1;
                end else cnt <= cnt + 1'b1;
                default: st <= ST_IDLE;
            endcase
        end
    end
endmodule

`default_nettype wire