// 1-cycle wrapper around the explicit LUT6_2 ROM.
// The combo module is weight_rom_combo, which the queue script produces
// by renaming module weight_rom in fpga/gen/weight_rom_lut.sv.
// trit is the address from the previous cycle, same as the distributed
// and block wrappers.
`default_nettype none
module weight_rom (
    input  wire       clk,
    input  wire [8:0] macro_i,
    input  wire [10:0] addr,
    output logic [1:0] trit
);
    wire [1:0] combo;
    weight_rom_combo u (.macro_i(macro_i), .addr(addr), .trit(combo));
    always_ff @(posedge clk) trit <= combo;
endmodule
`default_nettype wire
