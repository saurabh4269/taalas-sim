#!/usr/bin/env python3
"""Task A: decoded-content RTL co-simulation vs logical golden (simulated).

Independent B2Q FASM is merged into parent ``routed.json`` (**measured_eda** decode).
Verilator runs synth ``matched_weight_unit`` with **storage** from that decode — this
checks decoded coefficient content + RTL behavior, **not** patched fabric interconnect.
Optional ``fasm2bels`` gate-level reconstruction is attempted separately when installed.
"""

from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.oracle.scoreboard import DutResponse, Scoreboard  # noqa: E402
from eval.matched_v2.oracle.transactions import iter_op_transactions  # noqa: E402
from eval.matched_v2.oracle.checkpoint import load_b2_q  # noqa: E402
from fpga.matched_v2.reuse.negative_control_semantics import (  # noqa: E402
    MAC_VS_SCOREBOARD,
    MAC_VS_SCOREBOARD_HARNESS_NOTE,
    apply_negative_pass,
)
from fpga.matched_v2.reuse.patched_hardware import (  # noqa: E402
    read_op_words_from_patched_routed,
    read_patched_storage_words_for_cosim,
)
from fpga.matched_v2.reuse.patched_implementation_reconstruct import (  # noqa: E402
    attempt_fasm2bels_netlist,
    ensure_parent_route,
    independent_b2q_patch,
    init_p_swapped_literals_negative,
    logical_oracle_words,
    parent_template_words,
    _resolve_template_and_calib,
)
from fpga.matched_v2.reuse.patched_implementation_receipt import (  # noqa: E402
    CALIBRATION_ARM_KEYS,
    audit_overall_pass,
    calibration_all_arms_pass,
)
from fpga.matched_v2.sim import oracle_cosim  # noqa: E402

COMMITTED = ROOT / "results" / "matched_v2" / "reuse" / "committed"
RUNS_SIM = ROOT / "runs" / "matched_v2_patched_impl_sim"


def _write_words_hex(path: Path, words: list[int], *, p: int) -> None:
    wword = 2 * p
    mask = (1 << wword) - 1 if wword < 128 else (1 << 128) - 1
    width = max(8, (wword + 3) // 4)
    path.write_text("\n".join(f"{w & mask:0{width}x}" for w in words) + "\n")


def _validate_packed_storage_words(words: list[int], *, p: int) -> None:
    """Reject illegal 2-bit lane codes before INIT leaf emit (S0 § illegal 11)."""
    from fpga.p_storage.layout import trit_at_packed_word

    for addr in range(len(words)):
        for lane in range(p):
            trit_at_packed_word(words, p, addr, lane)


def _prepare_sim_dir(
    *,
    storage_words: list[int],
    sim_dir: Path,
    family: str,
    p: int,
    n_trits: int = 16384,
    meta_template: Path | None = None,
) -> Path:
    """Load DUT storage from ``storage_words`` (patched decode), not the B2Q generator alone."""
    sim_dir.mkdir(parents=True, exist_ok=True)
    depth = len(storage_words)
    meta: dict[str, Any] = {
        "image": "B2Q",
        "p": p,
        "family": family,
        "n_trits": n_trits,
        "depth_words": depth,
        "addr_w": max(1, (depth - 1).bit_length()),
        "layout": "S0_OP",
        "synth_placeholder_weights": False,
    }
    if meta_template is not None and (meta_template / "cell_meta.json").is_file():
        tmpl = json.loads((meta_template / "cell_meta.json").read_text())
        for key in (
            "package",
            "layout",
            "source_commit",
            "synth_profile",
            "primitive_audit",
            "init_p_leaves",
            "init_s_leaves",
        ):
            if key in tmpl:
                meta[key] = tmpl[key]
    meta["addr_w"] = max(1, (depth - 1).bit_length())
    (sim_dir / "cell_meta.json").write_text(json.dumps(meta, indent=2) + "\n")
    _validate_packed_storage_words(storage_words, p=p)
    _write_words_hex(sim_dir / "weight_words.hex", storage_words, p=p)
    from fpga.p_storage.layout import coeffs_from_packed_words

    coeffs = coeffs_from_packed_words(storage_words, p, n_trits)
    if family == "init_p":
        from fpga.p_storage.explicit_init import emit_init_p_read_sv

        (sim_dir / f"weight_init_p_P{p}.sv").write_text(
            emit_init_p_read_sv(coeffs, p, n_trits, depth_label="N_TRITS")
        )
    elif family == "init_s":
        from fpga.p_storage.explicit_init import emit_init_s_read_sv

        (sim_dir / f"weight_init_s_P{p}.sv").write_text(
            emit_init_s_read_sv(coeffs, p, n_trits, depth_label="N_TRITS")
        )
    else:
        wh = sim_dir / "word_hex.svh"
        wh.write_text(
            f'`define MATCHED_V2_WORD_HEX "{(sim_dir / "weight_words.hex").resolve()}"\n'
        )
    return sim_dir


def _swap_two_distinct_word_values(words: list[int]) -> tuple[list[int], int, int]:
    """Swap two coefficient words with distinct values (guarantees perturbed storage)."""
    out = list(words)
    for i in range(len(out)):
        for j in range(i + 1, len(out)):
            if out[i] != out[j]:
                out[i], out[j] = out[j], out[i]
                return out, i, j
    if out:
        out[0] ^= 1
        return out, 0, 0
    return out, -1, -1


def _build_cosim_exe(*, sim_dir: Path, family: str, p: int) -> tuple[Path, str]:
    from fpga.matched_v2.sim.cosim_build import build as build_cosim  # noqa: WPS433
    from fpga.matched_v2.sim.cosim_build import sha256_file  # noqa: WPS433

    exe = build_cosim(cell_dir=sim_dir.resolve(), family=family, p=p)
    return exe, sha256_file(exe)


def _dut_negative_cosim(
    *,
    exe: Path,
    sim_dir: Path,
    p: int,
    label: str,
    n_txn: int = 512,
) -> dict[str, Any]:
    """Golden B2Q scoreboard vs DUT loaded with corrupted storage (simulated)."""
    t0 = time.perf_counter()
    rep = oracle_cosim.run_scoreboard_suite(
        exe=exe,
        cell_cwd=sim_dir,
        image="b2q",
        p=p,
        exhaustive=False,
        max_txn=n_txn,
    )
    mac_mm = int(rep.get("mac_mismatches") or 0)
    sb_mm = len(rep["mismatches"])
    detected = mac_mm > 0 or sb_mm > 0
    return {
        "label": "simulated",
        "method": "Verilator cosim DUT vs logical B2Q golden scoreboard",
        "storage_source": label,
        "wall_s": round(time.perf_counter() - t0, 3),
        "ok": not detected,
        "detected": detected,
        "n_transactions": n_txn,
        "mismatch_count": sb_mm,
        "scoreboard_mismatches": sb_mm,
        "mac_mismatches": rep["mac_mismatches"],
        "mac_lanes_checked": rep.get("mac_lanes_checked"),
    }


def _scoreboard_only(
    *,
    p: int,
    words: list[int],
    n_txn: int | None,
    image: str = "b2q",
) -> dict[str, Any]:
    ckpt = ROOT / "model" / "checkpoint"
    pw = load_b2_q(ckpt)
    txs = list(iter_op_transactions(pw, p))
    if n_txn is not None:
        txs = txs[:n_txn]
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
        "label": "simulated",
        "method": "WP01 oracle scoreboard on supplied coefficient words (no DUT)",
        "ok": ok,
        "n_transactions": len(txs),
        "mismatch_count": len(sb.mismatches),
    }


def _stall_check(
    *,
    exe: Path,
    sim_dir: Path,
    image: str,
    p: int,
    label: str,
) -> dict[str, Any]:
    t0 = time.perf_counter()
    stall = oracle_cosim.run_stall_qualification(
        exe=exe,
        cell_cwd=sim_dir,
        image=image,
        p=p,
    )
    return {
        "label": "simulated",
        "storage_source": label,
        "golden_image": image,
        "wall_s": round(time.perf_counter() - t0, 3),
        "pass": bool(stall.get("ok")),
        "burst_mismatch_count": stall.get("burst_mismatch_count"),
        "violations": stall.get("violations"),
        "scoreboard_mismatches": len(stall.get("scoreboard_mismatches") or []),
        "pending": stall.get("pending"),
    }


def _run_dut_cosim(
    *,
    exe: Path,
    sim_dir: Path,
    family: str,
    p: int,
    exhaustive: bool,
    stall_suite: bool,
) -> dict[str, Any]:
    checks: dict[str, Any] = {}
    if exhaustive:
        t0 = time.perf_counter()
        rep = oracle_cosim.run_scoreboard_suite(
            exe=exe,
            cell_cwd=sim_dir,
            image="b2q",
            p=p,
            exhaustive=True,
        )
        checks["exhaustive_mac_scoreboard"] = {
            "label": "simulated",
            "wall_s": round(time.perf_counter() - t0, 3),
            "pass": bool(rep.get("pass")),
            "n_vectors": "all legal op transactions",
            "mismatch_count": len(rep["mismatches"]),
            "mac_mismatches": rep["mac_mismatches"],
            "mac_lanes_checked": rep.get("mac_lanes_checked"),
            "mid_stream_reset_events": rep.get("mid_stream_reset_events"),
            "pending": rep["pending"],
        }
    else:
        t0 = time.perf_counter()
        proc = subprocess.run(
            [
                sys.executable,
                "-m",
                "fpga.matched_v2.sim.run_verilator",
                "--cell-dir",
                str(sim_dir),
                "--family",
                family,
                "--p",
                str(p),
                "--smoke",
            ],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
        )
        checks["smoke_32_vectors"] = {
            "label": "simulated",
            "wall_s": round(time.perf_counter() - t0, 3),
            "pass": proc.returncode == 0,
            "exit_code": proc.returncode,
            "note": "MATCHED_V2_UNIT_SMOKE fixed vectors",
        }

    if stall_suite:
        t0 = time.perf_counter()
        stall = oracle_cosim.run_stall_qualification(
            exe=exe,
            cell_cwd=sim_dir,
            image="b2q",
            p=p,
        )
        checks["stall_backpressure_reset"] = {
            "label": "simulated",
            "wall_s": round(time.perf_counter() - t0, 3),
            "pass": bool(stall.get("ok")),
            "violations": stall.get("violations"),
            "burst_mismatch_count": stall.get("burst_mismatch_count"),
            "mid_stream_reset_events": stall.get("mid_stream_reset_events"),
            "sample_txns": stall.get("sample_txns"),
            "note": "back-to-back reqs, randomized rsp_ready, reset mid-stream, output hold under stall",
        }
    return checks


def run_width_case(
    *,
    family: str,
    p: int,
    seed: int,
    bootstrap: bool,
    work: Path,
    fast: bool,
) -> dict[str, Any]:
    case: dict[str, Any] = {
        "family": family,
        "p": p,
        "seed": seed,
        "target_image": "B2Q",
        "label": "simulated",
        "mode": "patched_decode_fasm_rtl_cosim",
    }
    case["dut_mode"] = "decoded_content_rtl_cosimulation"
    coverage = {
        "netlist_reconstruction": "parent nextpnr routed.json + independent prjxray FASM INIT patch",
        "what_is_simulated": (
            "Yosys synth matched_weight_unit RTL + INIT decode loaded into storage; "
            "not placed-and-routed fabric netlist"
        ),
        "interconnect_timing": "not simulated",
        "storage_image": "patched post-route primitive decode loaded via word_hex",
        "golden_model": "logical checkpoint OP layout + Scoreboard MAC/trit contract",
        "fasm2bels_gate_level": "attempted when installed; see fasm2bels_attempt",
    }
    case["coverage"] = coverage

    parent = ensure_parent_route(family, p=p, seed=seed, bootstrap=bootstrap, root=ROOT)
    target_words, oracle_gen = logical_oracle_words(family=family, p=p, work=work, root=ROOT)
    depth = len(target_words)

    patch = independent_b2q_patch(
        family=family,
        p=p,
        seed=seed,
        parent_run=parent,
        target_words=target_words,
        work=work,
    )
    case["reconstruction"] = patch

    sim_positive = work / "sim_positive"
    tpl_path = Path(patch["template_path"]) if patch.get("template_path") else None
    patched_load = read_patched_storage_words_for_cosim(
        family=family,
        p=p,
        depth_words=depth,
        parent_run=parent,
        patched_fasm=Path(patch["patched_fasm"]),
        patched_routed_json=Path(patch["patched_routed_json"]),
        template_path=tpl_path,
    )
    if not patched_load.get("ok") or not patched_load.get("words"):
        raise RuntimeError(
            f"patched storage load failed for cosim: {patched_load.get('reason')}"
        )
    patched_words = patched_load["words"]
    case["cosim_storage_load"] = {
        "method": patched_load.get("method"),
        "label": patched_load.get("label", "simulated"),
    }

    _prepare_sim_dir(
        storage_words=patched_words,
        sim_dir=sim_positive,
        family=family,
        p=p,
        meta_template=oracle_gen,
    )

    neg_rows: dict[str, Any] = {}
    neg_builds: dict[str, tuple[Path, Path]] = {}
    # (1) flipped coefficient bit
    flip_words = list(patched_words)
    if flip_words:
        flip_words[0] ^= 1
    neg_flip_dir = work / "sim_neg_flip"
    _prepare_sim_dir(
        storage_words=flip_words,
        sim_dir=neg_flip_dir,
        family=family,
        p=p,
        meta_template=oracle_gen,
    )
    neg_builds["neg_flip_coeff_bit"] = (neg_flip_dir, Path())

    # (2) swapped coefficients — LUTRAM: swap with decode impact probe; INIT-P: literal swap
    neg_swap_dir = work / "sim_neg_swap"
    swap_words_for_dut: list[int] | None = None
    if family == "init_p":
        _tpl, cal6, cal5, _ = _resolve_template_and_calib(parent, family=family)
        swap_row = init_p_swapped_literals_negative(
            p=p,
            parent_run=parent,
            target_words=target_words,
            work=work / "swap_lhs_map",
            entries=list(_tpl["entries"]),
            init_p_cal6=cal6,
            init_p_cal5=cal5,
        )
        from fpga.matched_v2.reuse.decode_words import trit_mismatch_words  # noqa: WPS433

        swap_words_for_dut, wi, wj = _swap_two_distinct_word_values(patched_words)
        dut_tri = trit_mismatch_words(swap_words_for_dut, target_words, p=p, depth=depth)
        eda_tri = swap_row.get("decode_trit_mismatch_16384")
        eda_ok = swap_row.get("decode_rejected") or (
            isinstance(eda_tri, int) and eda_tri > 0
        )
        neg_rows["neg_swapped_patch_sites"] = {
            "label": "simulated",
            "note": (
                "INIT-P: measured_eda FASM literal swap; DUT uses word-index corruption "
                "because INIT literal swap may not load via init_p RTL read path."
            ),
            "eda_patch_lhs_swap": {
                "label": "measured_eda",
                "status": "pass" if eda_ok else "fail",
                "decode_trit_mismatch_16384": eda_tri,
                "lhs_pair": swap_row.get("lhs_pair"),
                "method": swap_row.get("method"),
            },
            "dut_corruption": {
                "label": "simulated",
                "method": "word_index_swap_on_patched_b2q_decode",
                "trit_mismatch_16384": dut_tri,
                "word_indices": [wi, wj],
            },
        }
    elif family in ("bram", "init_s"):
        from fpga.matched_v2.reuse.decode_words import trit_mismatch_words  # noqa: WPS433

        swap_words_for_dut, wi, wj = _swap_two_distinct_word_values(patched_words)
        dut_tri = trit_mismatch_words(swap_words_for_dut, target_words, p=p, depth=depth)
        neg_rows["neg_swapped_patch_sites"] = {
            "label": "simulated",
            "note": (
                "FASM lhs literal swap is not a reliable decode probe for packed "
                "BRAM/INIT-S; DUT negative uses word-index corruption on patched decode."
            ),
            "eda_patch_lhs_swap": {
                "label": "measured_eda",
                "status": "not_applicable",
                "reason": "apply-cell lhs swap does not change packed B2Q decode",
            },
            "dut_corruption": {
                "label": "simulated",
                "method": "word_index_swap_on_patched_b2q_decode",
                "trit_mismatch_16384": dut_tri,
                "word_indices": [wi, wj],
            },
        }
    else:
        patch_swap = independent_b2q_patch(
            family=family,
            p=p,
            seed=seed,
            parent_run=parent,
            target_words=target_words,
            work=work / "swap_lhs_map",
            swap_apply_cell_targets_for_first_two_lhs=True,
        )
        trit_mm = patch_swap.get("decode_trit_mismatch_16384")
        swap_meta = patch_swap.get("swap_apply_meta") or {}
        eda_status = (
            "fail"
            if not patch_swap.get("decode_rejected")
            and (not isinstance(trit_mm, int) or trit_mm <= 0)
            else "pass"
        )
        if patch_swap.get("decode_rejected"):
            eda_status = "pass"
        neg_rows["neg_swapped_patch_sites"] = {
            "label": "simulated",
            "eda_patch_lhs_swap": {
                "label": "measured_eda",
                "status": eda_status,
                "decode_trit_mismatch_16384": trit_mm,
                "lhs_pair": [swap_meta.get("lhs_a"), swap_meta.get("lhs_b")],
                "note": "swap lhs apply-cells with distinct INIT literals",
            },
        }
        if not patch_swap.get("decode_rejected"):
            swap_tpl = (
                Path(patch_swap["template_path"]) if patch_swap.get("template_path") else tpl_path
            )
            swap_load = read_patched_storage_words_for_cosim(
                family=family,
                p=p,
                depth_words=depth,
                parent_run=parent,
                patched_fasm=Path(patch_swap["patched_fasm"]),
                patched_routed_json=Path(patch_swap["patched_routed_json"]),
                template_path=swap_tpl,
            )
            swap_words_for_dut = (swap_load.get("words") or []) if swap_load.get("ok") else []
            method = "fasm_lhs_swap_decode"
            if swap_words_for_dut:
                from fpga.matched_v2.reuse.decode_words import trit_mismatch_words  # noqa: WPS433

                swap_mm = trit_mismatch_words(
                    swap_words_for_dut, target_words, p=p, depth=depth
                )
                swap_legal = True
                try:
                    _validate_packed_storage_words(swap_words_for_dut, p=p)
                except ValueError:
                    swap_legal = False
                word_indices: list[int] | None = None
                if swap_mm == 0 or not swap_legal:
                    swap_words_for_dut, wi, wj = _swap_two_distinct_word_values(
                        patched_words
                    )
                    swap_mm = trit_mismatch_words(
                        swap_words_for_dut, target_words, p=p, depth=depth
                    )
                    word_indices = [wi, wj]
                    method = (
                        "word_index_swap_on_patched_b2q_decode"
                        if swap_legal
                        else "word_index_swap_after_illegal_lhs_decode"
                    )
                    neg_rows["neg_swapped_patch_sites"].setdefault("eda_patch_lhs_swap", {})[
                        "fallback_reason"
                    ] = "illegal lhs decode" if not swap_legal else "0 trit_mm on lhs decode"
                else:
                    method = "fasm_lhs_swap_decode"
                neg_rows["neg_swapped_patch_sites"]["dut_corruption"] = {
                    "label": "simulated",
                    "method": method,
                    "trit_mismatch_16384": swap_mm,
                    "word_indices": word_indices,
                }

    if swap_words_for_dut:
        _prepare_sim_dir(
            storage_words=swap_words_for_dut,
            sim_dir=neg_swap_dir,
            family=family,
            p=p,
            meta_template=oracle_gen,
        )
        neg_builds["neg_swapped_patch_sites"] = (neg_swap_dir, Path())

    # (3) unpatched parent template weights
    t16_words = parent_template_words(family=family, p=p, parent_run=parent, depth_words=depth)
    neg_unpatched_dir = work / "sim_neg_unpatched"
    _prepare_sim_dir(
        storage_words=t16_words,
        sim_dir=neg_unpatched_dir,
        family=family,
        p=p,
        meta_template=oracle_gen,
    )
    neg_builds["neg_unpatched_template"] = (neg_unpatched_dir, Path())

    exe_patched, sha_patched = _build_cosim_exe(sim_dir=sim_positive, family=family, p=p)
    cosim_binaries: dict[str, str] = {"patched_positive": sha_patched}
    pw = load_b2_q(ROOT / "model" / "checkpoint")
    n_op_txn = len(list(iter_op_transactions(pw, p)))
    for neg_key, (ndir, _) in neg_builds.items():
        neg_exe, neg_sha = _build_cosim_exe(sim_dir=ndir, family=family, p=p)
        neg_builds[neg_key] = (ndir, neg_exe)
        cosim_binaries[f"dut_{neg_key}"] = neg_sha
        n_neg = n_op_txn if neg_key == "neg_swapped_patch_sites" else min(512, n_op_txn)
        dut_row = _dut_negative_cosim(
            exe=neg_exe, sim_dir=ndir, p=p, label=neg_key, n_txn=n_neg
        )
        if neg_key not in neg_rows:
            neg_rows[neg_key] = {"label": "simulated"}
        neg_rows[neg_key]["dut_cosim"] = dut_row
        if neg_key == "neg_flip_coeff_bit" and "dut_corruption" not in neg_rows[neg_key]:
            from fpga.matched_v2.reuse.decode_words import trit_mismatch_words  # noqa: WPS433

            neg_rows[neg_key]["dut_corruption"] = {
                "label": "simulated",
                "method": "flip bit 0 of coefficient word 0",
                "trit_mismatch_16384": trit_mismatch_words(
                    flip_words, target_words, p=p, depth=depth
                ),
            }
        if neg_key == "neg_unpatched_template" and "dut_corruption" not in neg_rows[neg_key]:
            from fpga.matched_v2.reuse.decode_words import trit_mismatch_words  # noqa: WPS433

            neg_rows[neg_key]["dut_corruption"] = {
                "label": "simulated",
                "method": "unpatched T16 parent template vs B2Q golden",
                "trit_mismatch_16384": trit_mismatch_words(
                    t16_words, target_words, p=p, depth=depth
                ),
            }
        apply_negative_pass(neg_rows[neg_key], key=neg_key)
        neg_rows[neg_key].setdefault("label", "simulated")

    if "neg_swapped_patch_sites" in neg_rows and "dut_cosim" not in neg_rows["neg_swapped_patch_sites"]:
        neg_rows["neg_swapped_patch_sites"]["negative_control_pass"] = False
        neg_rows["neg_swapped_patch_sites"]["dut_cosim"] = {
            "label": "simulated",
            "status": "blocked",
            "reason": "no decodable swapped words for RTL load; DUT corruption control not run",
        }

    case["negative_controls"] = neg_rows
    case["negative_control_definitions"] = {
        "mac_vs_scoreboard": MAC_VS_SCOREBOARD,
        "harness_note": MAC_VS_SCOREBOARD_HARNESS_NOTE,
    }
    case["cosim_binary_sha256"] = cosim_binaries
    case["positive_simulation"] = _run_dut_cosim(
        exe=exe_patched,
        sim_dir=sim_positive,
        family=family,
        p=p,
        exhaustive=not fast,
        stall_suite=True,
    )

    sim_rtl_b2q = work / "sim_rtl_emit_b2q"
    _prepare_sim_dir(
        storage_words=target_words,
        sim_dir=sim_rtl_b2q,
        family=family,
        p=p,
        meta_template=oracle_gen,
    )
    exe_rtl, sha_rtl = _build_cosim_exe(sim_dir=sim_rtl_b2q, family=family, p=p)
    cosim_binaries["rtl_emit_b2q"] = sha_rtl
    sim_unpatched = work / "sim_unpatched_t16"
    _prepare_sim_dir(
        storage_words=t16_words,
        sim_dir=sim_unpatched,
        family=family,
        p=p,
        meta_template=oracle_gen,
    )
    exe_t16, sha_t16 = _build_cosim_exe(sim_dir=sim_unpatched, family=family, p=p)
    cosim_binaries["unpatched_parent_t16"] = sha_t16
    stall_cal = {
        "patched_decode_b2q_golden": _stall_check(
            exe=exe_patched,
            sim_dir=sim_positive,
            image="b2q",
            p=p,
            label="patched post-route decode",
        ),
        "rtl_emit_b2q_no_patch": _stall_check(
            exe=exe_rtl,
            sim_dir=sim_rtl_b2q,
            image="b2q",
            p=p,
            label="emit_cell B2Q weight_words.hex",
        ),
        "unpatched_parent_t16": _stall_check(
            exe=exe_t16,
            sim_dir=sim_unpatched,
            image="t16",
            p=p,
            label="parent route decode T16 template",
        ),
    }
    cal_rows = {k: stall_cal[k] for k in CALIBRATION_ARM_KEYS if isinstance(stall_cal.get(k), dict)}
    bursts = {k: v["burst_mismatch_count"] for k, v in cal_rows.items()}
    all_pass_cal, arm_pass = calibration_all_arms_pass(stall_cal)
    stall_cal["all_calibration_pass"] = all_pass_cal
    stall_cal["calibration_arm_pass"] = arm_pass
    if all_pass_cal:
        stall_cal["diagnosis"] = (
            "stall suite passes on patched decode, RTL emit B2Q, and unpatched T16 "
            "(L-184 pipelined scoreboard fix)"
        )
    elif bursts and len(set(bursts.values())) == 1 and next(iter(bursts.values())):
        stall_cal["diagnosis"] = (
            "L-184/L-199 cosim: identical burst_mismatch_count on B2Q golden arms "
            "(patched_decode + rtl_emit) — DUT/storage mismatch vs golden, not "
            "patch-specific; fix per-cell cosim build + INIT-P storage from patched "
            "decode (not generator cell_meta only)"
        )
    else:
        stall_cal["diagnosis"] = (
            "stall outcomes differ across calibration configs; see per-row pass/burst"
        )
    case["stall_calibration"] = stall_cal

    f2b = attempt_fasm2bels_netlist(
        patched_fasm=Path(patch["patched_fasm"]),
        work=work / "fasm2bels",
    )
    f2b["exhaustive_mac_gate_level"] = {
        "label": "simulated",
        "status": "skipped",
        "reason": "no gate-level netlist",
    }
    if f2b.get("status") == "ok":
        f2b["exhaustive_mac_gate_level"] = {
            "label": "simulated",
            "status": "not_run",
            "reason": (
                "fasm2bels verilog produced; unisim/Verilator fabric MAC suite not wired in this driver"
            ),
            "verilog_bytes": f2b.get("verilog_bytes"),
        }
    case["fasm2bels_attempt"] = f2b

    case["overall_pass"], case["overall_pass_audit"] = audit_overall_pass(case)
    case["labels_summary"] = {
        "reconstruction": "measured_eda",
        "positive_simulation": "simulated",
        "negative_controls_decode": "measured_eda",
        "negative_controls_scoreboard": "simulated",
    }
    return case


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--families", default="lutram,init_p")
    ap.add_argument("--ps", default="8,64")
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--bootstrap-parent", action="store_true")
    ap.add_argument("--fast", action="store_true", help="Smoke vectors only (skip exhaustive walk)")
    ap.add_argument(
        "--parallel",
        type=int,
        default=1,
        help="Concurrent (family,p) cases; keep 1 (shared parent bootstrap/cosim)",
    )
    ap.add_argument(
        "--out",
        type=Path,
        default=COMMITTED / "patched_implementation_sim.json",
    )
    args = ap.parse_args()

    if shutil.which("verilator") is None:
        print("verilator not found", file=sys.stderr)
        return 77

    families = [x.strip() for x in args.families.split(",") if x.strip()]
    ps = [int(x) for x in args.ps.split(",") if x.strip()]
    work_root = RUNS_SIM
    work_root.mkdir(parents=True, exist_ok=True)

    tasks = [(fam, p) for p in ps for fam in families]
    rows: list[dict[str, Any]] = []

    def _one(item: tuple[str, int]) -> dict[str, Any]:
        fam, p = item
        wdir = work_root / f"P{p}_s{args.seed}" / fam
        wdir.mkdir(parents=True, exist_ok=True)
        return run_width_case(
            family=fam,
            p=p,
            seed=args.seed,
            bootstrap=args.bootstrap_parent,
            work=wdir,
            fast=args.fast,
        )

    if args.parallel > 1 and len(tasks) > 1:
        with ThreadPoolExecutor(max_workers=args.parallel) as pool:
            futs = {pool.submit(_one, t): t for t in tasks}
            for fut in as_completed(futs):
                rows.append(fut.result())
    else:
        for t in tasks:
            rows.append(_one(t))

    rows.sort(key=lambda r: (r["p"], r["family"]))
    for row in rows:
        computed, audit = audit_overall_pass(row)
        row["overall_pass"] = computed
        row["overall_pass_audit"] = audit
    t0_run = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    doc = {
        "schema": "matched_v2_patched_implementation_sim_v2_harness_fix",
        "recorded_at_utc": t0_run,
        "task": "A_patched_implementation_simulation",
        "eda_full_rerun": {
            "status": "completed",
            "label": "measured_eda",
            "completed_at_utc": t0_run,
            "bootstrap_parent": bool(args.bootstrap_parent),
            "fast_smoke_vectors": bool(args.fast),
        },
        "rows": rows,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(args.out), "rows": len(rows)}, indent=2))
    return 0 if all(r["overall_pass"] for r in rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())