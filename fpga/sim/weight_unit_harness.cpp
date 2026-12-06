#include "Vweight_unit_tb.h"
#include "verilated.h"

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Vweight_unit_tb* tb = new Vweight_unit_tb;
    while (!Verilated::gotFinish()) {
        tb->clk = !tb->clk;
        tb->eval();
    }
    delete tb;
    return 0;
}