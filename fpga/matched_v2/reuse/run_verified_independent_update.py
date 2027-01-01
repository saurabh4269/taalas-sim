#!/usr/bin/env python3
"""Independent verified cross-stream update (non-circular logical→physical→oracle→sim)."""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
import tempfile
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.generator.emit_cell import emit_one_cell  # noqa: E402
from fpga.matched_v2.reuse.bound_wp02_routes import bound_t16_attempt_dir  # noqa: E402
from fpga.matched_v2.reuse.decode_words import load_words_hex, trit_mismatch_words  # noqa: E402
from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm  # noqa: E402
from fpga.matched_v2.reuse.fasm_mechanism import noninit_placement_kv_equal  # noqa: E402
from fpga.matched_v2.reuse.fasm_physical_decode import apply_patched_fasm_to_routed_doc  # noqa: E402
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed  # noqa: E402
from fpga.matched_v2.reuse.verified_update_encode import (  # noqa: E402
    apply_encoded_literals_to_parent_fasm,
    encode_fasm_values_from_words,
)
from fpga.matched_v2.reuse.verified_update_routed import apply_words_to_routed_doc  # noqa: E402
from fpga.matched_v2.reuse.verified_update_template import (  # noqa: E402
    extract_template,
    extract_template_cells_only,
    save_template,
)
from fpga.matched_v2.reuse.wp03_runner import WP02_ACCEPTANCE_SHA, run_wp03_single  # noqa: E402
COMMITTED = ROOT / "results" / "matched_v2" / "reuse" / "committed"
N_TRITS = 16384
TARGET_IMAGE = "B2Q"


def _ensure_template_parent(family: str, *, p: int, seed: int, bootstrap: bool) -> Path:
    adir = bound_t16_attempt_dir(family, p=p, seed=seed)
    if (adir / "routed.json").is_file():
        return adir
    if not bootstrap:
        raise FileNotFoundError(f"missing template parent {adir}")
    run_wp03_single(
        image_id="T16",
        family=family,
        out_root=ROOT / "results" / "matched_v2" / "reuse" / "bound_wp02_0a5d430" / family,
        attempt_id=f"bound_wp02_t16_{family}_s{seed}",
        candidate_label=f"verified-update template @ {WP02_ACCEPTANCE_SHA[:12]}",
        p=p,
        seed=seed,
        source_sha=WP02_ACCEPTANCE_SHA,
    )
    return adir


def _independent_target_oracle(*, family: str, p: int, work: Path) -> tuple[list[int], Path]:
    """Packed words from checkpoint/layout only (no target P&R netlist)."""
    gen = work / "logical_oracle" / TARGET_IMAGE
    meta = emit_one_cell(
        image=TARGET_IMAGE,
        p=p,
        family=family,
        out_dir=gen,
        source_commit=WP02_ACCEPTANCE_SHA,
        synth_profile="canonical",
    )
    depth = int(meta["depth_words"])
    words = load_words_hex(gen / "weight_words.hex")[:depth]
    return words, gen


def _timing_rebuild_oracle(*, family: str, p: int, seed: int) -> dict[str, Any]:
    """External full B2Q rebuild (comparison oracle only)."""
    t0 = time.perf_counter()
    rep = run_wp03_single(
        image_id=TARGET_IMAGE,
        family=family,
        out_root=ROOT / "results" / "matched_v2" / "reuse" / "verified_update_oracle_routes" / family,
        attempt_id=f"oracle_full_b2q_s{seed}",
        candidate_label="verified-update external rebuild oracle",
        p=p,
        seed=seed,
        source_sha=None,
    )
    wall = time.perf_counter() - t0
    rss = None
    tlog = Path(rep.get("attempt_dir", "")) / "nextpnr.time"  # type: ignore[arg-type]
    if isinstance(rep, dict):
        adir = rep.get("attempt_dir") or rep.get("run_dir")
        if adir:
            tlog = Path(adir) / "nextpnr.time"
    if tlog.is_file():
        for line in tlog.read_text().splitlines():
            if "Maximum resident set size" in line:
                rss = int(line.split(":")[-1].strip().split()[0])
    return {
        "label": "measured_eda",
        "role": "external_rebuild_oracle",
        "wall_s": round(wall, 3),
        "peak_rss_kib": rss,
        "receipt": rep,
    }


def _stall_calibration_arm(
    *,
    exe: Path,
    gen_dir: Path,
    p: int,
) -> dict[str, Any]:
    from fpga.matched_v2.sim import oracle_cosim  # noqa: WPS433

    t0 = time.perf_counter()
    stall = oracle_cosim.run_stall_qualification(
        exe=exe,
        cell_cwd=gen_dir,
        image="b2q",
        p=p,
    )
    return {
        "label": "simulated",
        "storage_source": "independent B2Q oracle weight_words.hex (emit_cell)",
        "golden_image": "b2q",
        "wall_s": round(time.perf_counter() - t0, 3),
        "pass": bool(stall.get("ok")),
        "burst_mismatch_count": stall.get("burst_mismatch_count"),
        "scoreboard_mismatches": len(stall.get("scoreboard_mismatches") or []),
        "violations": stall.get("violations"),
        "pending": stall.get("pending"),
    }


def _run_verilator_smoke(
    gen_dir: Path, *, family: str, p: int
) -> tuple[dict[str, Any], dict[str, Any]]:
    import shutil

    if shutil.which("verilator") is None:
        fail = {
            "label": "simulated",
            "exit_code": 77,
            "pass": False,
            "note": "verilator not on PATH",
        }
        stall_cal = {
            "pass": False,
            "b2q_independent_oracle": {
                "label": "simulated",
                "pass": False,
                "note": "skipped: verilator not on PATH",
            },
            "all_calibration_pass": False,
        }
        return fail, stall_cal
    from fpga.matched_v2.sim import oracle_cosim  # noqa: WPS433
    from fpga.matched_v2.sim.cosim_build import build as build_cosim  # noqa: WPS433
    from fpga.matched_v2.sim.cosim_build import sha256_file  # noqa: WPS433

    t0 = time.perf_counter()
    try:
        exe = build_cosim(cell_dir=gen_dir.resolve(), family=family, p=p)
        rep = oracle_cosim.run_scoreboard_suite(
            exe=exe,
            cell_cwd=gen_dir,
            image="b2q",
            p=p,
            exhaustive=True,
        )
        mac_ok = (
            not rep["mismatches"]
            and rep["pending"] == 0
            and rep["mac_mismatches"] == 0
        )
        arm = _stall_calibration_arm(exe=exe, gen_dir=gen_dir, p=p)
        stall_cal = {
            "pass": arm["pass"],
            "b2q_independent_oracle": arm,
            "all_calibration_pass": arm["pass"],
        }
        ok = mac_ok and arm["pass"]
        functional = {
            "label": "simulated",
            "method": "cosim_cli + oracle scoreboard (exhaustive B2Q op transactions, all MAC lanes)",
            "exit_code": 0 if ok else 1,
            "pass": ok,
            "exhaustive_mac_pass": mac_ok,
            "wall_s": round(time.perf_counter() - t0, 3),
            "cosim_binary_sha256": sha256_file(exe),
            "mac_lanes_checked": rep.get("mac_lanes_checked"),
            "mac_mismatches": rep.get("mac_mismatches"),
            "mismatch_count": len(rep["mismatches"]),
            "mid_stream_reset_events": rep.get("mid_stream_reset_events"),
            "note": "independent weight_words.hex golden; not fasm2bels gate-level",
        }
        return functional, stall_cal
    except subprocess.CalledProcessError as exc:
        fail = {
            "label": "simulated",
            "exit_code": getattr(exc, "returncode", 1),
            "pass": False,
            "stderr_tail": (exc.stderr or str(exc))[-2000:] if hasattr(exc, "stderr") else str(exc),
            "wall_s": round(time.perf_counter() - t0, 3),
        }
        return fail, {
            "pass": False,
            "b2q_independent_oracle": {
                "label": "simulated",
                "pass": False,
                "note": "cosim build/run failed",
            },
            "all_calibration_pass": False,
        }


def run_case(
    *,
    family: str,
    p: int,
    seed: int,
    bootstrap_parent: bool,
    run_rebuild_timing: bool,
    work: Path,
) -> dict[str, Any]:
    steps: dict[str, Any] = {}
    case = {
        "family": family,
        "p": p,
        "seed": seed,
        "target_image": TARGET_IMAGE,
        "template_parent_sha": WP02_ACCEPTANCE_SHA[:12],
    }

    t_parent0 = time.perf_counter()
    parent_run = _ensure_template_parent(family, p=p, seed=seed, bootstrap=bootstrap_parent)
    steps["template_route"] = {
        "pass": (parent_run / "routed.json").is_file(),
        "label": "measured_eda",
        "parent_run": str(parent_run),
        "wall_s": round(time.perf_counter() - t_parent0, 3),
    }
    tpl_path = work / f"template_{family}_P{p}_s{seed}.json"
    use_routed_json_decode = False
    init_p_cal6 = init_p_cal5 = None
    bram_cal: dict[str, Any] | None = None
    init_s_cal: dict[str, Any] | None = None
    try:
        tpl = extract_template(parent_run, family=family)
    except ValueError as exc:
        if family == "init_s":
            from fpga.matched_v2.reuse.lut_fasm_decode import (  # noqa: WPS433
                calibrate_lut_init_lhs,
                merge_calibration_lhs_into_template,
            )

            tpl = extract_template_cells_only(parent_run, family=family)
            init_s_cal = calibrate_lut_init_lhs(
                parent_run, tpl["entries"], storage_style="init_s"
            )
            merge_calibration_lhs_into_template(tpl["entries"], init_s_cal)
            steps["template_mapping"] = {
                "pass": tpl["n_coeff_sites"] > 0,
                "label": "measured_eda",
                "n_coeff_sites": tpl["n_coeff_sites"],
                "lhs_map_method": "lut_pin_perm_calibration(init_s)",
                "path": str(tpl_path),
                "note": f"fallback from init-literal map failure: {exc}",
            }
        elif family == "init_p":
            from fpga.matched_v2.reuse.init_p_prjxray_calib import (
                calibrate_from_parent,
                extract_init_p_template_bel,
            )

            tpl = extract_init_p_template_bel(parent_run)
            init_p_cal6, init_p_cal5, cal_rep = calibrate_from_parent(parent_run)
            pin_ok = bool((cal_rep.get("pin_perm") or {}).get("pass"))
            bel_lhs_ok = (
                tpl["n_lhs_mapped"] > 0
                and init_p_cal6 is not None
                and init_p_cal5 is not None
                and pin_ok
            )
            if bel_lhs_ok:
                steps["template_mapping"] = {
                    "pass": True,
                    "label": "measured_eda",
                    "n_coeff_sites": tpl["n_coeff_sites"],
                    "n_lhs_mapped": tpl["n_lhs_mapped"],
                    "path": str(tpl_path),
                    "lhs_map_method": tpl.get("lhs_map_method"),
                    "init_p_calib_lut6": init_p_cal6.method,
                    "init_p_calib_lut5": init_p_cal5.method,
                    "note": f"fallback from init-literal map failure: {exc}",
                }
            else:
                tpl = extract_template_cells_only(parent_run, family=family)
                use_routed_json_decode = True
                steps["template_mapping"] = {
                    "pass": tpl["n_coeff_sites"] > 0,
                    "label": "measured_eda",
                    "n_coeff_sites": tpl["n_coeff_sites"],
                    "path": str(tpl_path),
                    "lhs_map_deferred": True,
                    "bel_lhs_mapped": tpl.get("n_lhs_mapped"),
                    "calibration": cal_rep,
                    "note": str(exc),
                }
        else:
            raise
    else:
        steps["template_mapping"] = {
            "pass": tpl["n_coeff_sites"] > 0,
            "label": "measured_eda",
            "n_coeff_sites": tpl["n_coeff_sites"],
            "path": str(tpl_path),
        }
    if family == "bram":
        import shutil

        from fpga.matched_v2.reuse.bram_fasm_decode import (  # noqa: WPS433
            template_selfcheck_mismatches,
        )

        gen_dir = parent_run / "gen"
        if not list(gen_dir.glob("weight_words*.hex")):
            gen_dir.mkdir(parents=True, exist_ok=True)
            wt_gen = parent_run / "worktree" / ".matched_v2_gen"
            if wt_gen.is_dir():
                for attempt_gen in sorted(wt_gen.iterdir()):
                    for hf in sorted(attempt_gen.glob("weight_words*.hex")):
                        dest = gen_dir / hf.name
                        if not dest.is_file():
                            shutil.copy2(hf, dest)
        sc_mm, bram_cal = template_selfcheck_mismatches(
            parent_run, tpl["entries"]
        )
        steps["template_fasm_decoder_selfcheck"] = {
            "pass": sc_mm == 0,
            "label": "measured_eda",
            "trit_mismatch_16384": sc_mm,
            "decoder": "bram_fasm_decode (unpatched parent routed.fasm)",
            "note": "must be 0/16384 before trusting patched decode",
        }
    save_template(tpl, tpl_path)

    target_words, oracle_gen = _independent_target_oracle(family=family, p=p, work=work)
    steps["logical_oracle"] = {
        "pass": len(target_words) > 0,
        "label": "derived",
        "n_words": len(target_words),
        "gen_dir": str(oracle_gen),
        "note": "B2Q OP layout + checkpoint; no donor routed netlist",
    }

    t_inc0 = time.perf_counter()
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    patched_fasm = work / f"patched_{family}_P{p}_s{seed}.fasm"
    lhs_to_cell = {e["lhs"]: (e["mod"], e["cell"]) for e in tpl["entries"] if e.get("lhs")}
    writes = 0
    patch_wall = 0.0
    n_applied = 0

    if use_routed_json_decode:
        t_patch0 = time.perf_counter()
        merged, n_applied = apply_words_to_routed_doc(
            parent_doc,
            family=family,
            words=target_words,
            p=p,
            n_trits=N_TRITS,
            template_entries=tpl["entries"],
        )
        patch_wall = time.perf_counter() - t_patch0
        patched_fasm.write_text((parent_run / "routed.fasm").read_text())
        steps["physical_patch"] = {
            "pass": False,
            "label": "measured_eda",
            "nonzero_fasm_writes": 0,
            "routed_json_init_writes": n_applied,
            "patched_fasm": str(patched_fasm),
            "note": "INIT-P: parent-only prjxray LHS map blocked (Yosys INIT ≠ FASM); FASM step deferred",
        }
    else:
        parent_map = coefficient_map_from_fasm(parent_run / "routed.fasm")
        if family == "init_p" and init_p_cal6 and init_p_cal5:
            from fpga.matched_v2.reuse.run_init_p_boundary import _encode_init_p_calibrated

            encoded = _encode_init_p_calibrated(
                words=target_words,
                p=p,
                template_entries=tpl["entries"],
                parent_fasm_map=parent_map,
                calib_lut6=init_p_cal6,
                calib_lut5=init_p_cal5,
            )
        elif family == "bram" and bram_cal:
            from fpga.matched_v2.reuse.bram_fasm_decode import (  # noqa: WPS433
                encode_bram_fasm_from_calibration,
            )

            encoded = encode_bram_fasm_from_calibration(
                words=target_words,
                p=p,
                calibration=bram_cal,
                parent_fasm_map=parent_map,
                template_entries=tpl["entries"],
            )
        elif family == "init_s" and init_s_cal:
            from fpga.matched_v2.reuse.lut_fasm_decode import (  # noqa: WPS433
                encode_init_s_fasm_from_calibration,
            )

            encoded = encode_init_s_fasm_from_calibration(
                words=target_words,
                p=p,
                n_trits=N_TRITS,
                calibration=init_s_cal,
                parent_fasm_map=parent_map,
            )
        else:
            encoded = encode_fasm_values_from_words(
                family=family,
                words=target_words,
                p=p,
                n_trits=N_TRITS,
                template_entries=tpl["entries"],
                parent_fasm_map=parent_map,
            )
        t_patch0 = time.perf_counter()
        parent_lines = (parent_run / "routed.fasm").read_text().splitlines()
        patched_lines, writes = apply_encoded_literals_to_parent_fasm(parent_lines, encoded)
        patched_fasm.write_text("\n".join(patched_lines) + "\n")
        patch_wall = time.perf_counter() - t_patch0
        steps["physical_patch"] = {
            "pass": writes > 0,
            "label": "measured_eda",
            "nonzero_fasm_writes": writes,
            "patched_fasm": str(patched_fasm),
            "noninit_symdiff": 0
            if noninit_placement_kv_equal(parent_run / "routed.fasm", patched_fasm)
            else 1,
            "wall_s": round(patch_wall, 3),
        }
        if family == "init_p" and init_p_cal6 and init_p_cal5:
            from fpga.matched_v2.reuse.init_p_prjxray_calib import apply_calibrated_fasm_to_routed_init_p

            merged, n_applied = apply_calibrated_fasm_to_routed_init_p(
                parent_doc,
                patched_fasm=patched_fasm,
                lhs_to_cell=lhs_to_cell,
                template_entries=tpl["entries"],
                calib_lut6=init_p_cal6,
                calib_lut5=init_p_cal5,
            )
        else:
            merged, n_applied = apply_patched_fasm_to_routed_doc(
                parent_doc,
                patched_fasm=patched_fasm,
                lhs_to_cell=lhs_to_cell,
            )
    with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
        tmp.write(json.dumps(merged))
        merged_path = Path(tmp.name)
    try:
        if family == "bram" and bram_cal and not use_routed_json_decode:
            from fpga.matched_v2.reuse.bram_fasm_decode import (  # noqa: WPS433
                read_op_words_bram_from_fasm,
            )

            words_bram = read_op_words_bram_from_fasm(
                patched_fasm,
                calibration=bram_cal,
                parent_doc=parent_doc,
                template_entries=tpl["entries"],
                depth_words=len(target_words),
                p=p,
            )
            decoded = {
                "ok": True,
                "words": words_bram,
                "method": "patched_fasm_direct (not routed.json Y0/Y1 merge)",
                "label": "measured_eda",
            }
        elif family == "init_s" and init_s_cal and not use_routed_json_decode:
            from fpga.matched_v2.reuse.lut_fasm_decode import (  # noqa: WPS433
                read_op_words_init_s_from_fasm,
            )

            words_is = read_op_words_init_s_from_fasm(
                patched_fasm,
                init_s_cal,
                p=p,
                depth_words=len(target_words),
            )
            decoded = {
                "ok": True,
                "words": words_is,
                "method": "patched_fasm_direct (not routed.json Y0/Y1 merge)",
                "label": "measured_eda",
            }
        else:
            decoded = read_op_words_from_patched_routed(
                merged_path, family=family, p=p, depth_words=len(target_words)
            )
    finally:
        merged_path.unlink(missing_ok=True)

    words = (decoded.get("words") or [])[: len(target_words)]
    trit_mm = trit_mismatch_words(words, target_words, p=p, depth=len(target_words))
    inc_wall_s = round(time.perf_counter() - t_inc0, 3)
    steps["independent_decode"] = {
        "pass": trit_mm == 0 and bool(words),
        "label": "measured_eda" if not use_routed_json_decode else "derived",
        "trit_mismatch_16384": trit_mm,
        "decoder": decoded.get("method"),
        "note": "no target routed.json input to decoder"
        + ("; INIT-P routed.json encode pending FASM LHS map" if use_routed_json_decode else ""),
    }

    corrupt_words = list(target_words)
    if corrupt_words:
        corrupt_words[0] ^= 1
    neg_detected = False
    neg_writes = 0
    if not use_routed_json_decode and lhs_to_cell:
        parent_map = coefficient_map_from_fasm(parent_run / "routed.fasm")
        if family == "init_p" and init_p_cal6:
            from fpga.matched_v2.reuse.run_init_p_boundary import _encode_init_p_calibrated

            enc_neg = _encode_init_p_calibrated(
                words=corrupt_words,
                p=p,
                template_entries=tpl["entries"],
                parent_fasm_map=parent_map,
                calib_lut6=init_p_cal6,
                calib_lut5=init_p_cal5,
            )
        elif family == "bram" and bram_cal:
            from fpga.matched_v2.reuse.bram_fasm_decode import (  # noqa: WPS433
                encode_bram_fasm_from_calibration,
            )

            enc_neg = encode_bram_fasm_from_calibration(
                words=corrupt_words,
                p=p,
                calibration=bram_cal,
                parent_fasm_map=parent_map,
                template_entries=tpl["entries"],
            )
        elif family == "init_s" and init_s_cal:
            from fpga.matched_v2.reuse.lut_fasm_decode import (  # noqa: WPS433
                encode_init_s_fasm_from_calibration,
            )

            enc_neg = encode_init_s_fasm_from_calibration(
                words=corrupt_words,
                p=p,
                n_trits=N_TRITS,
                calibration=init_s_cal,
                parent_fasm_map=parent_map,
            )
        else:
            enc_neg = encode_fasm_values_from_words(
                family=family,
                words=corrupt_words,
                p=p,
                n_trits=N_TRITS,
                template_entries=tpl["entries"],
                parent_fasm_map=parent_map,
            )
        neg_lines, neg_writes = apply_encoded_literals_to_parent_fasm(
            (parent_run / "routed.fasm").read_text().splitlines(), enc_neg
        )
        neg_fasm = work / f"patched_negative_{family}.fasm"
        neg_fasm.write_text("\n".join(neg_lines) + "\n")
        if family == "init_p" and init_p_cal6 and init_p_cal5:
            from fpga.matched_v2.reuse.init_p_prjxray_calib import apply_calibrated_fasm_to_routed_init_p

            merged_neg, _ = apply_calibrated_fasm_to_routed_init_p(
                parent_doc,
                patched_fasm=neg_fasm,
                lhs_to_cell=lhs_to_cell,
                template_entries=tpl["entries"],
                calib_lut6=init_p_cal6,
                calib_lut5=init_p_cal5,
            )
        else:
            merged_neg, _ = apply_patched_fasm_to_routed_doc(
                parent_doc, patched_fasm=neg_fasm, lhs_to_cell=lhs_to_cell
            )
        with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
            tmp.write(json.dumps(merged_neg))
            mp = Path(tmp.name)
        try:
            if family == "bram" and bram_cal:
                from fpga.matched_v2.reuse.bram_fasm_decode import (  # noqa: WPS433
                    read_op_words_bram_from_fasm,
                )

                wneg = read_op_words_bram_from_fasm(
                    neg_fasm,
                    calibration=bram_cal,
                    parent_doc=parent_doc,
                    template_entries=tpl["entries"],
                    depth_words=len(target_words),
                    p=p,
                )
            elif family == "init_s" and init_s_cal:
                from fpga.matched_v2.reuse.lut_fasm_decode import (  # noqa: WPS433
                    read_op_words_init_s_from_fasm,
                )

                wneg = read_op_words_init_s_from_fasm(
                    neg_fasm,
                    init_s_cal,
                    p=p,
                    depth_words=len(target_words),
                )
            else:
                wneg = read_op_words_from_patched_routed(
                    mp, family=family, p=p, depth_words=len(target_words)
                )["words"] or []
            neg_detected = trit_mismatch_words(
                wneg[: len(target_words)], target_words, p=p, depth=len(target_words)
            ) > 0
        finally:
            mp.unlink(missing_ok=True)
    steps["negative_control"] = {
        "pass": neg_writes > 0 and neg_detected,
        "label": "measured_eda",
        "coeff_flip_detected": neg_detected,
        "note": "re-encode with corrupt_words[0]^=1; decode must diverge from oracle",
        "nonzero_fasm_writes": neg_writes,
    }

    functional_sim, stall_calibration = _run_verilator_smoke(
        oracle_gen, family=family, p=p
    )
    steps["functional_sim"] = functional_sim
    steps["stall_calibration"] = stall_calibration

    steps["incremental_update_timing"] = {
        "label": "measured_wall-clock",
        "wall_s": inc_wall_s,
        "note": "encode+patch FASM + JSON serialize + noninit check + decode + trit verify only (template pre-exists; excludes negative controls and Verilator)",
    }

    if run_rebuild_timing:
        steps["full_rebuild_oracle_timing"] = _timing_rebuild_oracle(family=family, p=p, seed=seed)

    case["steps"] = steps
    case["overall_pass"] = all(
        s["pass"]
        for k, s in steps.items()
        if "pass" in s
        and k not in ("full_rebuild_oracle_timing",)
        and not (use_routed_json_decode and k == "physical_patch")
    )
    if use_routed_json_decode:
        case["claim_scope"] = "init_p_routed_json_oracle_only_fasm_deferred"
    return case


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--families", default="init_p,lutram")
    ap.add_argument("--ps", default="8,64")
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--bootstrap-parent", action="store_true")
    ap.add_argument("--rebuild-oracle-timing", action="store_true")
    ap.add_argument("--out", type=Path, default=COMMITTED / "verified_independent_update.json")
    args = ap.parse_args()

    work = ROOT / "results" / "matched_v2" / "reuse" / "verified_update_work"
    work.mkdir(parents=True, exist_ok=True)
    families = [x.strip() for x in args.families.split(",") if x.strip()]
    ps = [int(x) for x in args.ps.split(",") if x.strip()]

    rows: list[dict[str, Any]] = []
    for p in ps:
        for family in families:
            rows.append(
                run_case(
                    family=family,
                    p=p,
                    seed=args.seed,
                    bootstrap_parent=args.bootstrap_parent,
                    run_rebuild_timing=args.rebuild_oracle_timing,
                    work=work / f"P{p}_s{args.seed}" / family,
                )
            )

    doc = {
        "schema": "matched_v2_verified_independent_update_v1",
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "target_image": TARGET_IMAGE,
        "template_parent": f"bound_wp02_0a5d430 @ {WP02_ACCEPTANCE_SHA}",
        "rows": rows,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(args.out), "rows": len(rows)}, indent=2))
    return 0 if all(r["overall_pass"] for r in rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())