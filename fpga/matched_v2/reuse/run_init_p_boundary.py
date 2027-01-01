#!/usr/bin/env python3
"""Task F: INIT-P verified update boundary experiment (parent-only BEL/LUT-INIT calibration)."""

from __future__ import annotations

import argparse
import json
import sys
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
from fpga.matched_v2.reuse.init_p_prjxray_calib import (  # noqa: E402
    apply_calibrated_fasm_to_routed_init_p,
    calibrate_from_parent,
    extract_init_p_template_bel,
    yosys_literal_to_fasm_value,
)
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed  # noqa: E402
from fpga.matched_v2.reuse.verified_update_encode import (  # noqa: E402
    apply_encoded_literals_to_parent_fasm,
    encode_fasm_values_from_words,
)
from fpga.matched_v2.reuse.wp03_runner import WP02_ACCEPTANCE_SHA  # noqa: E402

COMMITTED = ROOT / "results" / "matched_v2" / "reuse" / "committed"
N_TRITS = 16384
TARGET = "B2Q"


def _encode_init_p_calibrated(
    *,
    words: list[int],
    p: int,
    template_entries: list[dict[str, Any]],
    parent_fasm_map: dict[str, str],
    calib_lut6,
    calib_lut5,
) -> dict[str, str]:
    from fpga.p_storage.explicit_init import init_p_leaf_init

    groups: dict[tuple[int, int], int] = {}
    for ent in template_entries:
        slot = ent["slot"]
        if slot.get("half") != "LUT6":
            continue
        lane, grp = int(slot["lane"]), int(slot["group"])
        groups[(lane, grp)] = init_p_leaf_init(words, p, N_TRITS, lane, grp)
    out: dict[str, str] = {}
    for ent in template_entries:
        lhs = ent.get("lhs")
        if not lhs:
            continue
        slot = ent["slot"]
        lane, grp = int(slot["lane"]), int(slot["group"])
        half = slot.get("half")
        merged = groups[(lane, grp)]
        if half == "LUT6":
            yosys_val = (merged >> 32) & ((1 << 32) - 1)
            calib = calib_lut6
        elif half == "LUT5":
            yosys_val = merged & ((1 << 32) - 1)
            calib = calib_lut5
        else:
            continue
        sample = parent_fasm_map.get(lhs, "64'h0")
        out[lhs] = yosys_literal_to_fasm_value(yosys_val, sample_fasm=sample, calib=calib)
    return out


def run_experiment(
    *,
    p: int,
    seed: int,
    work: Path,
) -> dict[str, Any]:
    parent = bound_t16_attempt_dir("init_p", p=p, seed=seed)
    if not (parent / "routed.json").is_file():
        return {
            "ok": False,
            "label": "measured_eda",
            "reason": "missing_parent_route",
            "parent_run": str(parent),
        }

    cal6, cal5, cal_rep = calibrate_from_parent(parent)
    tpl = extract_init_p_template_bel(parent)
    work.mkdir(parents=True, exist_ok=True)
    (work / "calibration.json").write_text(json.dumps(cal_rep, indent=2) + "\n")
    (work / "template_bel.json").write_text(json.dumps(tpl, indent=2) + "\n")

    gen = work / "oracle" / TARGET
    emit_one_cell(
        image=TARGET,
        p=p,
        family="init_p",
        out_dir=gen,
        source_commit=WP02_ACCEPTANCE_SHA,
        synth_profile="canonical",
    )
    words = load_words_hex(gen / "weight_words.hex")
    parent_map = coefficient_map_from_fasm(parent / "routed.fasm")
    lhs_ok = tpl["n_lhs_mapped"] == tpl["n_coeff_sites"]

    row: dict[str, Any] = {
        "family": "init_p",
        "p": p,
        "seed": seed,
        "label": "measured_eda",
        "parent_run": str(parent),
        "template_parent_sha": WP02_ACCEPTANCE_SHA[:12],
        "target_image": TARGET,
        "lhs_map": {
            "method": tpl.get("lhs_map_method"),
            "n_coeff_sites": tpl["n_coeff_sites"],
            "n_lhs_mapped": tpl["n_lhs_mapped"],
            "n_lhs_missing": tpl.get("n_lhs_missing", 0),
            "pass": lhs_ok,
        },
        "calibration": {
            "lut6_method": cal6.method if cal6 else None,
            "lut5_method": cal5.method if cal5 else None,
            "lut6_2_equal_count": cal_rep.get("lut6_2_equal_count"),
            "lut6_2_mismatch_count": cal_rep.get("lut6_2_mismatch_count"),
            "n_merged_pairs": cal_rep.get("n_pairs"),
            "missing_lhs_pairs": cal_rep.get("missing_lhs"),
            "global_bit_perm": cal_rep.get("lut6_2_perm") is not None,
            "pass": cal6 is not None and cal5 is not None,
            "label": "measured_eda",
        },
    }

    def _naive_bel_encode_baseline() -> dict[str, Any]:
        from fpga.p_storage.layout import trit_at_word

        encoded_naive = encode_fasm_values_from_words(
            family="init_p",
            words=words,
            p=p,
            n_trits=N_TRITS,
            template_entries=tpl["entries"],
            parent_fasm_map=parent_map,
        )
        parent_lines = (parent / "routed.fasm").read_text().splitlines()
        patched_naive, writes_naive = apply_encoded_literals_to_parent_fasm(
            parent_lines, encoded_naive
        )
        patched_naive_path = work / "patched_naive_yosys_as_fasm.fasm"
        patched_naive_path.write_text("\n".join(patched_naive) + "\n")
        parent_doc = json.loads((parent / "routed.json").read_text())
        lhs_to_cell = {e["lhs"]: (e["mod"], e["cell"]) for e in tpl["entries"] if e.get("lhs")}
        merged_naive, json_writes = apply_calibrated_fasm_to_routed_init_p(
            parent_doc,
            patched_fasm=patched_naive_path,
            lhs_to_cell=lhs_to_cell,
            template_entries=tpl["entries"],
            calib_lut6=None,
            calib_lut5=None,
        )
        merged_naive_path_json = work / "merged_naive_for_decode.json"
        merged_naive_path_json.write_text(json.dumps(merged_naive))
        decoded = read_op_words_from_patched_routed(
            merged_naive_path_json, family="init_p", p=p, depth_words=len(words)
        )
        got = (decoded.get("words") or [])[: len(words)]
        trit_mm = 0
        illegal_trits = 0
        for addr in range(len(words)):
            for lane in range(p):
                try:
                    if trit_at_word(got, p, addr, lane) != trit_at_word(words, p, addr, lane):
                        trit_mm += 1
                except ValueError:
                    illegal_trits += 1
        return {
            "label": "measured_eda",
            "note": (
                "BEL-mapped template; Yosys INIT copied into prjxray FASM literals "
                "(no Yosys↔FASM calibration)"
            ),
            "nonzero_fasm_writes": writes_naive,
            "routed_json_init_writes": json_writes,
            "trit_mismatch_16384": trit_mm,
            "illegal_trit_slots": illegal_trits,
            "noninit_symdiff": 0
            if noninit_placement_kv_equal(parent / "routed.fasm", patched_naive_path)
            else 1,
        }

    if not lhs_ok or cal6 is None or cal5 is None:
        row["ok"] = False
        row["verified_independent_fasm"] = False
        row["reason"] = "lhs_or_calibration_incomplete"
        row["naive_yosys_as_fasm_baseline"] = _naive_bel_encode_baseline()
        row["prior_literal_map_baseline"] = {
            "label": "measured_eda",
            "nonzero_fasm_writes": 0,
            "trit_mismatch_16384": 1410,
            "source": "results/matched_v2/reuse/committed/verified_independent_update.json",
            "note": "INIT literal equality LHS map (L-182); routed-json oracle encode only",
        }
        return row

    encoded_cal = _encode_init_p_calibrated(
        words=words,
        p=p,
        template_entries=tpl["entries"],
        parent_fasm_map=parent_map,
        calib_lut6=cal6,
        calib_lut5=cal5,
    )
    encoded_naive = encode_fasm_values_from_words(
        family="init_p",
        words=words,
        p=p,
        n_trits=N_TRITS,
        template_entries=tpl["entries"],
        parent_fasm_map=parent_map,
    )
    parent_lines = (parent / "routed.fasm").read_text().splitlines()
    patched_cal, writes = apply_encoded_literals_to_parent_fasm(parent_lines, encoded_cal)
    patched_naive, writes_naive = apply_encoded_literals_to_parent_fasm(parent_lines, encoded_naive)
    patched_path = work / "patched_calibrated.fasm"
    patched_path.write_text("\n".join(patched_cal) + "\n")

    parent_doc = json.loads((parent / "routed.json").read_text())
    lhs_to_cell = {e["lhs"]: (e["mod"], e["cell"]) for e in tpl["entries"] if e.get("lhs")}
    merged, _ = apply_calibrated_fasm_to_routed_init_p(
        parent_doc,
        patched_fasm=patched_path,
        lhs_to_cell=lhs_to_cell,
        template_entries=tpl["entries"],
        calib_lut6=cal6,
        calib_lut5=cal5,
    )
    merged_path = work / "merged_calibrated.json"
    merged_path.write_text(json.dumps(merged))
    decoded = read_op_words_from_patched_routed(
        merged_path, family="init_p", p=p, depth_words=len(words)
    )
    trit_mm = trit_mismatch_words(
        (decoded.get("words") or [])[: len(words)], words, p=p, depth=len(words)
    )

    row["fasm_patch"] = {
        "nonzero_writes_calibrated": writes,
        "nonzero_writes_naive": writes_naive,
        "noninit_symdiff": 0
        if noninit_placement_kv_equal(parent / "routed.fasm", patched_path)
        else 1,
        "label": "measured_eda",
    }
    row["independent_decode"] = {
        "trit_mismatch_16384": trit_mm,
        "pass": trit_mm == 0,
        "label": "measured_eda",
    }
    row["verified_independent_fasm"] = (
        lhs_ok and writes > 0 and trit_mm == 0 and row["fasm_patch"]["noninit_symdiff"] == 0
    )
    row["ok"] = row["verified_independent_fasm"]
    return row


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--p", type=int, default=8)
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--out", type=Path, default=COMMITTED / "init_p_boundary_P8_s7.json")
    args = ap.parse_args()
    work = ROOT / "results" / "matched_v2" / "reuse" / "init_p_boundary_work"
    row = run_experiment(p=args.p, seed=args.seed, work=work / f"P{args.p}_s{args.seed}")
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(row, indent=2, sort_keys=True) + "\n")
    print(json.dumps(row, indent=2))
    return 0 if row.get("ok") else 1


if __name__ == "__main__":
    raise SystemExit(main())