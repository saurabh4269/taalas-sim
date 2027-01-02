#include <cstdio>
#include <cstdlib>
#include <verilated.h>
#include "Vpost_synth_latency_tb.h"

static vluint64_t main_time = 0;

double sc_time_stamp() { return main_time; }

int main(int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    Vpost_synth_latency_tb top;
    top.clk = 0;

    while (!Verilated::gotFinish() && main_time < 8000000) {
        top.clk = !top.clk;
        top.eval();
        main_time++;
    }

    if (top.errors != 0) {
        std::fprintf(stderr, "latency_tb errors=%u\n", (unsigned)top.errors);
        return 1;
    }
    return 0;
}