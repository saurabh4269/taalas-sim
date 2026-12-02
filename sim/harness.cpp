// Cycle driver for one emitted ankhdjet_grid_* top.
//
// Protocol on stdin/stdout, one line each, flushed:
//   PING                         -> PONG
//   LOAD <hex of N bytes>        -> OK <cycles> <M> <signed decimal>...
//   QUIT                         -> BYE
//
// The load sequence matches rtl/grid/sim/tb_grid.sv: N writes while the
// controller is idle, one idle cycle with act_wr low, a one-cycle start
// pulse, then the result stream (low byte, high byte, ascending column).
// After done is observed, one extra clock returns the FSM to S_IDLE.
// Writes are ignored in every other state, and the activation memory is
// not cleared by reset, so every run rewrites all N bytes.
//
// Verilator 5.020 (this VM) and 5.044 (the box) both accept the classic
// Verilated::commandArgs + new Vlayer_dut constructor when --timing is off.

#include "Vlayer_dut.h"
#include "verilated.h"

#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

namespace {

int hex_nibble(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

void tick(Vlayer_dut* top) {
    top->clk = 0;
    top->eval();
    top->clk = 1;
    top->eval();
}

}  // namespace

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    if (argc < 3) {
        std::cerr << "usage: layer_sim <N> <M>\n";
        return 2;
    }
    const int n_act = std::atoi(argv[1]);
    const int n_col = std::atoi(argv[2]);
    if (n_act <= 0 || n_col <= 0) {
        std::cerr << "N and M must be positive\n";
        return 2;
    }

    Vlayer_dut* top = new Vlayer_dut;
    top->clk = 0;
    top->rst_n = 0;
    top->ui = 0;
    top->act_wr = 0;
    top->start = 0;
    for (int i = 0; i < 4; ++i) tick(top);
    top->rst_n = 1;
    tick(top);
    tick(top);

    std::string line;
    while (std::getline(std::cin, line)) {
        if (!line.empty() && line.back() == '\r') line.pop_back();
        if (line == "PING") {
            std::cout << "PONG" << std::endl;
            continue;
        }
        if (line == "QUIT") {
            std::cout << "BYE" << std::endl;
            break;
        }
        if (line.rfind("LOAD ", 0) != 0) {
            std::cout << "ERR unknown command" << std::endl;
            return 1;
        }
        const std::string hex = line.substr(5);
        if (static_cast<int>(hex.size()) != n_act * 2) {
            std::cout << "ERR length " << hex.size() << " want " << (n_act * 2) << std::endl;
            return 1;
        }
        std::vector<uint8_t> acts(n_act);
        for (int i = 0; i < n_act; ++i) {
            const int hi = hex_nibble(hex[2 * i]);
            const int lo = hex_nibble(hex[2 * i + 1]);
            if (hi < 0 || lo < 0) {
                std::cout << "ERR hex" << std::endl;
                return 1;
            }
            acts[i] = static_cast<uint8_t>((hi << 4) | lo);
        }

        for (int i = 0; i < n_act; ++i) {
            top->ui = acts[i];
            top->act_wr = 1;
            top->start = 0;
            tick(top);
        }
        top->act_wr = 0;
        top->start = 0;
        tick(top);
        top->start = 1;
        tick(top);
        top->start = 0;

        const int guard = n_act * 200 + 10000;
        std::vector<uint8_t> rx(static_cast<size_t>(2 * n_col));
        int got = 0;
        int cycles = 0;
        while (got < 2 * n_col && cycles < guard) {
            tick(top);
            ++cycles;
            if (top->result_valid) rx[got++] = static_cast<uint8_t>(top->result);
        }
        while (!top->done && cycles < guard) {
            tick(top);
            ++cycles;
        }
        if (got != 2 * n_col || !top->done) {
            std::cout << "ERR short " << got << " done " << int(top->done)
                      << " cycles " << cycles << std::endl;
            return 1;
        }
        // S_DONE lasts one cycle. The next posedge is S_IDLE, which is
        // the only state that accepts act_wr.
        tick(top);

        std::ostringstream out;
        out << "OK " << cycles << " " << n_col;
        for (int c = 0; c < n_col; ++c) {
            const uint16_t bits = static_cast<uint16_t>(rx[2 * c])
                | (static_cast<uint16_t>(rx[2 * c + 1]) << 8);
            out << " " << static_cast<int>(static_cast<int16_t>(bits));
        }
        std::cout << out.str() << std::endl;
    }

    delete top;
    return 0;
}
