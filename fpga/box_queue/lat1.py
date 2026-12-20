"""Turn the combinational weight read into a 1-cycle read.

The three Artix ROM styles (LUT6_2, distributed, BRAM) all present trit
one cycle after the address. S_MVM presents the address. S_MVM_LAT
consumes trit. i and j do not change between those two states, so the
activation q_sx still belongs to that address.

Each weight then takes two core clocks. That is the latency accounting.
It is not the one-weight-per-clock schedule of the combinational core.
"""

from __future__ import annotations

from pathlib import Path

ENUM_OLD = "S_AMAX, S_QUANT, S_QWAIT, S_MVM, S_OPWAIT, S_DEQ, S_DWAIT,"
ENUM_NEW = "S_AMAX, S_QUANT, S_QWAIT, S_MVM, S_MVM_LAT, S_OPWAIT, S_DEQ, S_DWAIT,"

ROM_OLD = """    wire [1:0] trit;
    wire [2:0] ir3 = i[8:6];
    wire [8:0] ir_gc = gc8 ? {3'b0, ir3, 3'b0} : {4'b0, ir3, 2'b0};
    wire [8:0] macro_i = mbase + ir_gc + {5'b0, j[7:5]};
    wire [10:0] waddr = {i[5:0], j[4:0]};
    weight_rom u_w (.macro_i(macro_i), .addr(waddr), .trit(trit));
"""

ROM_NEW = """    // trit is the weight addressed on the previous cycle. All three
    // ROM styles register it. S_MVM_LAT is the cycle that uses it.
    logic [1:0] trit;
    wire [2:0] ir3 = i[8:6];
    wire [8:0] ir_gc = gc8 ? {3'b0, ir3, 3'b0} : {4'b0, ir3, 2'b0};
    wire [8:0] macro_i = mbase + ir_gc + {5'b0, j[7:5]};
    wire [10:0] waddr = {i[5:0], j[4:0]};
    weight_rom u_w (.clk(clk), .macro_i(macro_i), .addr(waddr), .trit(trit));
"""

MVM_OLD = """                S_MVM: begin
                    if (i + 9'd1 == n_in) begin
                        acc_mem[j[7:0]] <= acc_next;
                        acc <= '0;
                        i <= '0;
                        if (j + 9'd1 == n_out) begin
                            j <= '0;
                            micro <= S_DEQ;
                        end else j <= j + 9'd1;
                    end else begin
                        acc <= acc_next;
                        i <= i + 9'd1;
                    end
                end
"""

MVM_NEW = """                S_MVM: begin
                    micro <= S_MVM_LAT;
                end
                S_MVM_LAT: begin
                    if (i + 9'd1 == n_in) begin
                        acc_mem[j[7:0]] <= acc_next;
                        acc <= '0;
                        i <= '0;
                        if (j + 9'd1 == n_out) begin
                            j <= '0;
                            micro <= S_DEQ;
                        end else begin
                            j <= j + 9'd1;
                            micro <= S_MVM;
                        end
                    end else begin
                        acc <= acc_next;
                        i <= i + 9'd1;
                        micro <= S_MVM;
                    end
                end
"""


def transform(src: str) -> str:
    for old, new, label in (
        (ENUM_OLD, ENUM_NEW, "state enum"),
        (ROM_OLD, ROM_NEW, "weight_rom instance"),
        (MVM_OLD, MVM_NEW, "S_MVM"),
    ):
        count = src.count(old)
        if count != 1:
            raise SystemExit(f"lat1 anchor {label} matched {count} times")
        src = src.replace(old, new, 1)
    note = (
        "Latency-matched core: trit is registered, and S_MVM_LAT waits one "
        "cycle before the MAC. Two clocks per weight."
    )
    if note not in src:
        src = src.replace(
            "The 320 mask-ROM macros are one shared weight_rom (combo, so one MAC\n// per clock).",
            "The 320 mask-ROM macros are one shared weight_rom. This copy registers\n"
            "// trit and waits in S_MVM_LAT, so the MAC is one weight per two clocks.\n"
            "// " + note,
            1,
        )
    return src


def write_core(src: Path, dest: Path) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(transform(src.read_text()))
