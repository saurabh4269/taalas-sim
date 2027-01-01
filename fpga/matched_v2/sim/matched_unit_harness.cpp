#include <cstdio>
#include <cstdlib>
#include <verilated.h>
#include "Vmatched_unit_tb.h"

static vluint64_t main_time = 0;

double sc_time_stamp() { return main_time; }

int main(int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    Vmatched_unit_tb top;
    top.clk = 0;

    while (!Verilated::gotFinish() && main_time < 4000000) {
        if ((main_time % 10) == 0) {
            top.clk = 0;
            top.eval();
            top.clk = 1;
            top.eval();
        }
        main_time++;
    }

    if (top.errors != 0) {
        std::fprintf(stderr, "matched_unit_tb: %u errors\n", top.errors);
        return 1;
    }
    std::printf("matched_unit_tb: ok\n");
    return 0;
}