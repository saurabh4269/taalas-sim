// S0 §11.7 hardware counters: 64-bit saturating exclusive categories + overlapping metrics.
`default_nettype none
module taalas_counters #(
    parameter int SCHEMA_VERSION = 8'd1
)(
    input  logic clk,
    input  logic rst_n,
    input  logic counting_en,
    input  logic [3:0] exclusive_sel,
    input  logic inc_accepted_prompt,
    input  logic inc_processed_position,
    input  logic inc_generated_char,
    input  logic inc_uart_rx,
    input  logic inc_uart_tx,
    input  logic inc_framing_err,
    input  logic inc_protocol_err,
    input  logic inc_digested_logit,
    output logic [7:0] schema_version_out,
    output logic [63:0] total_core_cycles,
    output logic [63:0] input_cycles,
    output logic [63:0] embedding_cycles,
    output logic [63:0] norm_cycles,
    output logic [63:0] quant_cycles,
    output logic [63:0] projection_issue_cycles,
    output logic [63:0] projection_other_cycles,
    output logic [63:0] writeback_cycles,
    output logic [63:0] attention_kv_cycles,
    output logic [63:0] division_cycles,
    output logic [63:0] mlp_residual_cycles,
    output logic [63:0] head_cycles,
    output logic [63:0] output_service_cycles,
    output logic [63:0] output_stall_cycles,
    output logic [63:0] other_cycles,
    output logic [63:0] accepted_prompt_positions,
    output logic [63:0] processed_positions,
    output logic [63:0] generated_characters,
    output logic [63:0] uart_rx_bytes,
    output logic [63:0] uart_tx_bytes,
    output logic [63:0] framing_errors,
    output logic [63:0] protocol_errors,
    output logic [63:0] digested_logits,
    output logic       overflow_any
);
    assign schema_version_out = SCHEMA_VERSION[7:0];

    logic [63:0] n_total, n_in, n_emb, n_norm, n_quant, n_piss, n_poth, n_wb, n_attn, n_div;
    logic [63:0] n_mlp, n_head, n_outsvc, n_outstl, n_other;
    logic [63:0] n_accpr, n_proc, n_gen, n_urx, n_utx, n_frame, n_proto, n_digest;
    logic ovf_acc;

    function automatic [63:0] sat_inc(input logic [63:0] v);
        sat_inc = (v == 64'hFFFF_FFFF_FFFF_FFFF) ? v : v + 64'd1;
    endfunction

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            n_total <= '0;
            n_in <= '0;
            n_emb <= '0;
            n_norm <= '0;
            n_quant <= '0;
            n_piss <= '0;
            n_poth <= '0;
            n_wb <= '0;
            n_attn <= '0;
            n_div <= '0;
            n_mlp <= '0;
            n_head <= '0;
            n_outsvc <= '0;
            n_outstl <= '0;
            n_other <= '0;
            n_accpr <= '0;
            n_proc <= '0;
            n_gen <= '0;
            n_urx <= '0;
            n_utx <= '0;
            n_frame <= '0;
            n_proto <= '0;
            n_digest <= '0;
            ovf_acc <= 1'b0;
        end else begin
            if (counting_en) begin
                n_total <= sat_inc(n_total);
                case (exclusive_sel)
                    4'd0: n_in <= sat_inc(n_in);
                    4'd1: n_emb <= sat_inc(n_emb);
                    4'd2: n_norm <= sat_inc(n_norm);
                    4'd3: n_quant <= sat_inc(n_quant);
                    4'd4: n_piss <= sat_inc(n_piss);
                    4'd5: n_poth <= sat_inc(n_poth);
                    4'd6: n_wb <= sat_inc(n_wb);
                    4'd7: n_attn <= sat_inc(n_attn);
                    4'd8: n_div <= sat_inc(n_div);
                    4'd9: n_mlp <= sat_inc(n_mlp);
                    4'd10: n_head <= sat_inc(n_head);
                    4'd11: n_outsvc <= sat_inc(n_outsvc);
                    4'd12: n_outstl <= sat_inc(n_outstl);
                    default: n_other <= sat_inc(n_other);
                endcase
            end
            if (inc_accepted_prompt)
                n_accpr <= sat_inc(n_accpr);
            if (inc_processed_position)
                n_proc <= sat_inc(n_proc);
            if (inc_generated_char)
                n_gen <= sat_inc(n_gen);
            if (inc_uart_rx)
                n_urx <= sat_inc(n_urx);
            if (inc_uart_tx)
                n_utx <= sat_inc(n_utx);
            if (inc_framing_err)
                n_frame <= sat_inc(n_frame);
            if (inc_protocol_err)
                n_proto <= sat_inc(n_proto);
            if (inc_digested_logit)
                n_digest <= sat_inc(n_digest);
        end
    end

    assign total_core_cycles = n_total;
    assign input_cycles = n_in;
    assign embedding_cycles = n_emb;
    assign norm_cycles = n_norm;
    assign quant_cycles = n_quant;
    assign projection_issue_cycles = n_piss;
    assign projection_other_cycles = n_poth;
    assign writeback_cycles = n_wb;
    assign attention_kv_cycles = n_attn;
    assign division_cycles = n_div;
    assign mlp_residual_cycles = n_mlp;
    assign head_cycles = n_head;
    assign output_service_cycles = n_outsvc;
    assign output_stall_cycles = n_outstl;
    assign other_cycles = n_other;
    assign accepted_prompt_positions = n_accpr;
    assign processed_positions = n_proc;
    assign generated_characters = n_gen;
    assign uart_rx_bytes = n_urx;
    assign uart_tx_bytes = n_utx;
    assign framing_errors = n_frame;
    assign protocol_errors = n_proto;
    assign digested_logits = n_digest;
    assign overflow_any = ovf_acc;
endmodule
`default_nettype wire