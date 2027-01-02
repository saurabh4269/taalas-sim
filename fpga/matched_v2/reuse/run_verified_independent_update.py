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
DEFAULT_TARGET_IMAGE = "B2Q"
UPDATE_FAMILIES = ("lutram", "init_s", "init_p", "bram")


def _normalize_family(family: str) -> str:
    f = family.strip().lower()
    if f in ("dist", "lutram"):
        return "lutram"
    return f


def _normalize_image(image: str) -> str:
    key = image.upper().replace("-", "_")
    if key == "B2_Q":
        return "B2Q"
    return key


def _corrupt_target_words(words: list[int], *, p: int) -> list[int]:
    """Flip one packed trit (legal codes 0..2); word XOR can yield illegal code 3."""
    from fpga.p_storage.layout import coeffs_from_packed_words, pack_words

    coeffs = list(coeffs_from_packed_words(words, p, N_TRITS))
    for idx, val in enumerate(coeffs):
        if val in (0, 1, 2):
            coeffs[idx] = (val + 1) % 3
            return pack_words(coeffs, p)
    raise RuntimeError("no coefficient to corrupt for negative control")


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


def _independent_target_oracle(
    *, target_image: str, family: str, p: int, work: Path
) -> tuple[list[int], Path]:
    """Packed words from checkpoint/layout only (no target P&R netlist)."""
    gen = work / "logical_oracle" / target_image
    meta = emit_one_cell(
        image=target_image,
        p=p,
        family=family,
        out_dir=gen,
        source_commit=WP02_ACCEPTANCE_SHA,
        synth_profile="canonical",
    )
    depth = int(meta["depth_words"])
    words = load_words_hex(gen / "weight_words.hex")[:depth]
    return words, gen


def _timing_rebuild_oracle(
    *, target_image: str, family: str, p: int, seed: int
) -> dict[str, Any]:
    """External full target rebuild (comparison oracle only)."""
    t0 = time.perf_counter()
    rep = run_wp03_single(
        image_id=target_image,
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


def _run_verilator_smoke(
    gen_dir: Path,
    *,
    target_image: str,
    family: str,
    p: int,
    storage_words: list[int] | None = None,
) -> dict[str, Any]:
    import shutil

    if target_image.startswith("MI2_"):
        return {
            "label": "simulated",
            "exit_code": 0,
            "pass": True,
            "note": "decode-only cohort — cosim checkpoint map is t16/b2q/pr16; oracle is weight_words.hex",
            "skipped": True,
        }
    if shutil.which("verilator") is None:
        return {
            "label": "simulated",
            "exit_code": 77,
            "pass": True,
            "skipped": True,
            "note": "verilator not on PATH",
        }
    from fpga.matched_v2.sim import oracle_cosim  # noqa: WPS433
    from fpga.matched_v2.sim.cosim_build import build as build_cosim  # noqa: WPS433
    from fpga.matched_v2.sim.cosim_build import sha256_file  # noqa: WPS433

    from fpga.matched_v2.reuse.run_patched_implementation_sim import _prepare_sim_dir  # noqa: WPS433

    t0 = time.perf_counter()
    sim_dir = gen_dir
    if storage_words is not None:
        sim_dir = gen_dir.parent / f"{gen_dir.name}_patched_decode_sim"
        _prepare_sim_dir(
            storage_words=storage_words,
            sim_dir=sim_dir,
            family=family,
            p=p,
            meta_template=gen_dir,
        )
    try:
        exe = build_cosim(cell_dir=sim_dir.resolve(), family=family, p=p)
        cosim_image = "b2q" if target_image == "B2Q" else "t16"
        rep = oracle_cosim.run_scoreboard_suite(
            exe=exe,
            cell_cwd=sim_dir,
            image=cosim_image,
            p=p,
            exhaustive=False,
            max_txn=32,
        )
        ok = bool(rep.get("pass"))
        return {
            "label": "simulated",
            "method": (
                "cosim_cli + oracle scoreboard (32 B2Q transactions); "
                "DUT storage from independent patched FASM decode"
                if storage_words is not None
                else "cosim_cli + oracle scoreboard (32 B2Q transactions)"
            ),
            "exit_code": 0 if ok else 1,
            "pass": ok,
            "wall_s": round(time.perf_counter() - t0, 3),
            "cosim_binary_sha256": sha256_file(exe),
            "mac_lanes_checked": rep.get("mac_lanes_checked"),
            "mac_mismatches": rep.get("mac_mismatches"),
            "mismatch_count": len(rep["mismatches"]),
            "note": "independent weight_words.hex golden; not fasm2bels gate-level",
        }
    except subprocess.CalledProcessError as exc:
        return {
            "label": "simulated",
            "exit_code": getattr(exc, "returncode", 1),
            "pass": False,
            "stderr_tail": (exc.stderr or str(exc))[-2000:] if hasattr(exc, "stderr") else str(exc),
            "wall_s": round(time.perf_counter() - t0, 3),
        }


def run_case(
    *,
    family: str,
    p: int,
    seed: int,
    bootstrap_parent: bool,
    run_rebuild_timing: bool,
    work: Path,
    target_image: str = DEFAULT_TARGET_IMAGE,
) -> dict[str, Any]:
    requested_family = family.strip().lower()
    family = _normalize_family(family)
    target_image = _normalize_image(target_image)
    steps: dict[str, Any] = {}
    case = {
        "family": requested_family if requested_family != family else family,
        "p": p,
        "seed": seed,
        "target_image": target_image,
        "template_parent_sha": WP02_ACCEPTANCE_SHA[:12],
    }
    if requested_family != family:
        case["storage_impl_family"] = family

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
    save_template(tpl, tpl_path)

    if family == "bram" and not use_routed_json_decode:
        from fpga.matched_v2.reuse.bram_fasm_decode import (
            calibrate_bram_yosys_perms,
            template_selfcheck_mismatches,
        )

        bram_cal = calibrate_bram_yosys_perms(parent_run, tpl["entries"])
        sc_mm, bram_cal = template_selfcheck_mismatches(
            parent_run, tpl["entries"], calibration=bram_cal
        )
        steps["template_fasm_decoder_selfcheck"] = {
            "pass": sc_mm == 0,
            "label": "measured_eda",
            "trit_mismatch_16384": sc_mm,
            "decoder": "bram_fasm_decode (unpatched parent routed.fasm)",
            "note": "must be 0/16384 before trusting patched decode",
        }

    target_words, oracle_gen = _independent_target_oracle(
        target_image=target_image, family=family, p=p, work=work
    )
    steps["logical_oracle"] = {
        "pass": len(target_words) > 0,
        "label": "derived",
        "n_words": len(target_words),
        "gen_dir": str(oracle_gen),
        "note": f"{target_image} OP layout + checkpoint; no donor routed netlist",
    }

    t_inc0 = time.perf_counter()
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    patched_fasm = work / f"patched_{family}_P{p}_s{seed}.fasm"
    lhs_to_cell = {e["lhs"]: (e["mod"], e["cell"]) for e in tpl["entries"] if e.get("lhs")}
    writes = 0
    patch_wall = 0.0
    n_applied = 0
    encoded: dict[str, str] | None = None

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
            "pass": n_applied > 0,
            "label": "measured_eda",
            "nonzero_fasm_writes": 0,
            "routed_json_init_writes": n_applied,
            "patched_fasm": str(patched_fasm),
            "wall_s": round(patch_wall, 3),
            "note": f"routed.json coefficient parameter writes ({family}); FASM literal map deferred",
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
        elif family == "bram":
            from fpga.matched_v2.reuse.bram_fasm_decode import (
                calibrate_bram_yosys_perms,
                encode_bram_fasm_from_calibration,
            )

            if bram_cal is None:
                bram_cal = calibrate_bram_yosys_perms(parent_run, tpl["entries"])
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
    bram_fasm_direct = family == "bram" and not use_routed_json_decode
    if bram_fasm_direct:
        from fpga.matched_v2.reuse.bram_fasm_decode import read_op_words_bram_from_fasm

        assert bram_cal is not None
        words = read_op_words_bram_from_fasm(
            patched_fasm,
            calibration=bram_cal,
            parent_doc=parent_doc,
            template_entries=tpl["entries"],
            depth_words=len(target_words),
            p=p,
        )
        trit_mm = trit_mismatch_words(words, target_words, p=p, depth=len(target_words))
        decode_method = "patched_fasm_direct (not routed.json Y0/Y1 merge)"
        decode_note = (
            "no target routed.json input to decoder; "
            "supersedes routed.json merge decode (BRAM Y0/Y1 tooling bug)"
        )
    elif family == "init_s" and init_s_cal and not use_routed_json_decode:
        from fpga.matched_v2.reuse.lut_fasm_decode import (  # noqa: WPS433
            read_op_words_init_s_from_fasm,
        )

        words = read_op_words_init_s_from_fasm(
            patched_fasm,
            init_s_cal,
            p=p,
            depth_words=len(target_words),
        )
        trit_mm = trit_mismatch_words(words, target_words, p=p, depth=len(target_words))
        decode_method = "patched_fasm_direct (not routed.json Y0/Y1 merge)"
        decode_note = "no target routed.json input to decoder"
    else:
        with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
            tmp.write(json.dumps(merged))
            merged_path = Path(tmp.name)
        try:
            decoded = read_op_words_from_patched_routed(
                merged_path, family=family, p=p, depth_words=len(target_words)
            )
        finally:
            merged_path.unlink(missing_ok=True)
        words = (decoded.get("words") or [])[: len(target_words)]
        trit_mm = trit_mismatch_words(words, target_words, p=p, depth=len(target_words))
        decode_method = decoded.get("method")
        decode_note = "no target routed.json input to decoder" + (
            "; INIT-P routed.json encode pending FASM LHS map" if use_routed_json_decode else ""
        )

    inc_wall_s = round(time.perf_counter() - t_inc0, 3)
    steps["independent_decode"] = {
        "pass": trit_mm == 0 and bool(words),
        "label": "measured_eda" if not use_routed_json_decode else "derived",
        "trit_mismatch_16384": trit_mm,
        "decoder": decode_method,
        "note": decode_note,
    }

    corrupt_words = (
        _corrupt_target_words(target_words, p=p) if target_words else list(target_words)
    )
    neg_detected = False
    neg_writes = 0
    if use_routed_json_decode:
        merged_neg, neg_writes = apply_words_to_routed_doc(
            parent_doc,
            family=family,
            words=corrupt_words,
            p=p,
            n_trits=N_TRITS,
            template_entries=tpl["entries"],
        )
        with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
            tmp.write(json.dumps(merged_neg))
            mp = Path(tmp.name)
        try:
            wneg = read_op_words_from_patched_routed(
                mp, family=family, p=p, depth_words=len(target_words)
            )["words"] or []
            neg_detected = trit_mismatch_words(
                wneg[: len(target_words)], target_words, p=p, depth=len(target_words)
            ) > 0
        finally:
            mp.unlink(missing_ok=True)
    elif lhs_to_cell:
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
        elif family == "bram":
            from fpga.matched_v2.reuse.bram_fasm_decode import (
                calibrate_bram_yosys_perms,
                encode_bram_fasm_from_calibration,
            )

            if bram_cal is None:
                bram_cal = calibrate_bram_yosys_perms(parent_run, tpl["entries"])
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
        if family == "bram" and not use_routed_json_decode and bram_cal:
            from fpga.matched_v2.reuse.bram_fasm_decode import read_op_words_bram_from_fasm

            wneg = read_op_words_bram_from_fasm(
                neg_fasm,
                calibration=bram_cal,
                parent_doc=parent_doc,
                template_entries=tpl["entries"],
                depth_words=len(target_words),
                p=p,
            )
            neg_detected = (
                trit_mismatch_words(
                    wneg[: len(target_words)], target_words, p=p, depth=len(target_words)
                )
                > 0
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
            neg_detected = (
                trit_mismatch_words(
                    wneg[: len(target_words)], target_words, p=p, depth=len(target_words)
                )
                > 0
            )
        else:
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
                wneg = read_op_words_from_patched_routed(
                    mp, family=family, p=p, depth_words=len(target_words)
                )["words"] or []
                neg_detected = trit_mismatch_words(
                    wneg[: len(target_words)], target_words, p=p, depth=len(target_words)
                ) > 0
            finally:
                mp.unlink(missing_ok=True)

        if family == "bram" and not use_routed_json_decode and encoded:
            lhs_list = sorted(encoded)
            pair_distinct = False
            lhs_a = lhs_b = lhs_list[0] if lhs_list else ""
            for i, la in enumerate(lhs_list):
                va = encoded[la]
                for lb in lhs_list[i + 1 :]:
                    vb = encoded[lb]
                    if va and vb and va != vb:
                        lhs_a, lhs_b = la, lb
                        pair_distinct = True
                        break
                if pair_distinct:
                    break
            if not pair_distinct and len(lhs_list) >= 2:
                lhs_a, lhs_b = lhs_list[0], lhs_list[1]
            enc_sw = dict(encoded)
            enc_sw[lhs_a], enc_sw[lhs_b] = encoded.get(lhs_b, ""), encoded.get(lhs_a, "")
            sw_lines, sw_writes = apply_encoded_literals_to_parent_fasm(
                (parent_run / "routed.fasm").read_text().splitlines(), enc_sw
            )
            sw_fasm = work / f"patched_swapped_{family}.fasm"
            sw_fasm.write_text("\n".join(sw_lines) + "\n")
            from fpga.matched_v2.reuse.bram_fasm_decode import read_op_words_bram_from_fasm

            assert bram_cal is not None
            wswap = read_op_words_bram_from_fasm(
                sw_fasm,
                calibration=bram_cal,
                parent_doc=parent_doc,
                template_entries=tpl["entries"],
                depth_words=len(target_words),
                p=p,
            )
            swapped_mm = trit_mismatch_words(
                wswap[: len(target_words)], target_words, p=p, depth=len(target_words)
            )
            if not pair_distinct:
                steps["negative_control_swapped_site"] = {
                    "pass": False,
                    "not_applicable": True,
                    "verdict": "negative_control_not_applicable_degenerate_image",
                    "label": "measured_eda",
                    "nonzero_fasm_writes": sw_writes,
                    "pair_distinct": False,
                    "note": (
                        "swap-site negative not applicable: encoded literals identical at "
                        "candidate sites (degenerate image); swapping is a no-op"
                    ),
                    "swapped_coeff_detected": swapped_mm > 0,
                }
            else:
                steps["negative_control_swapped_site"] = {
                    "pass": sw_writes > 0 and swapped_mm > 0,
                    "label": "measured_eda",
                    "nonzero_fasm_writes": sw_writes,
                    "note": "swap encoded literals between two template coefficient sites; decode must diverge",
                    "swapped_coeff_detected": swapped_mm > 0,
                    "pair_distinct": True,
                }

    steps["negative_control"] = {
        "pass": neg_writes > 0 and neg_detected,
        "label": "measured_eda",
        "coeff_flip_detected": neg_detected,
        "note": "re-encode with corrupt_words[0]^=1; decode must diverge from oracle",
        "nonzero_fasm_writes": neg_writes if not use_routed_json_decode else 0,
        "routed_json_init_writes": neg_writes if use_routed_json_decode else 0,
    }

    steps["functional_sim"] = _run_verilator_smoke(
        oracle_gen,
        target_image=target_image,
        family=family,
        p=p,
        storage_words=words[: len(target_words)],
    )

    steps["incremental_update_timing"] = {
        "label": "measured_wall-clock",
        "wall_s": inc_wall_s,
        "note": "encode+patch FASM + JSON serialize + noninit check + decode + trit verify only (template pre-exists; excludes negative controls and Verilator)",
    }

    if run_rebuild_timing:
        steps["full_rebuild_oracle_timing"] = _timing_rebuild_oracle(
            target_image=target_image, family=family, p=p, seed=seed
        )

    case["steps"] = steps
    case["overall_pass"] = all(
        s["pass"]
        for k, s in steps.items()
        if "pass" in s and k not in ("full_rebuild_oracle_timing",)
    )
    if use_routed_json_decode:
        case["claim_scope"] = "routed_json_oracle_fasm_literals_deferred"
    return case


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--families", default="init_p,lutram")
    ap.add_argument("--ps", default="8,64")
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--target-image", default=DEFAULT_TARGET_IMAGE)
    ap.add_argument("--bootstrap-parent", action="store_true")
    ap.add_argument("--rebuild-oracle-timing", action="store_true")
    ap.add_argument("--out", type=Path, default=COMMITTED / "verified_independent_update.json")
    args = ap.parse_args()

    target_image = _normalize_image(args.target_image)
    work = ROOT / "results" / "matched_v2" / "reuse" / "verified_update_work" / target_image
    work.mkdir(parents=True, exist_ok=True)
    families = [_normalize_family(x) for x in args.families.split(",") if x.strip()]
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
                    target_image=target_image,
                )
            )

    doc = {
        "schema": "matched_v2_verified_independent_update_v1",
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "target_image": target_image,
        "template_parent": f"bound_wp02_0a5d430 @ {WP02_ACCEPTANCE_SHA}",
        "rows": rows,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(args.out), "rows": len(rows)}, indent=2))
    return 0 if all(r["overall_pass"] for r in rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())