// UART protocol v2 chip harness — response bytes from the simulated uart_tx pin.
//   V2 <hex request bytes>
//   QUIT
#include "Vprotocol_v2_chip_tb.h"
#include "Vprotocol_v2_chip_tb___024root.h"
#include "verilated.h"

#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

namespace {

constexpr int kClks = 4;
constexpr int kHlf = kClks / 2;
constexpr uint64_t kLimit = 120'000'000ull;

void tick(Vprotocol_v2_chip_tb* t) {
    t->clk = 0;
    t->eval();
    t->clk = 1;
    t->eval();
}

void reset_dut(Vprotocol_v2_chip_tb* t) {
    t->clk = 0;
    t->rst_n = 0;
    t->uart_rx = 1;
    for (int i = 0; i < 16; ++i) tick(t);
    t->rst_n = 1;
    for (int i = 0; i < 8; ++i) tick(t);
}

int hex_nibble(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

std::vector<uint8_t> parse_hex(const std::string& hex) {
    if (hex.size() % 2) return {};
    std::vector<uint8_t> out(hex.size() / 2);
    for (size_t i = 0; i < out.size(); ++i) {
        const int hi = hex_nibble(hex[2 * i]);
        const int lo = hex_nibble(hex[2 * i + 1]);
        if (hi < 0 || lo < 0) return {};
        out[i] = static_cast<uint8_t>((hi << 4) | lo);
    }
    return out;
}

void push_rx_byte(std::vector<uint8_t>& rsp, bool& in_frame, size_t& frame_start, uint8_t b) {
    if (!in_frame) {
        if (b != 0x5A) return;
        in_frame = true;
        frame_start = rsp.size();
        rsp.push_back(b);
        return;
    }
    rsp.push_back(b);
}

bool frame_complete(const std::vector<uint8_t>& rsp, size_t frame_start) {
    if (rsp.size() - frame_start < 11) return false;
    const size_t base = frame_start;
    const uint16_t plen = static_cast<uint16_t>(rsp[base + 7]) |
                          (static_cast<uint16_t>(rsp[base + 8]) << 8);
    const size_t flen = 11u + static_cast<size_t>(plen) + 4u;
    return rsp.size() - frame_start >= flen;
}

uint8_t frame_type(const std::vector<uint8_t>& rsp, size_t frame_start) {
    return rsp[frame_start + 2];
}

struct UartRx {
    int st = 0;  // 0 idle 1 start 2 data 3 stop
    int cnt = 0;
    int bit = 0;
    uint8_t sh = 0;
    size_t n_rx = 0;

    void sample(bool tx, std::vector<uint8_t>& rsp, bool& in_frame, size_t& frame_start) {
        switch (st) {
            case 0:
                if (!tx) {
                    st = 1;
                    cnt = 0;
                }
                break;
            case 1:
                if (cnt == kHlf - 1) {
                    cnt = 0;
                    bit = 0;
                    sh = 0;
                    st = tx ? 0 : 2;
                } else
                    ++cnt;
                break;
            case 2:
                if (cnt == kClks - 1) {
                    cnt = 0;
                    if (tx)
                        sh |= static_cast<uint8_t>(1u << bit);
                    if (bit == 7)
                        st = 3;
                    else
                        ++bit;
                } else
                    ++cnt;
                break;
            default:
                if (cnt == kClks - 1) {
                    cnt = 0;
                    st = 0;
                    ++n_rx;
                    push_rx_byte(rsp, in_frame, frame_start, sh);
                } else
                    ++cnt;
                break;
        }
    }
};

struct ExchangeCtx {
    std::vector<uint8_t> rsp;
    bool in_frame = false;
    size_t frame_start = 0;
    size_t term_frames = 0;
    size_t tap_r = 0;
    UartRx uart;
};

void on_frame(ExchangeCtx* ctx) {
    if (!ctx->in_frame || !frame_complete(ctx->rsp, ctx->frame_start)) return;
    const uint8_t rec_type = frame_type(ctx->rsp, ctx->frame_start);
    ctx->in_frame = false;
    if (rec_type == 4 || rec_type == 5 || rec_type == 6) ++ctx->term_frames;
}

void drain_tap(ExchangeCtx* ctx, Vprotocol_v2_chip_tb* t) {
    auto* r = t->rootp;
    const size_t n = static_cast<size_t>(t->sim_tap_count);
    while (ctx->tap_r < n) {
        const uint8_t b =
            r->protocol_v2_chip_tb__DOT__u_proto__DOT__u_phy__DOT__sim_tap_mem[ctx->tap_r++];
        push_rx_byte(ctx->rsp, ctx->in_frame, ctx->frame_start, b);
        on_frame(ctx);
    }
}

void tick_rx(ExchangeCtx* ctx, Vprotocol_v2_chip_tb* t) {
    tick(t);
    ctx->uart.sample(t->uart_tx != 0, ctx->rsp, ctx->in_frame, ctx->frame_start);
    on_frame(ctx);
}

void send_byte(Vprotocol_v2_chip_tb* t, uint8_t b, ExchangeCtx* ctx) {
    t->uart_rx = 0;
    for (int i = 0; i < kClks; ++i) tick_rx(ctx, t);
    for (int bit = 0; bit < 8; ++bit) {
        t->uart_rx = (b >> bit) & 1;
        for (int i = 0; i < kClks; ++i) tick_rx(ctx, t);
    }
    t->uart_rx = 1;
    for (int i = 0; i < kClks; ++i) tick_rx(ctx, t);
    for (int i = 0; i < 4; ++i) tick_rx(ctx, t);
}

std::vector<uint8_t> uart_exchange(Vprotocol_v2_chip_tb* t, const std::vector<uint8_t>& req) {
    ExchangeCtx ctx;
    ctx.tap_r = static_cast<size_t>(t->sim_tap_count);
    uint64_t cycles = 0;

    for (uint8_t b : req) send_byte(t, b, &ctx);

    const bool tap_only = std::getenv("PV2_TAP_ONLY") != nullptr;
    while (cycles < kLimit && ctx.term_frames == 0) {
        if (tap_only) {
            tick(t);
            drain_tap(&ctx, t);
        } else
            tick_rx(&ctx, t);
        ++cycles;
    }
    return ctx.rsp;
}

void print_hex(const std::vector<uint8_t>& v) {
    for (size_t i = 0; i < v.size(); ++i) {
        if (i) std::cout << ' ';
        std::cout << std::hex;
        const int x = v[i];
        if (x < 16) std::cout << '0';
        std::cout << x;
    }
    std::cout << std::dec << std::endl;
}

}  // namespace

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Vprotocol_v2_chip_tb* top = new Vprotocol_v2_chip_tb;
    reset_dut(top);

    std::string line;
    while (std::getline(std::cin, line)) {
        if (line.empty()) continue;
        std::istringstream iss(line);
        std::string cmd;
        iss >> cmd;
        if (cmd == "QUIT") {
            std::cout << "BYE" << std::endl;
            break;
        }
        if (cmd == "RESET") {
            reset_dut(top);
            std::cout << "OK RESET" << std::endl;
            continue;
        }
        if (cmd == "V2") {
            std::string hex;
            iss >> hex;
            const auto req = parse_hex(hex);
            if (req.empty()) {
                std::cerr << "bad hex" << std::endl;
                return 1;
            }
            const auto rsp = uart_exchange(top, req);
            std::cout << "RSP " << rsp.size() << std::endl;
            print_hex(rsp);
            continue;
        }
        std::cerr << "unknown " << cmd << std::endl;
        return 1;
    }
    delete top;
    return 0;
}