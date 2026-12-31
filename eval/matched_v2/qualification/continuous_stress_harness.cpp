#include "Vcontinuous_req_stress_tb.h"
#include "verilated.h"

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Vcontinuous_req_stress_tb* top = new Vcontinuous_req_stress_tb;
    top->clk = 0;
    while (!Verilated::gotFinish()) {
        top->clk = !top->clk;
        top->eval();
    }
    const int rc = top->errors == 0 ? 0 : 1;
    delete top;
    return rc;
}