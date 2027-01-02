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

static void drive_low(int rsp_ready) {
    top->rsp_ready = rsp_ready;
    top->clk = 0;
    top->eval();
}

static void rising_edge() {
    top->clk = 1;
    top->eval();
}

static void tick(int rsp_ready) {
    drive_low(rsp_ready);
    rising_edge();
}

static void trits_string(std::string* out);

static void op_lanes_string(std::string* out) {
    out->clear();
    char buf[16];
    for (int i = 0; i < MATCHED_COSIM_P; i++) {
        std::snprintf(buf, sizeof(buf), "%08x", (unsigned)(uint32_t)top->rsp_partial_op[i]);
        *out += buf;
    }
}

static int snapshots_match(const std::string& a_tr, const std::string& a_ops, int a_tag, int a_err,
                           int a_fatal, int a_first, int a_last) {
    std::string tr, ops;
    trits_string(&tr);
    op_lanes_string(&ops);
    if (top->rsp_valid == 0) return 0;
    if (tr != a_tr || ops != a_ops || (int)top->rsp_tag != a_tag || (int)top->rsp_error != a_err
        || (int)top->fatal_error != a_fatal || (int)top->rsp_first != a_first
        || (int)top->rsp_last != a_last)
        return 0;
    return 1;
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
        } else if (!strcmp(cmd, "SETREQ")) {
            unsigned w = 0, tag = 0, act = 0, first = 0, last = 0;
            sscanf(line, "SETREQ %u %u %d %u %u", &w, &tag, &act, &first, &last);
            top->req_addr = w;
            top->req_tag = tag;
            top->req_act_op = (int8_t)act;
            top->req_first = first;
            top->req_last = last;
            printf("OK\n");
        } else if (!strcmp(cmd, "REQVAL")) {
            int v = 0;
            sscanf(line, "REQVAL %d", &v);
            top->req_valid = v ? 1 : 0;
            printf("OK\n");
        } else if (!strcmp(cmd, "BEAT")) {
            int rr = 1;
            sscanf(line, "BEAT %d", &rr);
            // Settle the combinational ready path before scoring either transfer.
            drive_low(rr);
            int accepted = (top->req_valid && top->req_ready) ? 1 : 0;
            int rsp_fire = (top->rsp_valid && rr) ? 1 : 0;
            int tag = 0, err = 0, fatal = 0, first = 0, last = 0;
            std::string trhex, oplanes;
            if (rsp_fire) {
                tag = (int)top->rsp_tag;
                err = (int)top->rsp_error;
                fatal = (int)top->fatal_error;
                first = (int)top->rsp_first;
                last = (int)top->rsp_last;
                trits_string(&trhex);
                op_lanes_string(&oplanes);
            }
            rising_edge();
            if (rsp_fire) {
                printf("RSP 1 %d %d %d %s %s %d %d\n", tag, err, fatal, trhex.c_str(),
                       oplanes.c_str(), first, last);
            }
            printf("BEAT %d %d %d\n", accepted, (int)top->req_ready, rsp_fire);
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
            int guard = 0;
            while (!top->req_ready) {
                tick(1);
                if (++guard > 500000) {
                    top->req_valid = 0;
                    printf("ERR req_ready_timeout\n");
                    fflush(stdout);
                    break;
                }
            }
            if (top->req_ready) {
                top->req_valid = 0;
                tick(1);
                printf("OK\n");
            }
        } else if (!strcmp(cmd, "POLL")) {
            int mx = 32;
            sscanf(line, "POLL %d", &mx);
            int saw = 0, cyc = 0;
            for (int i = 0; i < mx; i++) {
                tick(1);
                cyc++;
                if (top->rsp_valid) {
                    saw = 1;
                    std::string trhex, oplanes;
                    trits_string(&trhex);
                    op_lanes_string(&oplanes);
                    printf("RSP 1 %d %d %d %s %s %d\n", (int)top->rsp_tag,
                           (int)top->rsp_error, (int)top->fatal_error, trhex.c_str(),
                           oplanes.c_str(), cyc);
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
        } else if (!strcmp(cmd, "SNAP")) {
            std::string trhex, oplanes;
            trits_string(&trhex);
            op_lanes_string(&oplanes);
            printf("SNAP %d %d %d %d %d %d %s %s\n", (int)top->rsp_valid, (int)top->rsp_tag,
                   (int)top->rsp_error, (int)top->fatal_error, (int)top->rsp_first,
                   (int)top->rsp_last, trhex.c_str(), oplanes.c_str());
        } else if (!strcmp(cmd, "POLLSTALL")) {
            int mx = 48, hold = 8;
            sscanf(line, "POLLSTALL %d %d", &mx, &hold);
            int saw = 0, cyc = 0;
            for (int i = 0; i < mx; i++) {
                tick(1);
                cyc++;
                if (top->rsp_valid) {
                    saw = 1;
                    std::string trhex, oplanes;
                    trits_string(&trhex);
                    op_lanes_string(&oplanes);
                    int tag = (int)top->rsp_tag;
                    int err = (int)top->rsp_error;
                    int fatal = (int)top->fatal_error;
                    int first = (int)top->rsp_first;
                    int last = (int)top->rsp_last;
                    int hold_ok = 1;
                    for (int h = 0; h < hold; h++) {
                        tick(0);
                        if (!snapshots_match(trhex, oplanes, tag, err, fatal, first, last)) {
                            hold_ok = 0;
                            break;
                        }
                    }
                    printf("RSP 1 %d %d %d %s %s %d %d %d\n", tag, err, fatal, trhex.c_str(),
                           oplanes.c_str(), cyc, first, last);
                    printf("HOLD %d\n", hold_ok);
                    tick(1);
                    break;
                }
            }
            if (!saw) printf("RSP 0 0 0 0 0 %d\n", cyc);
        } else if (!strcmp(cmd, "QUIT")) {
            break;
        }
        fflush(stdout);
    }
    delete top;
    return 0;
}
