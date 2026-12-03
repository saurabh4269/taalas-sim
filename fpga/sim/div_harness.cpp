// Clocks div_tb until it finishes. The pass/fail is the SV $finish code.
#include "Vdiv_tb.h"
#include "verilated.h"

int main(int argc, char** argv) {
  Verilated::commandArgs(argc, argv);
  Vdiv_tb* tb = new Vdiv_tb;
  while (!Verilated::gotFinish()) {
    tb->clk = 0;
    tb->eval();
    tb->clk = 1;
    tb->eval();
  }
  delete tb;
  return 0;
}
