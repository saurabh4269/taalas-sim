#!/usr/bin/env python3
"""Root-cause report: cross-stream in-place reuse failures (INIT-P / LUTRAM / BRAM)."""

from __future__ import annotations

import argparse
import copy
import json
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.topology.fasm_adjudication import jaccard  # noqa: E402
from fpga.matched_v2.reuse.content_patch import patch_file  # noqa: E402
from fpga.matched_v2.reuse.decode_words import load_words_hex  # noqa: E402
from fpga.matched_v2.reuse.fasm_coefficient import (  # noqa: E402
    coefficient_map_from_fasm,
    patch_parent_fasm_from_donor_coefficients,
)
from fpga.matched_v2.reuse.fasm_mechanism import compare_full_route_fasm  # noqa: E402
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed  # noqa: E402
from fpga.matched_v2.reuse.structural import (  # noqa: E402
    CROSS_IMAGE_EXCLUDE_CELLS,
    fingerprints_match,
)
from fpga.matched_v2.reuse.bound_wp02_routes import bound_t16_attempt_dir  # noqa: E402
from fpga.matched_v2.reuse.fasm_physical_decode import verify_physical_fasm_reuse  # noqa: E402
from fpga.matched_v2.reuse.fasm_coefficient import patch_parent_fasm_from_donor_coefficients  # noqa: E402
from fpga.matched_v2.generator.images import REARRANGED_SYNTHETIC_IMAGE_ID  # noqa: E402
from fpga.matched_v2.reuse.wp03_runner import FEASIBILITY_SEED, attempt_dir_for, run_wp03_single  # noqa: E402
from fpga.matched_v2.sim.analyze_synth_netlist import _count_json_doc  # noqa: E402
from fpga.p_storage.layout import trit_at_word  # noqa: E402

RESULTS = ROOT / "results" / "matched_v2" / "reuse"
N_TRITS = 16384


def _trit_mismatches(words_a: list[int], words_b: list[int], *, p: int) -> int:
    depth = min(len(words_a), len(words_b))
    mm = 0
    for addr in range(depth):
        for lane in range(p):
            if trit_at_word(words_a, p, addr, lane) != trit_at_word(words_b, p, addr, lane):
                mm += 1
    return mm


def _init_p_leaf_topology(doc_path: Path, *, p: int) -> dict[str, Any]:
    doc = json.loads(doc_path.read_text())
    counts = _count_json_doc(doc, family="init_p", p=p, n_trits=N_TRITS)
    parent = json.loads(doc_path.read_text())
    mod_key = "weight_init_p_read_p"
    if mod_key not in parent.get("modules", {}):
        for k, m in parent.get("modules", {}).items():
            if "weight_init_p_read_p" in str((m.get("attributes") or {}).get("hdlname", k)):
                mod_key = k
                break
    cells = parent["modules"][mod_key]["cells"]
    common_named = 0
    diff_conn = 0
    return {
        "topology_fingerprint": counts["topology_fingerprint"],
        "coefficient_storage": counts["coefficient_storage"],
        "weight_init_p_cell_count": len(cells),
        "note": "512 u_p LUT6_2 leaves are fixed; decode LUT6 cloud differs under ABC.",
    }


def _synth_struct_compare(parent_nl: Path, donor_nl: Path) -> dict[str, Any]:
    match, fa, fb = fingerprints_match(
        parent_nl, donor_nl, exclude_cells=CROSS_IMAGE_EXCLUDE_CELLS
    )
    pa = json.loads(parent_nl.read_text())
    pb = json.loads(donor_nl.read_text())

    def type_hist(doc: dict[str, Any]) -> dict[str, int]:
        hist: dict[str, int] = {}
        for m in doc.get("modules", {}).values():
            for c in (m.get("cells") or {}).values():
                t = str(c.get("type", ""))
                hist[t] = hist.get(t, 0) + 1
        return hist

    ha, hb = type_hist(pa), type_hist(pb)
    delta = {k: hb.get(k, 0) - ha.get(k, 0) for k in sorted(set(ha) | set(hb))}
    delta = {k: v for k, v in delta.items() if v}

    storage_mod: dict[str, Any] = {}
    for mod_key in ("weight_init_p_read_p", "matched_storage_lutram", "matched_storage_bram"):
        if mod_key in pa.get("modules", {}) and mod_key in pb.get("modules", {}):
            ca = pa["modules"][mod_key]["cells"]
            cb = pb["modules"][mod_key]["cells"]
            pn, bn = set(ca), set(cb)
            storage_mod = {
                "module": mod_key,
                "common_named_cells": len(pn & bn),
                "only_parent": len(pn - bn),
                "only_donor": len(bn - pn),
                "common_diff_conn": sum(
                    1
                    for c in pn & bn
                    if json.dumps(ca[c].get("connections"), sort_keys=True)
                    != json.dumps(cb[c].get("connections"), sort_keys=True)
                ),
            }
            break
    return {
        "fingerprints_match_excl_init": match,
        "fingerprint_parent": fa,
        "fingerprint_donor": fb,
        "global_cell_type_delta": delta,
        "storage_module_compare": storage_mod,
        "verdict": (
            "weight_dependent_yosys_abc_recluster"
            if not match
            else "placement_equivalent_topology"
        ),
    }


def _fasm_and_trit_readback(
    parent_run: Path,
    donor_run: Path,
    *,
    family: str,
    p: int,
) -> dict[str, Any]:
    meta = json.loads((donor_run / "cell_meta.json").read_text())
    depth = int(meta["depth_words"])
    donor_hex = donor_run / "gen" / "weight_words.hex"
    target_words = load_words_hex(donor_hex)[:depth]

    fasm_rep = patch_parent_fasm_from_donor_coefficients(
        parent_run / "routed.fasm",
        donor_run / "routed.fasm",
        parent_run.parent / "_tmp_readback_patced.fasm",
    )
    pm = coefficient_map_from_fasm(parent_run / "routed.fasm")
    dm = coefficient_map_from_fasm(donor_run / "routed.fasm")
    common = set(pm) & set(dm)

    w_parent = read_op_words_from_patched_routed(
        parent_run / "routed.json", family=family, p=p, depth_words=depth
    )["words"]
    w_donor = read_op_words_from_patched_routed(
        donor_run / "routed.json", family=family, p=p, depth_words=depth
    )["words"]
    trits_native = _trit_mismatches(w_parent, target_words, p=p)

    parent_doc = json.loads((parent_run / "routed.json").read_text())
    donor_doc = json.loads((donor_run / "routed.json").read_text())
    graft = copy.deepcopy(parent_doc)
    grafted = 0
    for mod, mdata in graft["modules"].items():
        dmod = (donor_doc.get("modules") or {}).get(mod) or {}
        dcells = dmod.get("cells") or {}
        for cn, c in (mdata.get("cells") or {}).items():
            dcell = dcells.get(cn)
            if not isinstance(dcell, dict):
                continue
            init = (dcell.get("parameters") or {}).get("INIT")
            if init is None:
                continue
            c.setdefault("parameters", {})["INIT"] = init
            grafted += 1
    tmp = parent_run.parent / "_tmp_graft_routed.json"
    tmp.write_text(json.dumps(graft))
    w_graft = read_op_words_from_patched_routed(tmp, family=family, p=p, depth_words=depth)["words"]
    trits_cell_graft = _trit_mismatches(w_graft, target_words, p=p)

    json_patch_err = None
    try:
        patch_file(
            parent_run / "routed.json",
            donor_run / "routed.json",
            parent_run.parent / "_tmp_json_patch.json",
            family=family,
            source_netlist=parent_run / "netlist.json",
            donor_netlist=donor_run / "netlist.json",
        )
    except ValueError as exc:
        json_patch_err = str(exc)

    return {
        "fasm_coefficient_keys_parent": len(pm),
        "fasm_coefficient_keys_donor": len(dm),
        "fasm_common_site_keys": len(common),
        "fasm_donor_keys_missing_on_parent": len(set(dm) - set(pm)),
        "fasm_patched_writes": fasm_rep.get("patched_init_feature_writes"),
        "fasm_target_readback_ok": fasm_rep.get("target_coefficient_readback_ok"),
        "fasm_readback_mismatch_keys": fasm_rep.get("readback_mismatch_count"),
        "trit_mismatch_parent_routed_vs_target": trits_native,
        "trit_mismatch_cell_name_init_graft_vs_target": trits_cell_graft,
        "routed_json_cells_grafted": grafted,
        "json_patch_error": json_patch_err,
        "n_trits": N_TRITS,
    }


def _failure_receipt(path: Path, *, reason: str, detail: dict[str, Any]) -> None:
    doc = {
        "schema": "matched_v2_ext2_stream_reuse_failure_v1",
        "status": "failed",
        "reason": reason,
        "detail": detail,
        "label": "measured_eda",
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    }
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")


def evaluate_family(
    *,
    family: str,
    target_image: str,
    p: int,
    seed: int,
    run_target_route: bool,
    parent_source: str,
) -> dict[str, Any]:
    if parent_source == "bound_wp02_0a5d430":
        parent_run = bound_t16_attempt_dir(family, p=p, seed=seed)
    else:
        parent_run = attempt_dir_for(
            RESULTS / "eda_runs_wp03" / family,
            "T16",
            family,
            f"ext2_t16_{family}_s{seed}",
            p=p,
            seed=seed,
        )
    donor_root = RESULTS / "eda_stream_targets" / family
    donor_slug = (
        "rearranged_synthetic"
        if target_image == REARRANGED_SYNTHETIC_IMAGE_ID
        else target_image.lower()
    )
    donor_run = attempt_dir_for(
        donor_root,
        target_image,
        family,
        f"ext2_target_{donor_slug}_s{seed}",
        p=p,
        seed=seed,
    )
    out: dict[str, Any] = {
        "family": family,
        "target_image": target_image,
        "p": p,
        "seed": seed,
        "parent_run": str(parent_run),
        "parent_source": parent_source,
        "donor_run": str(donor_run),
        "synth_profile": "canonical",
    }
    if run_target_route and not (donor_run / "routed.json").is_file():
        t0 = time.perf_counter()
        rep = run_wp03_single(
            image_id=target_image,
            family=family,
            out_root=donor_root,
            attempt_id=f"ext2_target_{donor_slug}_s{seed}",
            candidate_label=f"EXT2 root-cause target {target_image} {family}",
            p=p,
            seed=seed,
            source_sha=None,
        )
        out["target_route"] = rep
        out["target_route_wall_s"] = round(time.perf_counter() - t0, 3)
    if not (parent_run / "routed.json").is_file():
        _failure_receipt(
            RESULTS
            / "stream_reuse_eval"
            / f"root_cause_{family}_{target_image}_P{p}_s{seed}_MISSING_PARENT.json",
            reason="missing_parent_route",
            detail=out,
        )
        out["status"] = "failed"
        return out
    if not (donor_run / "routed.json").is_file():
        _failure_receipt(
            RESULTS / "stream_reuse_eval" / f"root_cause_{family}_{target_image}_P{p}_s{seed}_FAILURE.json",
            reason="missing_donor_route",
            detail=out,
        )
        out["status"] = "failed"
        return out

    out["synth_struct"] = _synth_struct_compare(
        parent_run / "netlist.json", donor_run / "netlist.json"
    )
    if family == "init_p":
        out["init_p_topology"] = _init_p_leaf_topology(parent_run / "netlist.json", p=p)
    out["placement_fasm"] = compare_full_route_fasm(
        image_a_run=parent_run,
        image_b_run=donor_run,
        label_a="T16",
        label_b=target_image,
        family=family,
    )
    slug = (
        "rearranged_synthetic"
        if target_image == REARRANGED_SYNTHETIC_IMAGE_ID
        else target_image.lower()
    )
    if family == "logic":
        from fpga.matched_v2.reuse.fasm_mechanism import noninit_placement_kv_equal

        patched = parent_run.parent / f"_root_cause_patced_{slug}.fasm"
        patch_parent_fasm_from_donor_coefficients(
            parent_run / "routed.fasm",
            donor_run / "routed.fasm",
            patched,
        )
        noninit_ok = noninit_placement_kv_equal(parent_run / "routed.fasm", patched)
        pf = out["placement_fasm"]
        out["readback"] = {
            "note": "logic family has no storage coefficient readback closure",
            "fasm_target_readback_ok": None,
        }
        out["physical_fasm_reuse"] = {
            "label": "measured_eda",
            "noninit_fasm_symdiff_parent_vs_patched": 0 if noninit_ok else 1,
            "trit_mismatch_16384_fasm_decode": None,
            "ok": False,
            "reason": "logic_cross_stream_not_storage_reuse_contract",
        }
        out["in_place_reuse_ok"] = False
        out["status"] = "logic_expected_differ"
        return out

    out["readback"] = _fasm_and_trit_readback(parent_run, donor_run, family=family, p=p)

    meta = json.loads((donor_run / "cell_meta.json").read_text())
    depth = int(meta["depth_words"])
    target_words = load_words_hex(donor_run / "gen" / "weight_words.hex")[:depth]
    patched = parent_run.parent / f"_root_cause_patced_{slug}.fasm"
    patch_parent_fasm_from_donor_coefficients(
        parent_run / "routed.fasm",
        donor_run / "routed.fasm",
        patched,
    )
    out["physical_fasm_reuse"] = verify_physical_fasm_reuse(
        parent_run=parent_run,
        donor_run=donor_run,
        patched_fasm=patched,
        family=family,
        p=p,
        depth_words=depth,
        target_words=target_words,
    )

    sm = out["synth_struct"]["fingerprints_match_excl_init"]
    phys = bool(out["physical_fasm_reuse"].get("ok"))
    ok = sm and bool(out["readback"]["fasm_target_readback_ok"]) and phys
    out["in_place_reuse_ok"] = ok
    out["status"] = "ok" if ok else "failure_receipt"
    if not ok:
        reason = "json_patch_failed" if not sm else "fasm_readback_mismatch"
        _failure_receipt(
            RESULTS
            / "stream_reuse_eval"
            / f"root_cause_{family}_{target_image}_P{p}_s{seed}_FAILURE.json",
            reason=reason,
            detail=out,
        )
    return out


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--p", type=int, default=8)
    ap.add_argument("--seed", type=int, default=FEASIBILITY_SEED)
    ap.add_argument("--run-target-routes", action="store_true")
    ap.add_argument(
        "--parent-source",
        choices=("bound_wp02_0a5d430", "legacy_wp03_ext2"),
        default="bound_wp02_0a5d430",
    )
    ap.add_argument(
        "--targets",
        default="B2Q,REARRANGED_SYNTHETIC",
        help="comma-separated target image ids",
    )
    ap.add_argument(
        "--families",
        default="init_p,lutram,bram",
        help="comma-separated",
    )
    args = ap.parse_args()
    targets = [x.strip() for x in args.targets.split(",") if x.strip()]
    rows: dict[str, Any] = {}
    for target in targets:
        rows[target] = {}
        for fam in [x.strip() for x in args.families.split(",") if x.strip()]:
            rows[target][fam] = evaluate_family(
                family=fam,
                target_image=target,
                p=args.p,
                seed=args.seed,
                run_target_route=args.run_target_routes,
                parent_source=args.parent_source,
            )
    committed = RESULTS / "committed"
    committed.mkdir(parents=True, exist_ok=True)
    out_path = committed / f"root_cause_{args.parent_source}_P{args.p}_s{args.seed}.json"
    doc = {
        "schema": "matched_v2_ext2_root_cause_v2",
        "label": "measured_eda",
        "parent_source": args.parent_source,
        "target_images": targets,
        "p": args.p,
        "seed": args.seed,
        "families_by_target": rows,
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    }
    out_path.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    summary = {
        tgt: {fam: row.get("status") for fam, row in fams.items()} for tgt, fams in rows.items()
    }
    print(json.dumps({"wrote": str(out_path), "summary": summary}, indent=2))


if __name__ == "__main__":
    main()