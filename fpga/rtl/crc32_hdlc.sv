// CRC-32/ISO-HDLC (reflected poly 0xEDB88320) byte engine for protocol v2.
`default_nettype none
module crc32_hdlc (
    input  logic clk,
    input  logic rst_n,
    input  logic init,
    input  logic byte_en,
    input  logic [7:0] byte_in,
    output logic [31:0] crc_out
);
    logic [31:0] crc_r;
    assign crc_out = ~crc_r;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            crc_r <= 32'hFFFF_FFFF;
        else if (init)
            crc_r <= 32'hFFFF_FFFF;
        else if (byte_en) begin
            logic [31:0] c;
            logic [7:0] b;
            c = crc_r;
            b = byte_in;
            for (int i = 0; i < 8; i++) begin
                logic lsb;
                lsb = c[0] ^ b[i];
                c = {1'b0, c[31:1]};
                if (lsb)
                    c ^= 32'hEDB8_8320;
            end
            crc_r <= c;
        end
    end
endmodule
`default_nettype wire