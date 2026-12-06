// Distributed ROM and block ROM, same port and the same 1-cycle read.
// WEIGHT_HEX is the absolute path of fpga/gen/weights.hex, passed with
// yosys -DWEIGHT_HEX="\"...\"". Index {macro_i, addr} matches the LUT ROM.
`default_nettype none
module weight_rom_mem #(
    parameter ROM_STYLE = "distributed"
) (
    input  wire        clk,
    input  wire [8:0]  macro_i,
    input  wire [10:0] addr,
    output logic [1:0] trit
);
    (* rom_style = ROM_STYLE *) logic [1:0] mem [0:655359];
    initial $readmemh(`WEIGHT_HEX, mem);
    wire [19:0] index = {macro_i, addr};
    always_ff @(posedge clk) trit <= mem[index];
endmodule

module weight_rom_dist (
    input  wire        clk,
    input  wire [8:0]  macro_i,
    input  wire [10:0] addr,
    output logic [1:0] trit
);
    weight_rom_mem #(.ROM_STYLE("distributed")) u (
        .clk(clk), .macro_i(macro_i), .addr(addr), .trit(trit)
    );
endmodule

module weight_rom_bram (
    input  wire        clk,
    input  wire [8:0]  macro_i,
    input  wire [10:0] addr,
    output logic [1:0] trit
);
    weight_rom_mem #(.ROM_STYLE("block")) u (
        .clk(clk), .macro_i(macro_i), .addr(addr), .trit(trit)
    );
endmodule
`default_nettype wire
