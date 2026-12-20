#include "Vweight_unit_matched_families_tb.h"
#include "verilated.h"

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    auto* tb = new Vweight_unit_matched_families_tb;
    while (!Verilated::gotFinish()) {
        tb->clk = !tb->clk;
        tb->eval();
    }
    delete tb;
    return 0;
}