// Drives chip_top_fpga.
//   AXI <n_new> <hex tokens>   -> OK <cycles> <nvec> then one line of 32 logits
//   UART <n_new> <hex tokens>  -> same, through the UART pins (CLKS_PER_BIT=4)
//   QUIT                       -> BYE
#include "Vchip_top_fpga.h"
#include "verilated.h"

#include <cstdint>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

namespace {

constexpr int kClks = 4;
constexpr uint64_t kLimit = 1200000000ull;

void tick(Vchip_top_fpga* t) {
    t->clk = 0;
    t->eval();
    t->clk = 1;
    t->eval();
}

void reset(Vchip_top_fpga* t, int sel) {
    t->clk = 0;
    t->rst_n = 0;
    t->uart_sel = sel;
    t->uart_rx = 1;
    t->s_axis_tvalid = 0;
    t->s_axis_tlast = 0;
    t->s_axis_tdata = 0;
    t->n_new = 0;
    t->m_axis_tready = 1;
    for (int i = 0; i < 8; ++i) tick(t);
    t->rst_n = 1;
    tick(t);
    tick(t);
}

int hex_nibble(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

void status(Vchip_top_fpga* t) {
    std::cerr << "ph " << int(t->dbg_ph)
              << " stage " << int(t->dbg_stage)
              << " pos " << int(t->dbg_pos)
              << " cyc " << uint32_t(t->dbg_cyc) << std::endl;
}

void send_byte(Vchip_top_fpga* t, uint8_t b) {
    t->uart_rx = 0;
    for (int i = 0; i < kClks; ++i) tick(t);
    for (int bit = 0; bit < 8; ++bit) {
        t->uart_rx = (b >> bit) & 1;
        for (int i = 0; i < kClks; ++i) tick(t);
    }
    t->uart_rx = 1;
    for (int i = 0; i < kClks; ++i) tick(t);
    for (int i = 0; i < 4; ++i) tick(t);
}

bool take_byte(Vchip_top_fpga* t, uint64_t& cycles, uint8_t& out) {
    int st = 0;
    int cnt = 0;
    int bit = 0;
    uint8_t sh = 0;
    const uint64_t start = cycles;
    while (cycles - start < 8000000 && cycles < kLimit) {
        tick(t);
        ++cycles;
        if ((cycles & 0xFFFFF) == 0) status(t);
        const int rx = t->uart_tx;
        if (st == 0) {
            if (!rx) { st = 1; cnt = 0; }
        } else if (st == 1) {
            if (cnt == kClks / 2 - 1) {
                cnt = 0;
                bit = 0;
                st = rx ? 0 : 2;
            } else ++cnt;
        } else if (st == 2) {
            if (cnt == kClks - 1) {
                cnt = 0;
                sh = static_cast<uint8_t>((sh >> 1) | (rx ? 0x80 : 0));
                if (bit == 7) st = 3;
                else ++bit;
            } else ++cnt;
        } else {
            if (cnt == kClks - 1) {
                out = sh;
                return true;
            }
            ++cnt;
        }
    }
    return false;
}

std::vector<uint8_t> parse_hex(const std::string& hex) {
    if (hex.size() % 2) return {};
    std::vector<uint8_t> tok(hex.size() / 2);
    for (size_t i = 0; i < tok.size(); ++i) {
        const int hi = hex_nibble(hex[2 * i]);
        const int lo = hex_nibble(hex[2 * i + 1]);
        if (hi < 0 || lo < 0) return {};
        tok[i] = static_cast<uint8_t>((hi << 4) | lo);
    }
    return tok;
}

void print_vecs(uint64_t cycles, const std::vector<std::vector<int32_t>>& vecs) {
    std::cout << "OK " << cycles << " " << vecs.size() << std::endl;
    for (const auto& v : vecs) {
        for (size_t i = 0; i < v.size(); ++i)
            std::cout << (i ? " " : "") << v[i];
        std::cout << std::endl;
    }
}

}  // namespace

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Vchip_top_fpga* t = new Vchip_top_fpga;
    reset(t, 0);
    bool uart_session = false;

    std::string line;
    while (std::getline(std::cin, line)) {
        if (!line.empty() && line.back() == '\r') line.pop_back();
        if (line == "QUIT") {
            std::cout << "BYE" << std::endl;
            break;
        }
        std::istringstream in(line);
        std::string op, hex;
        int n_new = 0;
        in >> op >> n_new >> hex;
        if ((op != "AXI" && op != "UART") || hex.empty()) {
            std::cout << "ERR cmd" << std::endl;
            return 1;
        }
        const std::vector<uint8_t> toks = parse_hex(hex);
        if (toks.empty()) {
            std::cout << "ERR hex" << std::endl;
            return 1;
        }
        const int nvec = static_cast<int>(toks.size()) + n_new;
        if (op == "AXI") {
            uart_session = false;
            reset(t, 0);
            t->n_new = n_new;
            t->m_axis_tready = 1;
            for (size_t i = 0; i < toks.size(); ++i) {
                int guard = 0;
                while (!t->s_axis_tready && guard < 1000) {
                    tick(t);
                    ++guard;
                }
                if (!t->s_axis_tready) {
                    std::cout << "ERR not ready" << std::endl;
                    status(t);
                    return 1;
                }
                t->s_axis_tdata = toks[i];
                t->s_axis_tlast = (i + 1 == toks.size());
                t->s_axis_tvalid = 1;
                tick(t);
                t->s_axis_tvalid = 0;
            }
            std::vector<std::vector<int32_t>> vecs;
            std::vector<int32_t> cur;
            uint64_t cycles = 0;
            while (static_cast<int>(vecs.size()) < nvec && cycles < kLimit) {
                tick(t);
                ++cycles;
                if ((cycles & 0xFFFFF) == 0) status(t);
                if (t->m_axis_tvalid) {
                    cur.push_back(static_cast<int32_t>(t->m_axis_tdata));
                    if (cur.size() == 32) {
                        vecs.push_back(cur);
                        cur.clear();
                    }
                }
            }
            while (!t->done && cycles < kLimit) {
                tick(t);
                ++cycles;
            }
            if (static_cast<int>(vecs.size()) != nvec || !cur.empty() || !t->done) {
                std::cout << "ERR short " << vecs.size() << " done " << int(t->done)
                          << " cycles " << cycles << std::endl;
                status(t);
                return 1;
            }
            print_vecs(cycles, vecs);
        } else {
            if (!uart_session) {
                reset(t, 1);
                uart_session = true;
            } else {
                t->uart_sel = 1;
                t->uart_rx = 1;
                t->m_axis_tready = 0;
                for (int i = 0; i < kClks * 24; ++i) tick(t);
            }
            uint64_t cycles = 0;
            send_byte(t, 0xA5);
            send_byte(t, static_cast<uint8_t>(n_new));
            send_byte(t, static_cast<uint8_t>(toks.size()));
            for (uint8_t b : toks) send_byte(t, b);
            std::vector<uint8_t> raw;
            const int need = nvec * 32 * 4;
            raw.reserve(need);
            while (static_cast<int>(raw.size()) < need && cycles < kLimit) {
                uint8_t b = 0;
                if (!take_byte(t, cycles, b)) break;
                raw.push_back(b);
            }
            if (static_cast<int>(raw.size()) != need) {
                std::cout << "ERR uart " << raw.size() << " cycles " << cycles << std::endl;
                status(t);
                return 1;
            }
            std::vector<std::vector<int32_t>> vecs;
            for (int v = 0; v < nvec; ++v) {
                std::vector<int32_t> cur;
                for (int j = 0; j < 32; ++j) {
                    const int o = (v * 32 + j) * 4;
                    uint32_t bits = raw[o] | (uint32_t(raw[o + 1]) << 8)
                        | (uint32_t(raw[o + 2]) << 16) | (uint32_t(raw[o + 3]) << 24);
                    cur.push_back(static_cast<int32_t>(bits));
                }
                vecs.push_back(cur);
            }
            print_vecs(cycles, vecs);
        }
    }
    delete t;
    return 0;
}
