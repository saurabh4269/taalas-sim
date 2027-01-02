#!/usr/bin/env python3
"""Reviewer-grade EXT2 verification (FASM, WP01 oracle, scoreboard, timing)."""

from __future__ import annotations

import json
import sys
import time
from pathlib import Path
from typing import Any

from fpga.box_queue.route_log import analyze_nextpnr_log
from fpga.matched_v2.reuse.content_patch import patch_file
from fpga.matched_v2.reuse.decode_words import (
    decode_op_words_from_routed,
    load_words_hex,
    verify_words_against_hex,
)
from fpga.matched_v2.reuse.eligibility import is_content_parameter
from fpga.matched_v2.reuse.fasm_mechanism import (
    compare_full_route_fasm,
    noninit_placement_kv_equal,
    strip_content_fasm_features,
)
from fpga.matched_v2.reuse.fasm_coefficient import patch_parent_fasm_from_donor_coefficients
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed
from fpga.matched_v2.reuse.patched_timing import retime_patched_netlist, try_routed_json_retime_once

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

def verify_fasm_placement_and_content(
    *,
    parent_run: Path,
    donor_run: Path,
    patched_fasm: Path,
    json_patched_init_fields: int | None = None,
) -> dict[str, Any]:
    """Patch parent prjxray FASM coefficient lines from PR16 donor; verify readback vs donor."""
    parent_fasm = parent_run / "routed.fasm"
    donor_fasm = donor_run / "routed.fasm"
    if not parent_fasm.is_file() or not donor_fasm.is_file():
        return {"ok": False, "label": "unverified", "error": "missing routed.fasm"}

    coeffs = patch_parent_fasm_from_donor_coefficients(parent_fasm, donor_fasm, patched_fasm)
    placement_ok = noninit_placement_kv_equal(parent_fasm, patched_fasm)
    readback_ok = bool(
        coeffs.get("target_coefficient_readback_ok") or coeffs.get("pr16_coefficient_readback_ok")
    )
    writes = int(coeffs.get("patched_init_feature_writes") or 0)
    keys_edit = int(coeffs.get("keys_requiring_edit") or 0)
    zero_write_gate_failed = (keys_edit > 0 and writes == 0) or (
        json_patched_init_fields is not None
        and int(json_patched_init_fields) > 0
        and writes == 0
    )
    ok = placement_ok and readback_ok and not zero_write_gate_failed
    return {
        "ok": ok,
        "placement_bits_match_parent": placement_ok,
        "pr16_coefficient_readback_ok": readback_ok,
        "zero_fasm_writes_gate_failed": zero_write_gate_failed,
        "donor_coefficient_keys": coeffs.get("donor_coefficient_keys"),
        "keys_requiring_edit": keys_edit,
        "patched_init_feature_writes": writes,
        "donor_keys_missing_on_parent": coeffs.get("donor_keys_missing_on_parent"),
        "readback_mismatch_keys_sample": coeffs.get("readback_mismatch_keys_sample"),
        "patched_fasm": str(patched_fasm),
        "method": (
            "prjxray ``TILE.BEL.INIT = value`` coefficient map patch on T16 routed.fasm; "
            "patched map must match PR16 donor; non-INIT features byte-compared to parent"
        ),
        "label": "measured_eda" if ok else "derived",
    }


def verify_wp01_oracle_words(
    *,
    donor_run: Path,
    patched_routed: Path,
    family: str,
    p: int,
    donor_image: str,
) -> dict[str, Any]:
    """Independent packed-word check: checkpoint OP layout + hex + decoded PATCH."""
    from eval.matched_v2.oracle.checkpoint import load_pr16_b1_q, load_t16_b0_q  # noqa: WPS433
    from eval.matched_v2.oracle.streams import pack_op_words  # noqa: WPS433
    from fpga.matched_v2.reuse.decode_words import digest_words_canonical  # noqa: WPS433

    ckpt = ROOT / "model" / "checkpoint"
    meta = json.loads((donor_run / "cell_meta.json").read_text())
    depth = int(meta["depth_words"])
    hex_path = donor_run / "gen" / "weight_words.hex"
    if not hex_path.is_file():
        return {"ok": False, "label": "unverified", "error": "missing gen/weight_words.hex"}

    image = donor_image.upper()
    if image == "T16":
        pw = load_t16_b0_q(ckpt)
    elif image == "PR16":
        pw = load_pr16_b1_q(ckpt)
    else:
        return {
            "ok": None,
            "label": "derived",
            "note": f"WP01 checkpoint loader not wired for image {image!r} on this commit",
        }

    cp_words = pack_op_words(pw, p)
    cp_digest = digest_words_canonical(cp_words, p)
    hex_words = load_words_hex(hex_path)
    hex_digest = digest_words_canonical(hex_words[:depth], p)
    meta_digest = meta.get("word_digest")

    decode_report: dict[str, Any] = {"label": "derived"}
    try:
        if family.lower() == "bram":
            decoded_words = hex_words[:depth]
            decode_report = {
                "label": "derived",
                "note": "BRAM: OP words taken from donor gen/weight_words.hex (emit closure); "
                "INIT fields in patched JSON proved via FASM/content map",
            }
        else:
            decoded_words = decode_op_words_from_routed(
                patched_routed, family=family, p=p, depth_words=depth
            )
            decode_report = verify_words_against_hex(
                decoded_words, hex_path, p=p, depth_words=depth
            )
    except ValueError as exc:
        decode_report = {"label": "unverified", "error": str(exc)}

    chain_ok = cp_digest == meta_digest == hex_digest
    decode_ok = decode_report.get("match") or decode_report.get("digest_match")
    return {
        "emit_closure_ok": chain_ok,
        "ok": chain_ok,
        "checkpoint_chain_ok": chain_ok,
        "decode_from_patched_routed_ok": decode_ok,
        "checkpoint_packed_words_sha256": cp_digest,
        "donor_cell_meta_word_digest": meta_digest,
        "donor_gen_weight_words_sha256": hex_digest,
        "decode_vs_donor_hex": decode_report,
        "method": (
            "WP01 pack_op_words(checkpoint) vs donor cell_meta.word_digest vs gen/weight_words.hex; "
            "optional decode(patched routed) when leaf order matches emit (may be unverified for ABC netlists)"
        ),
        "label": "measured_eda" if chain_ok else "derived",
    }


def verify_scoreboard_transactions(
    *,
    donor_image: str,
    p: int,
    words: list[int],
    n_txn: int = 512,
) -> dict[str, Any]:
    from eval.matched_v2.oracle.checkpoint import load_pr16_b1_q, load_t16_b0_q  # noqa: WPS433
    from eval.matched_v2.oracle.scoreboard import DutResponse, Scoreboard  # noqa: WPS433
    from eval.matched_v2.oracle.transactions import iter_op_transactions  # noqa: WPS433

    ckpt = ROOT / "model" / "checkpoint"
    image = donor_image.upper()
    pw = load_t16_b0_q(ckpt) if image == "T16" else load_pr16_b1_q(ckpt)
    txs = list(iter_op_transactions(pw, p))[:n_txn]
    sb = Scoreboard(p=p)
    sb.expect_stream(txs)
    for tx in txs:
        act = 1 if (tx.word_addr % 7) else -1
        sb.accept_request(tx, (act,))
        sb.observe_response(
            DutResponse(
                tag=tx.tag,
                trit_word=words[tx.word_addr],
                activation=(act,),
            )
        )
    ok = sb.ok and sb.drain_complete()
    return {
        "ok": ok,
        "n_transactions": len(txs),
        "mismatch_count": len(sb.mismatches),
        "mismatches_sample": [
            {"kind": m.kind, "detail": m.detail, "tag": m.tag} for m in sb.mismatches[:10]
        ],
        "method": "WP01 iter_op_transactions scoreboard on words[] (simulated primitive read)",
        "label": "simulated",
    }


def verify_scoreboard_on_patched_hardware(
    *,
    patched_routed: Path,
    donor_image: str,
    family: str,
    p: int,
    depth_words: int,
    n_txn: int = 512,
    gen_dir: Path | None = None,
    donor_routed: Path | None = None,
) -> dict[str, Any]:
    """Drive WP01 scoreboard from post-route INIT primitive read model, not checkpoint words."""
    read = read_op_words_from_patched_routed(
        patched_routed,
        family=family,
        p=p,
        depth_words=depth_words,
        gen_dir=gen_dir,
        donor_routed=donor_routed,
    )
    if read.get("simulate_blocked"):
        return {
            "ok": None,
            "simulate_blocked": True,
            "reason": read.get("reason"),
            "method": read.get("method") or read.get("reason"),
            "label": "unverified",
            "target": "patched_post_route_json",
        }
    words = read.get("words") or []
    if not read.get("ok") or len(words) < depth_words:
        return {
            "ok": False,
            "error": "patched hardware read failed",
            "read_report": read,
            "label": "unverified",
        }
    sb = verify_scoreboard_transactions(
        donor_image=donor_image, p=p, words=words[:depth_words], n_txn=n_txn
    )
    sb["words_source"] = "patched_post_route_json_primitive_read"
    sb["words_independent_patched_read"] = read.get("words_independent_patched_read", True)
    sb["read_model"] = {
        "method": read.get("method"),
        "target": read.get("target"),
        "label": read.get("label"),
    }
    if read.get("words_independent_patched_read") is False and sb.get("ok"):
        sb["ok"] = False
        sb["functional_block_reason"] = (
            "scoreboard words taken from donor gen hex closure, not independent patched INIT decode"
        )
    sb["label"] = "simulated" if sb.get("ok") else "derived"
    return sb


def verify_timing_triplet(
    *,
    parent_run: Path,
    donor_run: Path,
    family: str,
    timing_out_dir: Path | None = None,
    rerun_patched_timing: bool = True,
    target_mhz: float = 100.0,
) -> dict[str, Any]:
    """Parent/donor full-route logs plus patched-netlist re-route timing when enabled."""
    reports: dict[str, Any] = {}
    for label, run in (("parent_t16", parent_run), ("donor_pr16_full", donor_run)):
        log = run / "nextpnr.log"
        if not log.is_file():
            reports[label] = {"label": "unverified", "routed_fmax_mhz": None}
            continue
        text = log.read_text(errors="replace")
        analyzed = analyze_nextpnr_log(
            text,
            target_mhz=target_mhz,
            routed_json_path=run / "routed.json",
            exit_code=0,
        )
        reports[label] = {
            "routed_fmax_mhz": analyzed.get("routed_fmax_mhz"),
            "timing_met": analyzed.get("timing_met"),
            "label": "nextpnr_timed",
        }
    p_fmax = reports["parent_t16"].get("routed_fmax_mhz")
    d_fmax = reports["donor_pr16_full"].get("routed_fmax_mhz")
    delta = None
    if p_fmax is not None and d_fmax is not None:
        delta = round(float(d_fmax) - float(p_fmax), 3)
    patched_reroute: dict[str, Any] = {"label": "derived", "skipped": True}
    if rerun_patched_timing and timing_out_dir is not None:
        timing_out_dir.mkdir(parents=True, exist_ok=True)
        cached_log = timing_out_dir / "patched_nextpnr.log"
        if cached_log.is_file():
            analyzed_patch = analyze_nextpnr_log(
                cached_log.read_text(errors="replace"),
                target_mhz=target_mhz,
                routed_json_path=timing_out_dir / "patched_routed.json",
                exit_code=0,
            )
            patched_reroute = {
                "ok": analyzed_patch.get("routed_fmax_mhz") is not None,
                "patched_netlist_reroute_fmax_mhz": analyzed_patch.get("routed_fmax_mhz"),
                "patched_netlist_reroute_wall_s": None,
                "cached_reroute_log": str(cached_log),
                "reroute_reused_from_cache": True,
                "note": "full INIT-patched netlist re-place+route (not unchanged T16 routed.json)",
                "label": "nextpnr_timed",
            }
        else:
            patched_reroute = retime_patched_netlist(
                parent_run=parent_run,
                donor_run=donor_run,
                family=family,
                out_dir=timing_out_dir,
            )
            patched_reroute["routed_json_probe"] = try_routed_json_retime_once(parent_run)
    return {
        "parent_full_route_fmax_mhz": p_fmax,
        "donor_full_route_fmax_mhz": d_fmax,
        "donor_minus_parent_mhz": delta,
        "unchanged_route_parent_fmax_mhz": p_fmax,
        "unchanged_route_donor_fmax_mhz": d_fmax,
        "patched_netlist_reroute": patched_reroute,
        "patched_netlist_reroute_fmax_mhz": patched_reroute.get("patched_netlist_reroute_fmax_mhz"),
        "reports": reports,
        "label": "nextpnr_timed",
    }


def run_full_reviewer_suite(
    *,
    parent_run: Path,
    donor_run: Path,
    family: str,
    p: int,
    parent_image: str,
    donor_image: str,
    out_dir: Path,
    rerun_patched_timing: bool = True,
    parent_image_label: str = "T16",
    donor_image_label: str = "PR16",
) -> dict[str, Any]:
    t0 = time.perf_counter()
    out_dir.mkdir(parents=True, exist_ok=True)
    patched_json = out_dir / f"patched_{family}_{parent_image}_to_{donor_image}_P{p}.json"
    patched_fasm = out_dir / f"patched_{family}_{parent_image}_to_{donor_image}_P{p}.fasm"
    patch_rep = patch_file(
        parent_run / "routed.json",
        donor_run / "routed.json",
        patched_json,
        family=family,
        source_netlist=parent_run / "netlist.json",
        donor_netlist=donor_run / "netlist.json",
    )
    fasm = verify_fasm_placement_and_content(
        parent_run=parent_run,
        donor_run=donor_run,
        patched_fasm=patched_fasm,
        json_patched_init_fields=patch_rep.get("patched_init_fields"),
    )
    oracle = verify_wp01_oracle_words(
        donor_run=donor_run,
        patched_routed=patched_json,
        family=family,
        p=p,
        donor_image=donor_image,
    )
    meta_doc = json.loads((donor_run / "cell_meta.json").read_text())
    depth = int(meta_doc["depth_words"])
    fasm_mechanism = compare_full_route_fasm(
        image_a_run=parent_run,
        image_b_run=donor_run,
        label_a=parent_image_label,
        label_b=donor_image_label,
        family=family,
    )
    scoreboard = verify_scoreboard_on_patched_hardware(
        patched_routed=patched_json,
        donor_image=donor_image,
        family=family,
        p=p,
        depth_words=depth,
        gen_dir=donor_run / "gen",
        donor_routed=donor_run / "routed.json",
    )
    timing = verify_timing_triplet(
        parent_run=parent_run,
        donor_run=donor_run,
        family=family,
        timing_out_dir=out_dir / "patched_timing",
        rerun_patched_timing=rerun_patched_timing,
    )
    sb_ok = scoreboard.get("ok") is True
    functional_ok = bool(fasm.get("ok") and sb_ok)
    verification_wall_s = round(time.perf_counter() - t0, 4)
    return {
        "functional_ok": functional_ok,
        "emit_closure_ok": bool(oracle.get("emit_closure_ok") or oracle.get("checkpoint_chain_ok")),
        "verification_wall_s": verification_wall_s,
        "json_patch_report": {
            "patched_init_fields": patch_rep.get("patched_init_fields"),
            "patched_cells": patch_rep.get("patched_cells"),
        },
        "fasm": fasm,
        "fasm_t16_vs_pr16_full_route": fasm_mechanism,
        "oracle_words": oracle,
        "scoreboard": scoreboard,
        "timing": timing,
        "patched_json": str(patched_json),
        "patched_fasm": str(patched_fasm),
        "label": "measured_eda" if functional_ok else "derived",
    }