// Slow-host driver for the digital tile controller (STORE_ACTS=0).
// One act byte covers a row pair (low nibble = even row). The host waits
// long enough that the byte is consumed in S_WAIT_ACT, then the next byte
// is sent. Each of the column-group passes gets the same 32 bytes.
//
//   LOAD <hex of 32 bytes>  -> OK <cycles> <M> <signed decimal>...
//   QUIT                    -> BYE
#include "Vlayer_dut.h"
#include "verilated.h"

#include <cstdint>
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
    const int n_pairs = 32;
    const int n_passes = 8;
    const int n_col = 32;
    const int gap = 200;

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
        if (line == "QUIT") {
            std::cout << "BYE" << std::endl;
            break;
        }
        if (line.rfind("LOAD ", 0) != 0) {
            std::cout << "ERR unknown" << std::endl;
            return 1;
        }
        const std::string hex = line.substr(5);
        if (static_cast<int>(hex.size()) != n_pairs * 2) {
            std::cout << "ERR length" << std::endl;
            return 1;
        }
        std::vector<uint8_t> acts(n_pairs);
        for (int i = 0; i < n_pairs; ++i) {
            const int hi = hex_nibble(hex[2 * i]);
            const int lo = hex_nibble(hex[2 * i + 1]);
            if (hi < 0 || lo < 0) {
                std::cout << "ERR hex" << std::endl;
                return 1;
            }
            acts[i] = static_cast<uint8_t>((hi << 4) | lo);
        }

        top->start = 1;
        tick(top);
        top->start = 0;
        tick(top);

        std::vector<uint8_t> rx(static_cast<size_t>(2 * n_col));
        int got = 0;
        int cycles = 0;
        int saw_done = 0;
        const int guard = n_passes * n_pairs * gap + 20000;
        auto take = [&]() {
            if (top->result_valid && got < 2 * n_col)
                rx[got++] = static_cast<uint8_t>(top->result);
            if (top->done) saw_done = 1;
        };
        for (int pass = 0; pass < n_passes && !saw_done; ++pass) {
            for (int pair = 0; pair < n_pairs && !saw_done; ++pair) {
                top->ui = acts[pair];
                top->act_wr = 1;
                tick(top);
                ++cycles;
                take();
                top->act_wr = 0;
                for (int w = 0; w < gap && !saw_done; ++w) {
                    tick(top);
                    ++cycles;
                    take();
                }
            }
        }
        while (!saw_done && cycles < guard) {
            tick(top);
            ++cycles;
            take();
        }
        if (got != 2 * n_col || !saw_done) {
            std::cout << "ERR short " << got << " done " << saw_done
                      << " cycles " << cycles << std::endl;
            return 1;
        }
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
