#include <cstdio>
#include <cstdlib>
#include <verilated.h>
#include "Vqualification_scenarios_tb.h"

static vluint64_t main_time = 0;

double sc_time_stamp() { return main_time; }

int main(int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    Vqualification_scenarios_tb top;
    top.clk = 0;

    while (!Verilated::gotFinish() && main_time < 8000000) {
        if ((main_time % 10) == 0) {
            top.clk = 0;
            top.eval();
            top.clk = 1;
            top.eval();
        }
        main_time++;
    }

    if (top.errors != 0) {
        std::fprintf(stderr, "qual_tb scenario=%u errors=%u\n",
                     (unsigned)top.scenario_id, (unsigned)top.errors);
        return 1;
    }
    std::printf("qual_tb: ok scenario=%u\n", (unsigned)top.scenario_id);
    return 0;
}