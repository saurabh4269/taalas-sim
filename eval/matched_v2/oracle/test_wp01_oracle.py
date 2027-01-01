#!/usr/bin/env python3
"""WP01 acceptance tests for the independent matched_v2 oracle."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.oracle.accumulate import (  # noqa: E402
    SIGNED_A8_PROBE,
    projection_op_int32,
    projection_via_transactions,
)
from eval.matched_v2.oracle.checkpoint import load_pr16_b1_q, load_t16_b0_q  # noqa: E402
from eval.matched_v2.oracle.codec import pack_lanes, trits_from_word  # noqa: E402
from eval.matched_v2.oracle.digests import (  # noqa: E402
    canonical_logical_trits_sha256,
    historical_logical_trits_hextext_sha256,
)
from eval.matched_v2.oracle.manifest import (  # noqa: E402
    HISTORICAL_PR16_HEXTEXT_SHA256,
    HISTORICAL_T16_HEXTEXT_SHA256,
    build_layout_report,
)
from eval.matched_v2.oracle.scoreboard import DutResponse, Scoreboard  # noqa: E402
from eval.matched_v2.oracle.streams import (  # noqa: E402
    WIDTHS_PRIMARY,
    compare_layouts,
    pack_linear_words,
    pack_op_words,
)
from eval.matched_v2.oracle.transactions import iter_op_transactions  # noqa: E402


def _ckpt() -> Path:
    p = ROOT / "model" / "checkpoint"
    if not p.is_dir():
        raise SystemExit("skip: model/checkpoint missing")
    return p


def test_encoding_example() -> None:
    assert pack_lanes([0, 1, 2, 0]) == 0x24


def test_historical_digests_reproduced() -> None:
    ckpt = _ckpt()
    t16 = load_t16_b0_q(ckpt)
    from eval.matched_v2.oracle.checkpoint import linear_code_stream

    codes = linear_code_stream(t16)
    assert historical_logical_trits_hextext_sha256(codes) == HISTORICAL_T16_HEXTEXT_SHA256
    pr16 = load_pr16_b1_q(ckpt)
    pcodes = linear_code_stream(pr16)
    assert historical_logical_trits_hextext_sha256(pcodes) == HISTORICAL_PR16_HEXTEXT_SHA256
    assert canonical_logical_trits_sha256(codes) != HISTORICAL_T16_HEXTEXT_SHA256


def test_t16_p8_word1_layout_verdict() -> None:
    ckpt = _ckpt()
    t16 = load_t16_b0_q(ckpt)
    from eval.matched_v2.oracle.checkpoint import linear_code_stream

    linear = pack_linear_words(linear_code_stream(t16), 8)
    op = pack_op_words(t16, 8)
    assert linear[1] == 0x2865
    assert op[1] == 0x8596
    cc = compare_layouts(t16, 8)
    assert cc["n_words"] == 2048
    assert cc["differing_count"] == 2045


def test_exhaustive_word_compare_all_widths() -> None:
    ckpt = _ckpt()
    expected_same = {
        ("T16", 8): 3,
        ("T16", 16): 2,
        ("T16", 32): 2,
        ("T16", 64): 2,
        ("PR16", 8): 6,
        ("PR16", 16): 2,
        ("PR16", 32): 2,
        ("PR16", 64): 2,
    }
    loaders = (("T16", load_t16_b0_q), ("PR16", load_pr16_b1_q))
    for label, loader in loaders:
        pw = loader(ckpt)
        for p in WIDTHS_PRIMARY:
            cc = compare_layouts(pw, p)
            same = cc["n_words"] - cc["differing_count"]
            assert same == expected_same[(label, p)], f"{label} P{p}: {same} same words"


def test_signed_activations_projection() -> None:
    ckpt = _ckpt()
    t16 = load_t16_b0_q(ckpt)
    acts = {a: [a] * 128 for a in SIGNED_A8_PROBE}
    for p in (8, 16):
        for activation in acts.values():
            ref = projection_op_int32(t16, activation, p)
            via_tx = projection_via_transactions(t16, activation, p)
            assert ref == via_tx


def test_op_transaction_first_last_flags() -> None:
    ckpt = _ckpt()
    t16 = load_t16_b0_q(ckpt)
    txs = list(iter_op_transactions(t16, 16))
    assert txs[0].first and not txs[0].last
    assert txs[-1].last and not txs[-1].first
    assert len(txs) == 1024


def test_scoreboard_op_stream() -> None:
    ckpt = _ckpt()
    t16 = load_t16_b0_q(ckpt)
    sb = Scoreboard(p=8)
    txs = list(iter_op_transactions(t16, 8))[:32]
    sb.expect_stream(txs)
    for tx in txs:
        act = (tx.input_index - 64,)
        sb.accept_request(tx, act)
        sb.observe_response(
            DutResponse(tag=tx.tag, trit_word=tx.trit_word, activation=act)
        )
    assert sb.ok


def test_scoreboard_pipelined_order() -> None:
    a, b, c = list(iter_op_transactions(load_t16_b0_q(_ckpt()), 8))[:3]
    sb = Scoreboard(p=8)
    sb.expect_stream([a, b, c])
    sb.accept_request(a, (-128,))
    sb.accept_request(b, (127,))
    first = DutResponse(a.tag, a.trit_word, (-128,))
    sb.observe_response(first, advance=False)
    assert not sb.group_acc and sb.expected_activation == (-128,)
    sb.observe_response(first)
    sb.accept_request(c, (0,))
    sb.observe_response(DutResponse(b.tag, b.trit_word, (127,)))
    sb.observe_response(DutResponse(c.tag, c.trit_word, (0,)))
    assert sb.ok


def test_scoreboard_rejects_out_of_order_and_unsolicited_beats() -> None:
    a, b = list(iter_op_transactions(load_t16_b0_q(_ckpt()), 8))[:2]
    sb = Scoreboard(p=8)
    sb.expect_stream([a, b])
    sb.accept_request(b, (2,))
    assert sb.mismatches[-1].kind == "ordering"
    sb.observe_response(DutResponse(a.tag, a.trit_word, (1,)))
    assert sb.mismatches[-1].kind == "unexpected_rsp"

    sb = Scoreboard(p=8)
    sb.expect_stream([a, b])
    sb.accept_request(a, (1,))
    sb.accept_request(b, (2,))
    assert not sb.mismatches
    sb.observe_response(DutResponse(b.tag, b.trit_word, (2,)))
    assert {"tag", "payload", "activation"} <= {m.kind for m in sb.mismatches}
    sb.after_reset(response_seen=False)
    assert not sb.ok and sb.expected_activation is None


def test_scoreboard_rejects_duplicate_and_missing_beats() -> None:
    a, b = list(iter_op_transactions(load_t16_b0_q(_ckpt()), 8))[:2]
    sb = Scoreboard(p=8)
    sb.expect_stream([a, b])
    sb.accept_request(a, (1,))
    sb.accept_request(a, (1,))
    assert sb.mismatches[-1].kind == "ordering"
    rsp = DutResponse(a.tag, a.trit_word, (1,))
    sb.observe_response(rsp)
    sb.observe_response(rsp)
    assert sb.mismatches[-1].kind == "unexpected_rsp"
    assert not sb.drain_complete()
    assert sb.mismatches[-1].kind == "drain"


def test_production_packer_crosscheck_only() -> None:
    """Production emitters must match linear layout (not OP); used only as external witness."""
    from fpga.p_storage.layout import coeff_stream_linear, pack_words

    ckpt = _ckpt()
    t16 = load_t16_b0_q(ckpt)
    from eval.matched_v2.oracle.checkpoint import linear_code_stream

    prod_codes = coeff_stream_linear(linear_code_stream(t16))
    for p in WIDTHS_PRIMARY:
        prod_words = pack_words(prod_codes, p)
        oracle_linear = pack_linear_words(linear_code_stream(t16), p)
        assert prod_words == oracle_linear


def test_mutation_wrong_layout() -> None:
    ckpt = _ckpt()
    t16 = load_t16_b0_q(ckpt)
    # Word zero coincides in both layouts. Word one distinguishes them.
    tx = list(iter_op_transactions(t16, 8))[1]
    from eval.matched_v2.oracle.checkpoint import linear_code_stream

    wrong_word = pack_linear_words(linear_code_stream(t16), 8)[tx.word_addr]
    sb = Scoreboard(p=8)
    sb.expect_stream([tx])
    sb.accept_request(tx, (1,))
    sb.observe_response(DutResponse(tag=tx.tag, trit_word=wrong_word, activation=(1,)))
    assert any(m.kind == "payload" for m in sb.mismatches)
    assert not sb.ok


def test_mutation_lane_reversal() -> None:
    ckpt = _ckpt()
    t16 = load_t16_b0_q(ckpt)
    tx = next(iter_op_transactions(t16, 8))
    w = tx.trit_word
    rev = 0
    for k in range(8):
        lane = (w >> (2 * k)) & 3
        rev |= lane << (2 * (7 - k))
    sb = Scoreboard(p=8)
    sb.expect_stream([tx])
    sb.accept_request(tx, (2,))
    sb.observe_response(DutResponse(tag=tx.tag, trit_word=rev, activation=(2,)))
    assert any(m.kind == "payload" for m in sb.mismatches)
    assert not sb.ok


def test_mutation_truncated_address() -> None:
    ckpt = _ckpt()
    t16 = load_t16_b0_q(ckpt)
    txs = list(iter_op_transactions(t16, 8))[:4]
    sb = Scoreboard(p=8)
    sb.expect_stream(txs)
    tx = txs[2]
    sb.accept_request(txs[0], (1,))
    sb.observe_response(
        DutResponse(tag=txs[0].tag, trit_word=txs[0].trit_word, activation=(1,))
    )
    sb.accept_request(tx, (3,))
    sb.observe_response(DutResponse(tag=tx.tag, trit_word=tx.trit_word, activation=(3,)))
    assert any(m.kind == "ordering" for m in sb.mismatches)
    assert not sb.ok


def test_mutation_one_cycle_displacement() -> None:
    ckpt = _ckpt()
    t16 = load_t16_b0_q(ckpt)
    txs = list(iter_op_transactions(t16, 8))[:2]
    sb = Scoreboard(p=8)
    sb.expect_stream(txs)
    sb.observe_response(
        DutResponse(tag=txs[0].tag, trit_word=txs[0].trit_word, activation=(5,))
    )
    assert any(m.kind == "unexpected_rsp" for m in sb.mismatches)
    assert not sb.ok


def test_mutation_stall_hold() -> None:
    ckpt = _ckpt()
    t16 = load_t16_b0_q(ckpt)
    tx = next(iter_op_transactions(t16, 8))
    sb = Scoreboard(p=8)
    sb.expect_stream([tx])
    sb.accept_request(tx, (4,))
    sb.observe_response(
        DutResponse(tag=tx.tag, trit_word=tx.trit_word, activation=(4,), stalled_hold_violation=True)
    )
    assert any(m.kind == "stall" for m in sb.mismatches)
    assert not sb.ok


def test_mutation_reset_stale_response() -> None:
    sb = Scoreboard(p=8)
    sb.after_reset(response_seen=True)
    assert not sb.ok


def test_mutation_illegal_coefficient_fatal() -> None:
    try:
        trits_from_word(0xFFFF, 8)
    except Exception:
        pass
    else:
        raise AssertionError("expected illegal coefficient")


def test_manifest_matches_layout() -> None:
    ckpt = _ckpt()
    report = build_layout_report(ckpt)
    fixture_path = ROOT / "results" / "matched_v2" / "oracle" / "fixture_t16_p8_layout.json"
    if fixture_path.is_file():
        fx = json.loads(fixture_path.read_text())
        assert fx["differing_count"] == report["layout_compare"]["T16"]["P8"]["differing_count"]
        w1 = report["layout_compare"]["T16"]["P8"]["word1_hex"]
        assert w1["linear"] == "2865"
        assert w1["op"] == "8596"


def run_all() -> None:
    tests = [v for k, v in sorted(globals().items()) if k.startswith("test_")]
    failed = 0
    for fn in tests:
        try:
            fn()
            print(f"ok {fn.__name__}")
        except SystemExit:
            print("skip remaining (no checkpoint)")
            return
        except Exception as exc:
            failed += 1
            print(f"FAIL {fn.__name__}: {exc}")
    if failed:
        raise SystemExit(f"{failed} test(s) failed")


if __name__ == "__main__":
    run_all()