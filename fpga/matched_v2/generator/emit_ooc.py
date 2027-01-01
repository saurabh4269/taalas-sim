"""OOC top and synthesis-side defines for matched_v2 aligned word-index access."""

from __future__ import annotations

from fpga.matched_v2.generator.families import STYLE_INDEX

MATCHED_N_TRITS = 16_384


def synth_defines(family: str, *, dynamic_rsp_ready: bool = False) -> list[str]:
    defs = [
        "-DMATCHED_V2_OOC",
        "-DWEIGHT_STORAGE_YOSYS_OOC",
    ]
    if dynamic_rsp_ready:
        defs.append("-DMATCHED_V2_OOC_DYNAMIC_RSP_READY")
    if family in ("init_p", "init_s"):
        defs.append("-DWEIGHT_STORAGE_YOSYS_PRIM")
    if family in ("bram", "lutram"):
        defs.append("-DMATCHED_V2_USE_WORD_HEX")
    if family == "bram":
        defs.append("-DMATCHED_V2_FORCE_BLOCK_RAM")
    # matched treatment: LUTRAM uses one registered read (no comb-read path).
    return defs


def verilator_defines(family: str) -> list[str]:
    defs = ["-DMATCHED_V2_SIM"]
    if family in ("init_p", "init_s"):
        defs.append("-DWEIGHT_STORAGE_YOSYS_PRIM")
    if family in ("bram", "lutram"):
        defs.append("-DMATCHED_V2_USE_WORD_HEX")
    if family == "logic":
        defs.append("-DMATCHED_V2_USE_LOGIC_ROM")
    return defs


def emit_ooc_top_sv(
    *,
    family: str,
    p: int,
    depth_words: int,
    addr_w: int,
    n_trits: int,
) -> str:
    style_ix = STYLE_INDEX[family]
    mod = f"matched_v2_{family}_P{p}"
    return f"""`default_nettype none
// Matched v2 OOC probe: aligned packed-word index, full ADDR_W, dynamic A8 OP path.
module {mod} (
  input  wire        clk,
  input  wire        rst_n,
  input  wire        stim,
  output logic [7:0] probe
);
  localparam int P = {p};
  localparam int N_TRITS = {n_trits};
  localparam int DEPTH_WORDS = {depth_words};
  localparam int ADDR_W = {addr_w};
  localparam int STYLE_IX = {style_ix};

  (* keep *) logic req_valid;
  (* keep *) wire  req_ready;
  (* keep *) logic [ADDR_W-1:0] req_addr;
  (* keep *) logic [15:0] req_tag;
  (* keep *) logic signed [7:0] req_act_op;
  (* keep *) logic signed [8*P-1:0] req_act_ip;
  (* keep *) logic req_first;
  (* keep *) logic req_last;

  logic rsp_valid;
  wire  rsp_ready;
`ifdef MATCHED_V2_OOC_DYNAMIC_RSP_READY
  (* keep *) logic rsp_ready_reg;
  always_ff @(posedge clk) begin
    if (!rst_n)
      rsp_ready_reg <= 1'b1;
    else if (rsp_valid)
      rsp_ready_reg <= stim;
    else
      rsp_ready_reg <= 1'b1;
  end
  assign rsp_ready = rsp_ready_reg;
`else
  wire rsp_ready_tied;
  assign rsp_ready_tied = 1'b1;
`endif
  logic signed [32*P-1:0] rsp_partial_op;
  logic signed [31:0] rsp_partial_ip;
  logic [2*P-1:0] rsp_trits;
  logic [15:0] rsp_tag;
  logic rsp_first;
  logic rsp_last;
  logic rsp_error;
  logic [3:0] rsp_error_code;
  logic diagnostic_error;
  logic fatal_error;

`ifndef MATCHED_V2_OOC_DYNAMIC_RSP_READY
  assign rsp_ready = rsp_ready_tied;
`endif

  // Dynamic address / activation walk: uses every ADDR_W bit and lane activations.
  always_ff @(posedge clk) begin
    if (!rst_n) begin
      req_valid <= 1'b0;
      req_addr <= '0;
      req_act_op <= '0;
      req_act_ip <= '0;
      req_tag <= '0;
      req_first <= 1'b0;
      req_last <= 1'b0;
    end else begin
      req_valid <= !fatal_error;
      if (req_valid && req_ready) begin
        req_addr <= {{req_addr[ADDR_W-2:0], stim}};
        req_act_op <= {{req_act_op[6:0], stim}};
        req_act_ip <= {{req_act_ip[8*P-2:0], stim}};
        req_tag <= {{req_tag[6:0], stim}};
      end
      req_first <= (req_addr == '0);
      req_last  <= (req_addr == DEPTH_WORDS - 1);
    end
  end

  matched_weight_unit_p #(
    .P(P),
    .N_TRITS(N_TRITS),
    .DEPTH_WORDS(DEPTH_WORDS),
    .ADDR_W(ADDR_W),
    .ACT_W(8),
    .FAMILY(STYLE_IX)
  ) u_unit (
    .clk(clk),
    .rst_n(rst_n),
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
    .rsp_trits(rsp_trits),
    .rsp_tag(rsp_tag),
    .rsp_first(rsp_first),
    .rsp_last(rsp_last),
    .rsp_error(rsp_error),
    .rsp_error_code(rsp_error_code),
    .diagnostic_error(diagnostic_error),
    .fatal_error(fatal_error)
  );

  logic [7:0] trit_obs;
  always_comb trit_obs = 8'(rsp_trits);

  integer ki;
  logic [31:0] fold_op;
  always_comb begin
    fold_op = 32'd0;
    for (ki = 0; ki < P; ki = ki + 1)
      fold_op ^= rsp_partial_op[32*ki +: 32];
  end

  always_ff @(posedge clk) begin
    if (!rst_n)
      probe <= '0;
    else
      probe <= fold_op[7:0]
             ^ fold_op[15:8]
             ^ fold_op[23:16]
             ^ fold_op[31:24]
             ^ rsp_partial_ip[7:0]
             ^ rsp_partial_ip[15:8]
             ^ trit_obs
             ^ {{7'b0, rsp_valid}}
             ^ {{7'b0, rsp_error}}
             ^ {{7'b0, stim}};
  end
endmodule
`default_nettype wire
"""