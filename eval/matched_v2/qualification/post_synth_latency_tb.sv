// Post-synth latency probe (uniform accept→rsp_valid cycles).
`default_nettype none

module post_synth_latency_tb #(
    parameter int P = 8,
    parameter int DEPTH_WORDS = 2048,
    parameter int ADDR_W = 11,
    parameter int ACT_W = 8,
    parameter int FAMILY = 0,
    parameter int EXPECT_LAT = 6,
    parameter int TAG_W = 16
) (
    input  logic clk,
    output logic [31:0] errors,
    output logic [7:0] lat_cycles [0:3]
);
    logic rst_n;
    logic req_valid, req_ready;
    logic [ADDR_W-1:0] req_addr;
    logic [TAG_W-1:0] req_tag;
    logic signed [ACT_W-1:0] req_act_op;
    logic signed [ACT_W*P-1:0] req_act_ip;
    logic req_first, req_last;
    logic rsp_valid, rsp_ready;
    logic signed [31:0] rsp_partial_ip;
    logic signed [32*P-1:0] rsp_partial_op;
    logic [2*P-1:0] rsp_trits;
    logic [TAG_W-1:0] rsp_tag;
    logic rsp_first, rsp_last;
    logic rsp_error;
    logic fatal_error;

    matched_weight_unit_p u (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_addr(req_addr), .req_tag(req_tag),
        .req_act_op(req_act_op), .req_act_ip(req_act_ip),
        .req_first(req_first), .req_last(req_last),
        .rsp_valid(rsp_valid), .rsp_ready(rsp_ready),
        .rsp_partial_ip(rsp_partial_ip), .rsp_partial_op(rsp_partial_op),
        .rsp_trits(rsp_trits), .rsp_tag(rsp_tag), .rsp_first(rsp_first), .rsp_last(rsp_last),
        .rsp_error(rsp_error), .rsp_error_code(),
        .diagnostic_error(), .fatal_error(fatal_error)
    );

    task automatic measure_lat(input int word, output int lat);
        integer c;
        begin
            c = 0;
            req_addr = word[ADDR_W-1:0];
            req_act_op = 8'sd11;
            req_act_ip = '0;
            req_tag = 16'hA001;
            req_first = (word == 0);
            req_last = (word == DEPTH_WORDS - 1);
            req_valid = 1'b1;
            while (!req_ready) begin
                @(posedge clk);
                c = c + 1;
            end
            @(posedge clk);
            req_valid = 1'b0;
            while (!rsp_valid) begin
                @(posedge clk);
                c = c + 1;
            end
            lat = c;
            rsp_ready = 1'b1;
            @(posedge clk);
            rsp_ready = 1'b1;
        end
    endtask

    int wlist [0:3];
    int lats [0:3];
    integer k;

    initial begin
        errors = 0;
        rst_n = 0;
        req_valid = 0;
        rsp_ready = 1;
        repeat (4) @(posedge clk);
        rst_n = 1;
        repeat (2) @(posedge clk);
        wlist[0] = 0;
        wlist[1] = 1;
        wlist[2] = DEPTH_WORDS / 2;
        wlist[3] = DEPTH_WORDS - 1;
        for (k = 0; k < 4; k = k + 1) begin
            measure_lat(wlist[k], lats[k]);
            lat_cycles[k] = lats[k][7:0];
        end
        for (k = 1; k < 4; k = k + 1)
            if (lats[k] !== lats[0])
                errors = errors + 1;
        if (lats[0] !== EXPECT_LAT)
            errors = errors + 1;
        $finish;
    end
endmodule

`default_nettype wire