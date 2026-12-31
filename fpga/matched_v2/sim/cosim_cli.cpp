#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include "Vmatched_cosim_top.h"
#include "verilated.h"

#ifndef MATCHED_COSIM_P
#define MATCHED_COSIM_P 8
#endif

static Vmatched_cosim_top* top = nullptr;

static void tick(int rsp_ready) {
    top->rsp_ready = rsp_ready;
    top->clk = 0;
    top->eval();
    top->clk = 1;
    top->eval();
}

static void do_reset() {
    top->rst_n = 0;
    top->req_valid = 0;
    tick(1);
    tick(1);
    top->rst_n = 1;
    tick(1);
}

static void trits_string(std::string* out) {
    char buf[40];
#if MATCHED_COSIM_P <= 16
    const int trw = 2 * MATCHED_COSIM_P;
    uint32_t mask = (trw == 32) ? 0xffffffffu : ((1u << trw) - 1u);
    uint32_t v = top->rsp_trits & mask;
    std::snprintf(buf, sizeof(buf), "%x", v);
#elif MATCHED_COSIM_P == 32
    std::snprintf(buf, sizeof(buf), "%016llx",
                  (unsigned long long)(top->rsp_trits & 0xffffffffffffffffULL));
#else
    uint64_t lo = ((uint64_t)top->rsp_trits[1] << 32) | (uint64_t)top->rsp_trits[0];
    uint64_t hi = ((uint64_t)top->rsp_trits[3] << 32) | (uint64_t)top->rsp_trits[2];
    std::snprintf(buf, sizeof(buf), "%016llx%016llx",
                  (unsigned long long)hi, (unsigned long long)lo);
#endif
    *out = buf;
}

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    top = new Vmatched_cosim_top;
    char line[512];
    while (fgets(line, sizeof(line), stdin)) {
        char cmd[32];
        if (sscanf(line, "%31s", cmd) != 1) continue;
        if (!strcmp(cmd, "RESET")) {
            do_reset();
            printf("OK\n");
        } else if (!strcmp(cmd, "TICK")) {
            int rr = 1;
            sscanf(line, "TICK %d", &rr);
            tick(rr);
            printf("OK\n");
        } else if (!strcmp(cmd, "REQ")) {
            unsigned w = 0, tag = 0, act = 0, first = 0, last = 0;
            sscanf(line, "REQ %u %u %d %u %u", &w, &tag, &act, &first, &last);
            top->req_addr = w;
            top->req_tag = tag;
            top->req_act_op = (int8_t)act;
            top->req_first = first;
            top->req_last = last;
            top->req_valid = 1;
            tick(1);
            while (!top->req_ready) tick(1);
            top->req_valid = 0;
            tick(1);
            printf("OK\n");
        } else if (!strcmp(cmd, "POLL")) {
            int mx = 32;
            sscanf(line, "POLL %d", &mx);
            int saw = 0, cyc = 0;
            for (int i = 0; i < mx; i++) {
                tick(1);
                cyc++;
                if (top->rsp_valid) {
                    saw = 1;
                    uint32_t op0 = top->rsp_partial_op[0];
                    std::string trhex;
                    trits_string(&trhex);
                    printf("RSP 1 %d %d %d %s %u %d\n", (int)top->rsp_tag,
                           (int)top->rsp_error, (int)top->fatal_error, trhex.c_str(),
                           op0, cyc);
                    break;
                }
            }
            if (!saw) printf("RSP 0 0 0 0 0 %d\n", cyc);
        } else if (!strcmp(cmd, "LAT")) {
            unsigned w = 0;
            sscanf(line, "LAT %u", &w);
            do_reset();
            top->req_addr = w;
            top->req_tag = 1;
            top->req_act_op = 3;
            top->req_first = (w == 0);
            top->req_last = 0;
            top->req_valid = 1;
            tick(1);
            while (!top->req_ready) tick(1);
            top->req_valid = 0;
            int cyc = 0;
            for (;;) {
                tick(1);
                cyc++;
                if (top->rsp_valid) {
                    printf("LAT %d\n", cyc);
                    break;
                }
                if (cyc > 64) {
                    printf("LAT -1\n");
                    break;
                }
            }
        } else if (!strcmp(cmd, "PEEK")) {
            printf("STATE %d %d %d %d\n", top->req_ready, top->rsp_valid,
                   top->rsp_error, top->fatal_error);
        } else if (!strcmp(cmd, "QUIT")) {
            break;
        }
        fflush(stdout);
    }
    delete top;
    return 0;
}