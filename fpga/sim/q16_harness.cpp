// Drives q16_unit. One decimal command per line, one decimal result.
//   MUL a b
//   DIV n d
//   DEQ acc wscale amax
//   QUANT v amax
//   RSQ var_u64
//   QUIT
#include "Vq16_unit.h"
#include "verilated.h"

#include <cstdint>
#include <iostream>
#include <sstream>
#include <string>

static void tick(Vq16_unit* t) {
  t->clk = 0;
  t->eval();
  t->clk = 1;
  t->eval();
}

int main(int argc, char** argv) {
  Verilated::commandArgs(argc, argv);
  Vq16_unit* t = new Vq16_unit;
  t->clk = 0;
  t->rst_n = 0;
  t->sqrt_start = 0;
  t->a = 0;
  t->b = 0;
  t->c = 0;
  t->n64 = 0;
  t->d64 = 0;
  t->var_q = 0;
  for (int i = 0; i < 4; ++i) tick(t);
  t->rst_n = 1;
  tick(t);

  std::string line;
  while (std::getline(std::cin, line)) {
    if (!line.empty() && line.back() == '\r') line.pop_back();
    std::istringstream in(line);
    std::string op;
    in >> op;
    if (op == "QUIT") {
      std::cout << "BYE" << std::endl;
      break;
    }
    if (op == "MUL") {
      long long a, b;
      in >> a >> b;
      t->a = static_cast<int32_t>(a);
      t->b = static_cast<int32_t>(b);
      t->eval();
      std::cout << static_cast<int32_t>(t->y_mul) << std::endl;
    } else if (op == "DIV") {
      long long n, d;
      in >> n >> d;
      t->n64 = static_cast<int64_t>(n);
      t->d64 = static_cast<int64_t>(d);
      t->eval();
      std::cout << static_cast<int64_t>(t->y_div) << std::endl;
    } else if (op == "DEQ") {
      long long a, b, c;
      in >> a >> b >> c;
      t->a = static_cast<int32_t>(a);
      t->b = static_cast<int32_t>(b);
      t->c = static_cast<int32_t>(c);
      t->eval();
      std::cout << static_cast<int32_t>(t->y_deq) << std::endl;
    } else if (op == "QUANT") {
      long long a, b;
      in >> a >> b;
      t->a = static_cast<int32_t>(a);
      t->b = static_cast<int32_t>(b);
      t->eval();
      std::cout << static_cast<int32_t>(static_cast<int8_t>(t->y_quant)) << std::endl;
    } else if (op == "RSQ") {
      unsigned long long v;
      in >> v;
      t->var_q = v;
      t->sqrt_start = 1;
      tick(t);
      t->sqrt_start = 0;
      // 32 sqrt steps plus two q16_div operations. The old combo
      // divide finished in the cycle after the loop.
      int guard = 0;
      while (!t->sqrt_done && guard < 400) {
        tick(t);
        ++guard;
      }
      if (!t->sqrt_done) {
        std::cout << "ERR sqrt" << std::endl;
        return 1;
      }
      std::cout << static_cast<int32_t>(t->y_inv) << " " << t->y_root << std::endl;
    } else {
      std::cout << "ERR op" << std::endl;
      return 1;
    }
  }
  delete t;
  return 0;
}
