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
from fpga.matched_v2.reuse.bram_fasm_decode import (  # noqa: E402
    calibrate_bram_yosys_perms,
    encode_bram_fasm_from_calibration,
    load_calibration as load_bram_calibration,
    read_op_words_bram_from_fasm,
    save_calibration as save_bram_calibration,
)
from fpga.matched_v2.reuse.lut_fasm_decode import (  # noqa: E402
    calibrate_lut_init_lhs,
    encode_init_s_fasm_from_calibration,
    load_calibration as load_lut_calibration,
    merge_calibration_lhs_into_template,
    read_op_words_init_s_from_fasm,
    save_calibration as save_lut_calibration,
)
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


def _run_verilator_smoke(gen_dir: Path, *, family: str, p: int) -> dict[str, Any]:
    proc = subprocess.run(
        [
            sys.executable,
            "-m",
            "fpga.matched_v2.sim.run_verilator",
            "--cell-dir",
            str(gen_dir),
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
    return {
        "label": "simulated",
        "exit_code": proc.returncode,
        "pass": proc.returncode == 0,
        "note": "RTL+independent weight_words.hex golden (not fasm2bels); smoke 32 vectors",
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
    try:
        tpl = extract_template(parent_run, family=family)
    except ValueError as exc:
        if family not in ("init_p", "init_s"):
            raise
        tpl = extract_template_cells_only(parent_run, family=family)
        use_routed_json_decode = True
        steps["template_mapping"] = {
            "pass": tpl["n_coeff_sites"] > 0,
            "label": "measured_eda",
            "n_coeff_sites": tpl["n_coeff_sites"],
            "path": str(tpl_path),
            "lhs_map_deferred": True,
            "note": str(exc),
        }
    else:
        steps["template_mapping"] = {
            "pass": tpl["n_coeff_sites"] > 0,
            "label": "measured_eda",
            "n_coeff_sites": tpl["n_coeff_sites"],
            "path": str(tpl_path),
        }
    save_template(tpl, tpl_path)

    bram_fasm_cal: dict[str, Any] | None = None
    init_s_fasm_cal: dict[str, Any] | None = None
    fasm_direct_decode = family in ("bram", "init_s")
    parent_depth = len(load_words_hex(parent_run / "gen" / f"weight_words_P{p}.hex"))
    if family == "bram":
        bram_cal_path = work / f"bram_fasm_calibration_P{p}_s{seed}.json"
        bram_fasm_cal = (
            load_bram_calibration(bram_cal_path)
            if bram_cal_path.is_file()
            else calibrate_bram_yosys_perms(parent_run, tpl["entries"])
        )
        save_bram_calibration(bram_fasm_cal, bram_cal_path)
        ref_parent = load_words_hex(parent_run / "gen" / f"weight_words_P{p}.hex")
        parent_doc_pre = json.loads((parent_run / "routed.json").read_text())
        w_unpatched = read_op_words_bram_from_fasm(
            parent_run / "routed.fasm",
            template_entries=tpl["entries"],
            calibration=bram_fasm_cal,
            parent_doc=parent_doc_pre,
            depth_words=parent_depth,
            p=p,
        )
        mm_tpl = trit_mismatch_words(w_unpatched, ref_parent, p=p, depth=parent_depth)
        steps["template_fasm_decoder_selfcheck"] = {
            "pass": mm_tpl == 0,
            "label": "measured_eda",
            "trit_mismatch_16384": mm_tpl,
            "decoder": "bram_fasm_decode (unpatched parent routed.fasm)",
            "note": "must be 0/16384 before trusting patched decode",
        }
    elif family == "init_s":
        lut_cal_path = work / f"init_s_fasm_calibration_P{p}_s{seed}.json"
        init_s_fasm_cal = (
            load_lut_calibration(lut_cal_path)
            if lut_cal_path.is_file()
            else calibrate_lut_init_lhs(parent_run, tpl["entries"], storage_style="init_s")
        )
        save_lut_calibration(init_s_fasm_cal, lut_cal_path)
        ref_parent = load_words_hex(parent_run / "gen" / f"weight_words_P{p}.hex")
        w_unpatched = read_op_words_init_s_from_fasm(
            parent_run / "routed.fasm", init_s_fasm_cal, p=p, depth_words=parent_depth
        )
        mm_tpl = trit_mismatch_words(w_unpatched, ref_parent, p=p, depth=parent_depth)
        steps["template_fasm_decoder_selfcheck"] = {
            "pass": mm_tpl == 0,
            "label": "measured_eda",
            "trit_mismatch_16384": mm_tpl,
            "decoder": "lut_fasm_decode (unpatched parent routed.fasm)",
            "note": "must be 0/16384 before trusting patched decode",
        }
        if mm_tpl == 0:
            merge_calibration_lhs_into_template(tpl["entries"], init_s_fasm_cal)
            use_routed_json_decode = False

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
            "note": f"{family.upper()}: parent-only prjxray LHS map blocked (Yosys INIT ≠ FASM); FASM step deferred",
        }
        lhs_to_cell: dict[str, tuple[str, str, dict[str, Any]]] = {}
    else:
        parent_map = coefficient_map_from_fasm(parent_run / "routed.fasm")

        def _encode_words(wlist: list[int]) -> dict[str, str]:
            if family == "bram" and bram_fasm_cal is not None:
                return encode_bram_fasm_from_calibration(
                    words=wlist,
                    p=p,
                    template_entries=tpl["entries"],
                    calibration=bram_fasm_cal,
                    parent_fasm_map=parent_map,
                )
            if family == "init_s" and init_s_fasm_cal is not None:
                return encode_init_s_fasm_from_calibration(
                    words=wlist,
                    p=p,
                    n_trits=N_TRITS,
                    calibration=init_s_fasm_cal,
                    parent_fasm_map=parent_map,
                )
            return encode_fasm_values_from_words(
                family=family,
                words=wlist,
                p=p,
                n_trits=N_TRITS,
                template_entries=tpl["entries"],
                parent_fasm_map=parent_map,
            )

        encoded = _encode_words(target_words)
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
        lhs_to_cell = {
            e["lhs"]: (e["mod"], e["cell"], e.get("slot") or {})
            for e in tpl["entries"]
            if e.get("lhs")
        }
        merged, n_applied = apply_patched_fasm_to_routed_doc(
            parent_doc,
            patched_fasm=patched_fasm,
            lhs_to_cell=lhs_to_cell,
        )

    def _decode_fasm_words(fasm: Path) -> list[int]:
        if family == "bram" and bram_fasm_cal is not None:
            return read_op_words_bram_from_fasm(
                fasm,
                template_entries=tpl["entries"],
                calibration=bram_fasm_cal,
                parent_doc=parent_doc,
                depth_words=len(target_words),
                p=p,
            )
        if family == "init_s" and init_s_fasm_cal is not None:
            return read_op_words_init_s_from_fasm(
                fasm, init_s_fasm_cal, p=p, depth_words=len(target_words)
            )
        with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
            m, _ = apply_patched_fasm_to_routed_doc(
                parent_doc, patched_fasm=fasm, lhs_to_cell=lhs_to_cell
            )
            tmp.write(json.dumps(m))
            mp = Path(tmp.name)
        try:
            return (
                read_op_words_from_patched_routed(
                    mp, family=family, p=p, depth_words=len(target_words)
                ).get("words")
                or []
            )
        finally:
            mp.unlink(missing_ok=True)

    if fasm_direct_decode and (
        (family == "bram" and bram_fasm_cal is not None)
        or (family == "init_s" and init_s_fasm_cal is not None)
    ):
        words_dec = _decode_fasm_words(patched_fasm)
        decoded = {
            "words": words_dec,
            "method": "patched_fasm_direct (not routed.json Y0/Y1 merge)",
        }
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

    words = decoded.get("words") or []
    trit_mm = trit_mismatch_words(words[: len(target_words)], target_words, p=p, depth=len(target_words))
    steps["independent_decode"] = {
        "pass": trit_mm == 0 and bool(words),
        "label": "measured_eda"
        if fasm_direct_decode or not use_routed_json_decode
        else "derived",
        "trit_mismatch_16384": trit_mm,
        "decoder": decoded.get("method"),
        "note": "no target routed.json input to decoder"
        + (
            f"; {family.upper()} routed.json encode pending FASM LHS map"
            if use_routed_json_decode and not fasm_direct_decode
            else (
                "; supersedes prior routed.json merge decode (687/16384 BRAM tooling bug)"
                if family == "bram"
                else ""
            )
        ),
    }

    corrupt_words = list(target_words)
    if corrupt_words:
        corrupt_words[0] ^= 1
    neg_detected = False
    neg_writes = 0
    if (not use_routed_json_decode or fasm_direct_decode) and (
        lhs_to_cell or fasm_direct_decode
    ):
        parent_map = coefficient_map_from_fasm(parent_run / "routed.fasm")
        if family == "bram" and bram_fasm_cal is not None:
            enc_neg = encode_bram_fasm_from_calibration(
                words=corrupt_words,
                p=p,
                template_entries=tpl["entries"],
                calibration=bram_fasm_cal,
                parent_fasm_map=parent_map,
            )
        elif family == "init_s" and init_s_fasm_cal is not None:
            enc_neg = encode_init_s_fasm_from_calibration(
                words=corrupt_words,
                p=p,
                n_trits=N_TRITS,
                calibration=init_s_fasm_cal,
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
        merged_neg, _ = apply_patched_fasm_to_routed_doc(
            parent_doc, patched_fasm=neg_fasm, lhs_to_cell=lhs_to_cell
        )
        with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
            tmp.write(json.dumps(merged_neg))
            mp = Path(tmp.name)
        if fasm_direct_decode:
            wneg = _decode_fasm_words(neg_fasm)
            neg_detected = (
                trit_mismatch_words(
                    wneg[: len(target_words)], target_words, p=p, depth=len(target_words)
                )
                > 0
            )
        else:
            try:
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

    swap_detected = False
    swap_writes = 0
    ent_list = [e for e in tpl["entries"] if e.get("lhs")]
    if (not use_routed_json_decode or fasm_direct_decode) and len(ent_list) >= 2:
        parent_map = coefficient_map_from_fasm(parent_run / "routed.fasm")
        if family == "bram" and bram_fasm_cal is not None:
            enc_ok = encode_bram_fasm_from_calibration(
                words=target_words,
                p=p,
                template_entries=tpl["entries"],
                calibration=bram_fasm_cal,
                parent_fasm_map=parent_map,
            )
        elif family == "init_s" and init_s_fasm_cal is not None:
            enc_ok = encode_init_s_fasm_from_calibration(
                words=target_words,
                p=p,
                n_trits=N_TRITS,
                calibration=init_s_fasm_cal,
                parent_fasm_map=parent_map,
            )
        else:
            enc_ok = encode_fasm_values_from_words(
                family=family,
                words=target_words,
                p=p,
                n_trits=N_TRITS,
                template_entries=tpl["entries"],
                parent_fasm_map=parent_map,
            )
        a_lhs, b_lhs = ent_list[0]["lhs"], ent_list[1]["lhs"]
        if a_lhs in enc_ok and b_lhs in enc_ok and enc_ok[a_lhs] != enc_ok[b_lhs]:
            enc_swap = dict(enc_ok)
            enc_swap[a_lhs], enc_swap[b_lhs] = enc_ok[b_lhs], enc_ok[a_lhs]
            swap_lines, swap_writes = apply_encoded_literals_to_parent_fasm(
                (parent_run / "routed.fasm").read_text().splitlines(), enc_swap
            )
            swap_fasm = work / f"patched_swap_{family}.fasm"
            swap_fasm.write_text("\n".join(swap_lines) + "\n")
            merged_swap, _ = apply_patched_fasm_to_routed_doc(
                parent_doc, patched_fasm=swap_fasm, lhs_to_cell=lhs_to_cell
            )
            with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
                tmp.write(json.dumps(merged_swap))
                mp = Path(tmp.name)
            if fasm_direct_decode:
                wswap = _decode_fasm_words(swap_fasm)
                swap_detected = (
                    trit_mismatch_words(
                        wswap[: len(target_words)], target_words, p=p, depth=len(target_words)
                    )
                    > 0
                )
            else:
                try:
                    wswap = read_op_words_from_patched_routed(
                        mp, family=family, p=p, depth_words=len(target_words)
                    )["words"] or []
                    swap_detected = trit_mismatch_words(
                        wswap[: len(target_words)], target_words, p=p, depth=len(target_words)
                    ) > 0
                finally:
                    mp.unlink(missing_ok=True)
    steps["negative_control_swapped_site"] = {
        "pass": swap_writes > 0 and swap_detected,
        "label": "measured_eda",
        "swapped_coeff_detected": swap_detected,
        "note": "swap encoded literals between two template coefficient sites; decode must diverge",
        "nonzero_fasm_writes": swap_writes,
    }

    steps["functional_sim"] = _run_verilator_smoke(oracle_gen, family=family, p=p)

    steps["incremental_update_timing"] = {
        "label": "measured_wall-clock",
        "wall_s": round(time.perf_counter() - t_inc0, 3),
        "note": "encode+patch FASM + JSON reconstruct + decode only (template pre-exists)",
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
        case["claim_scope"] = f"{family}_routed_json_oracle_only_fasm_deferred"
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