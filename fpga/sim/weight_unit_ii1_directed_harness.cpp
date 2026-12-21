#include "Vweight_unit_ii1_directed_tb.h"
#include "verilated.h"

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Vweight_unit_ii1_directed_tb* tb = new Vweight_unit_ii1_directed_tb;
    tb->clk = 0;
    while (!Verilated::gotFinish()) {
        tb->clk = !tb->clk;
        tb->eval();
    }
    delete tb;
    return 0;
}