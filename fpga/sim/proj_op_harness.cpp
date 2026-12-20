#include "Vproj_op_tb.h"
#include "verilated.h"

int main(int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    Vproj_op_tb tb;

    tb.clk = 0;
    while (!Verilated::gotFinish()) {
        tb.eval();
        tb.clk = !tb.clk;
    }
    return 0;
}