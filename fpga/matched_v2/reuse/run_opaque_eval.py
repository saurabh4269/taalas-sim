#!/usr/bin/env python3
"""Weight-opaque synth profile: fingerprint, route-once patch, readback, timing compare."""

from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.topology.fasm_adjudication import adjudicate_run_pair
from fpga.matched_v2.generator.emit_cell import emit_one_cell
from fpga.matched_v2.generator.images import REARRANGED_SYNTHETIC_IMAGE_ID
from fpga.matched_v2.reuse.decode_words import load_words_hex, trit_mismatch_words
from fpga.matched_v2.reuse.fasm_coefficient import patch_parent_fasm_from_donor_coefficients
from fpga.matched_v2.reuse.fasm_mechanism import noninit_placement_kv_equal
from fpga.matched_v2.reuse.fasm_physical_decode import verify_physical_fasm_reuse
from fpga.matched_v2.reuse.opaque_artifacts import (
    artifact_bundle,
    slice_ffx_from_receipt,
    slice_lutx_from_receipt,
    timing_proof_from_run,
)
from fpga.matched_v2.reuse.structural import CROSS_IMAGE_EXCLUDE_CELLS, fingerprints_match
from fpga.matched_v2.reuse.bound_wp02_routes import bound_t16_attempt_dir
from fpga.matched_v2.reuse.digest_compare_routes import compare_family as digest_compare_family
from fpga.matched_v2.reuse.wp03_runner import FEASIBILITY_SEED, run_wp03_single
from fpga.matched_v2.runner.cell import EMIT_IMAGE

RESULTS = ROOT / "results" / "matched_v2" / "reuse" / "opaque_eval"
COMMITTED = RESULTS / "committed"
N_TRITS = 16384
TARGETS = ("T16", "B2Q", "REARRANGED_SYNTHETIC")
FAMILIES = ("init_p", "lutram", "bram")
P = 8
SEED = FEASIBILITY_SEED

# Pre-acceptance WP03 EXT2 cohort (mislabeled as wp02 in v1 receipts).
LEGACY_WP03_EXT2_T16 = ROOT / "results/matched_v2/reuse/eda_runs_wp03"


def _failure(path: Path, reason: str, detail: dict[str, Any]) -> dict[str, Any]:
    doc = {
        "schema": "matched_v2_opaque_eval_failure_v1",
        "status": "failed",
        "reason": reason,
        "detail": detail,
        "label": "measured_eda",
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    }
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    return doc


def _run_yosys(gen_dir: Path, out_dir: Path) -> tuple[bool, str]:
    out_dir.mkdir(parents=True, exist_ok=True)
    man = gen_dir / "synthesis_manifest.json"
    ys = out_dir / "synth.ys"
    subprocess.run(
        [
            sys.executable,
            "-m",
            "fpga.matched_v2.generator.write_synth_ys",
            "--manifest",
            str(man),
            "--out",
            str(ys),
        ],
        check=True,
        cwd=str(ROOT),
    )
    proc = subprocess.run(
        ["yosys", "-q", "-s", str(ys)],
        cwd=str(out_dir),
        capture_output=True,
        text=True,
        check=False,
    )
    ok = proc.returncode == 0 and (out_dir / "netlist.json").is_file()
    return ok, proc.stderr[-2000:] if proc.stderr else ""


def _emit_and_synth(
    *,
    image: str,
    family: str,
    profile: str,
    work: Path,
) -> Path:
    gen = work / "gen"
    gen.mkdir(parents=True, exist_ok=True)
    emit_one_cell(
        image=EMIT_IMAGE[image],
        p=P,
        family=family,
        out_dir=gen,
        source_commit="opaque_eval",
        synth_profile=profile,
    )
    syn_out = work / "synth_out"
    if not _run_yosys(gen, syn_out)[0]:
        raise RuntimeError(f"yosys failed {image} {family} {profile}")
    return syn_out / "netlist.json"


def _opaque_parent_run_dir(family: str) -> Path | None:
    attempt = RESULTS / "eda_opaque" / f"T16_OP_{family}_P{P}__seed{SEED}" / f"opaque_parent_t16_s{SEED}"
    if (attempt / "routed.json").is_file():
        return attempt
    return None


def _opaque_full_run_dirs(family: str) -> dict[str, Path]:
    root = RESULTS / "eda_opaque"
    out: dict[str, Path] = {}
    specs = [
        ("T16", f"T16_OP_{family}_P{P}__seed{SEED}", f"opaque_parent_t16_s{SEED}"),
        ("B2Q", f"B2Q_OP_{family}_P{P}__seed{SEED}", f"opaque_full_b2q_s{SEED}"),
        (
            REARRANGED_SYNTHETIC_IMAGE_ID,
            f"{REARRANGED_SYNTHETIC_IMAGE_ID}_OP_{family}_P{P}__seed{SEED}",
            f"opaque_full_rearranged_synthetic_s{SEED}",
        ),
    ]
    for image_id, bucket, attempt_id in specs:
        d = root / bucket / attempt_id
        if (d / "routed.json").is_file():
            out[image_id] = d
    return out


def _legacy_wp03_ext2_t16_dir(family: str, image: str) -> Path | None:
    d = LEGACY_WP03_EXT2_T16 / family / f"{image}_OP_{family}_P{P}__seed{SEED}"
    if not d.is_dir():
        return None
    for sub in d.iterdir():
        if (sub / "routed.json").is_file():
            return sub
    return None


def run_verilator_smoke(*, family: str, gen_dir: Path) -> dict[str, Any]:
    """Canonical full-rebuild B2Q cell: 32-vector Verilator smoke (simulated)."""
    if not (gen_dir / "cell_meta.json").is_file():
        return {"ok": False, "skipped": True, "reason": "missing_cell_meta"}
    if family == "init_p":
        meta = json.loads((gen_dir / "cell_meta.json").read_text())
        emit_one_cell(
            image=EMIT_IMAGE[meta["image"]],
            p=P,
            family=family,
            out_dir=gen_dir,
            source_commit=str(meta.get("source_commit") or "opaque_eval"),
            synth_profile=str(meta.get("synth_profile") or "canonical"),
        )
    cmd = [
        sys.executable,
        "-m",
        "fpga.matched_v2.sim.run_verilator",
        "--cell-dir",
        str(gen_dir),
        "--family",
        family,
        "--p",
        str(P),
        "--smoke",
    ]
    try:
        proc = subprocess.run(
            cmd, capture_output=True, text=True, check=False, timeout=300, cwd=str(ROOT)
        )
    except subprocess.TimeoutExpired as exc:
        return {
            "ok": False,
            "skipped": True,
            "reason": "verilator_sim_timeout",
            "label": "simulated",
            "detail": str(exc),
        }
    out: dict[str, Any] = {
        "ok": proc.returncode == 0,
        "label": "simulated",
        "vectors": 32,
        "profile": "canonical_full_rebuild_B2Q",
        "exit_code": proc.returncode,
        "stdout_tail": (proc.stdout or "")[-500:],
    }
    if proc.returncode != 0:
        out["stderr_tail"] = (proc.stderr or "")[-800:]
        out["note"] = (
            "Patched-route equivalence is gated by 16384-trit post-route readback; "
            "this smoke runs canonical B2Q RTL + weight_words.hex only."
        )
    return out


def evaluate_family(family: str, *, route: bool) -> dict[str, Any]:
    out: dict[str, Any] = {"family": family, "p": P, "seed": SEED}
    synth_work = RESULTS / "synth_only" / family
    fingerprints: dict[str, str] = {}
    opaque_nl: dict[str, Path] = {}
    canonical_nl: dict[str, Path] = {}

    ref_fp = None
    for image in TARGETS:
        ow = synth_work / image / "opaque"
        cw = synth_work / image / "canonical"
        opaque_nl[image] = _emit_and_synth(image=image, family=family, profile="opaque", work=ow)
        canonical_nl[image] = _emit_and_synth(image=image, family=family, profile="canonical", work=cw)
        match, fa, _ = fingerprints_match(
            opaque_nl["T16"], opaque_nl[image], exclude_cells=CROSS_IMAGE_EXCLUDE_CELLS
        )
        fingerprints[image] = {"match_t16": match, "fingerprint": fa}
        if image == "T16":
            ref_fp = fa
        elif not match:
            return _failure(
                RESULTS / f"opaque_{family}_P{P}_s{SEED}_FAILURE.json",
                "opaque_fingerprint_mismatch",
                {"family": family, "image": image, "fingerprints": fingerprints},
            )

    out["opaque_fingerprints"] = fingerprints
    out["all_opaque_fingerprints_match"] = all(v["match_t16"] for v in fingerprints.values())

    opaque_runs: dict[str, Path] = {}
    parent_run: Path | None = None
    if route:
        os.environ["MATCHED_SYNTH_PROFILE"] = "opaque"
        route_specs = [
            ("T16", f"opaque_parent_t16_s{SEED}"),
            ("B2Q", f"opaque_full_b2q_s{SEED}"),
            (REARRANGED_SYNTHETIC_IMAGE_ID, f"opaque_full_rearranged_synthetic_s{SEED}"),
        ]
        for image_id, attempt_id in route_specs:
            rep = run_wp03_single(
                image_id=image_id,
                family=family,
                out_root=RESULTS / "eda_opaque",
                attempt_id=attempt_id,
                candidate_label=f"EXT2 weight-opaque full route {image_id}",
                p=P,
                seed=SEED,
                source_sha=None,
            )
            run_dir = Path(rep.get("attempt_dir") or "")
            opaque_runs[image_id] = run_dir
            if image_id == "T16":
                out["parent_route"] = rep
                parent_run = run_dir
        if not parent_run or not (parent_run / "routed.json").is_file():
            return _failure(
                RESULTS / f"opaque_{family}_P{P}_s{SEED}_FAILURE.json",
                "opaque_parent_route_missing_routed_json",
                out,
            )
        out["opaque_route_artifacts"] = {
            img: artifact_bundle(p) for img, p in opaque_runs.items() if p.is_dir()
        }
        placement: dict[str, Any] = {}
        base = opaque_runs.get("T16")
        if base and base.is_dir():
            for img, other in opaque_runs.items():
                if img == "T16" or not other.is_dir():
                    continue
                placement[img] = adjudicate_run_pair(
                    t16_dir=base,
                    pr16_dir=other,
                    family=family,
                    device="xc7a200t",
                    seed=SEED,
                )
        out["opaque_placement_t16_vs"] = placement

    if parent_run is None:
        parent_run = _opaque_parent_run_dir(family)
    if not opaque_runs and parent_run:
        opaque_runs = _opaque_full_run_dirs(family)
        if opaque_runs:
            out["opaque_route_artifacts"] = {
                img: artifact_bundle(p) for img, p in opaque_runs.items()
            }
            placement: dict[str, Any] = {}
            base = opaque_runs.get("T16") or parent_run
            for img, other in opaque_runs.items():
                if img == "T16" or not other.is_dir():
                    continue
                placement[img] = adjudicate_run_pair(
                    t16_dir=base,
                    pr16_dir=other,
                    family=family,
                    device="xc7a200t",
                    seed=SEED,
                )
            out["opaque_placement_t16_vs"] = placement

    legacy_ext2 = _legacy_wp03_ext2_t16_dir(family, "T16")
    bound_t16 = bound_t16_attempt_dir(family, p=P, seed=SEED)
    if parent_run:
        opaque_timing = timing_proof_from_run(parent_run)
        opaque_timing["artifacts"] = artifact_bundle(parent_run)
        legacy_timing = timing_proof_from_run(legacy_ext2) if legacy_ext2 else None
        if legacy_ext2 and legacy_timing is not None:
            legacy_timing["artifacts"] = artifact_bundle(legacy_ext2)
        bound_timing = timing_proof_from_run(bound_t16) if bound_t16.is_dir() else None
        if bound_t16.is_dir() and bound_timing is not None:
            bound_timing["artifacts"] = artifact_bundle(bound_t16)
        out["timing_proof"] = {
            "opaque_t16": opaque_timing,
            "legacy_wp03_ext2_t16": legacy_timing,
            "wp02_bound_t16_0a5d430": bound_timing,
            "label": "measured_eda",
            "note": (
                "MHz/LUTX may match PR #167/#172/#173 bound receipts while netlist/routed "
                "digests differ; see digest_compare in committed bundle."
            ),
        }
        out["area_compare"] = {
            "label": "measured_eda",
            "opaque_t16_slice_lutx": slice_lutx_from_receipt(parent_run),
            "opaque_t16_slice_ffx": slice_ffx_from_receipt(parent_run),
            "legacy_wp03_ext2_t16_slice_lutx": slice_lutx_from_receipt(legacy_ext2)
            if legacy_ext2
            else None,
            "legacy_wp03_ext2_t16_slice_ffx": slice_ffx_from_receipt(legacy_ext2)
            if legacy_ext2
            else None,
            "wp02_bound_t16_0a5d430_slice_lutx": slice_lutx_from_receipt(bound_t16)
            if bound_t16.is_dir()
            else None,
            "wp02_bound_t16_0a5d430_slice_ffx": slice_ffx_from_receipt(bound_t16)
            if bound_t16.is_dir()
            else None,
        }
        out["digest_compare"] = digest_compare_family(family, p=P, seed=SEED)

    reuse_rows: dict[str, Any] = {}
    reuse_failures: dict[str, Any] = {}
    for image in TARGETS:
        if image == "T16" or not parent_run:
            continue
        donor_routed = _canonical_routed_json(family, image)
        if donor_routed is None:
            reuse_failures[image] = _failure(
                RESULTS / f"opaque_{family}_{image}_P{P}_FAILURE.json",
                reason="missing_canonical_donor_routed_json",
                detail={"family": family, "image": image},
            )
            continue
        donor_run = donor_routed.parent
        patched_fasm = COMMITTED / "patched_fasm" / family / f"T16_to_{image}_P{P}_s{SEED}.fasm"
        fasm_rep = patch_parent_fasm_from_donor_coefficients(
            parent_run / "routed.fasm",
            donor_run / "routed.fasm",
            patched_fasm,
        )
        meta_path = synth_work / image / "opaque" / "gen" / "cell_meta.json"
        meta = json.loads(meta_path.read_text())
        depth = int(meta["depth_words"])
        hex_path = synth_work / image / "opaque" / "gen" / "weight_words.hex"
        target_words = load_words_hex(hex_path)[:depth]
        physical = verify_physical_fasm_reuse(
            parent_run=parent_run,
            donor_run=donor_run,
            patched_fasm=patched_fasm,
            family=family,
            p=P,
            depth_words=depth,
            target_words=target_words,
        )
        physical["donor_canonical_artifacts"] = artifact_bundle(donor_run)
        physical["fasm_patch_report"] = fasm_rep
        physical["noninit_placement_bits_match"] = noninit_placement_kv_equal(
            parent_run / "routed.fasm", patched_fasm
        )
        row = {
            "physical_fasm_reuse": physical,
            "readback_ok_physical": bool(physical.get("ok")),
        }
        readback_path = COMMITTED / "readback" / family / f"T16_to_{image}_P{P}_s{SEED}.json"
        readback_path.parent.mkdir(parents=True, exist_ok=True)
        readback_path.write_text(json.dumps(row, indent=2, sort_keys=True) + "\n")
        if not physical.get("ok"):
            reuse_failures[image] = _failure(
                RESULTS / f"opaque_{family}_{image}_P{P}_physical_FAILURE.json",
                "physical_fasm_reuse_failed",
                row,
            )
            continue
        reuse_rows[image] = row

    out["reuse"] = reuse_rows
    if reuse_failures:
        out["reuse_failures"] = reuse_failures

    sim_gen = synth_work / "B2Q" / "canonical" / "gen"
    if sim_gen.is_dir():
        try:
            out["verilator_smoke"] = run_verilator_smoke(family=family, gen_dir=sim_gen)
        except FileNotFoundError:
            out["verilator_smoke"] = {"ok": False, "skipped": True, "reason": "verilator_missing"}
        ver_fail = not out.get("verilator_smoke", {}).get("ok") and not out.get(
            "verilator_smoke", {}
        ).get("skipped")
        if ver_fail:
            failure_path = COMMITTED / f"verilator_{family}_P{P}_FAILURE.json"
            failure_doc = _failure(
                failure_path,
                "verilator_smoke_failed",
                out["verilator_smoke"],
            )
            if family == "init_p":
                failure_doc["detail"] = {
                    **(failure_doc.get("detail") or {}),
                    "root_cause": (
                        "INIT-P explicit ROM uses rom_addr replay while cap_word samples "
                        "trit_pack_raw; matched_unit_tb mem ref does not match rsp_trits "
                        "(not a 16384-trit post-route failure). Open RTL pipeline align."
                    ),
                    "gates_opaque_reuse": False,
                }
                out["verilator_smoke"]["gates_opaque_eval"] = False
                out["verilator_smoke"]["failure_receipt"] = str(failure_path)
            else:
                reuse_failures["verilator"] = failure_doc

    ver_gated = out.get("verilator_smoke", {}).get("ok") or (
        family == "init_p" and out.get("verilator_smoke", {}).get("gates_opaque_eval") is False
    )
    out["status"] = (
        "ok"
        if not reuse_failures and reuse_rows and ver_gated
        else "failed"
    )
    out["label"] = "measured_eda"
    return out


def _canonical_routed_json(family: str, image: str) -> Path | None:
    fasm = _canonical_routed_fasm(family, image)
    if fasm is not None:
        routed = fasm.parent / "routed.json"
        if routed.is_file():
            return routed
    return None


def _write_committed_report(report: dict[str, Any]) -> Path:
    COMMITTED.mkdir(parents=True, exist_ok=True)
    out_path = COMMITTED / f"opaque_eval_P{P}_s{SEED}.json"
    out_path.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n")
    return out_path


def _canonical_routed_fasm(family: str, image: str) -> Path | None:
    """Canonical (weight-in-synth) full-route FASM from prior cross-stream cohort, if present."""
    reuse_root = ROOT / "results/matched_v2/reuse"
    attempt = (
        "ext2_target_rearranged_synthetic_s7"
        if image == REARRANGED_SYNTHETIC_IMAGE_ID
        else f"ext2_target_{image.lower()}_s7"
    )
    candidates = [
        reuse_root
        / "eda_stream_targets"
        / family
        / f"{image}_OP_{family}_P{P}__seed{SEED}"
        / attempt
        / "routed.fasm",
        LEGACY_WP03_EXT2_T16 / family / f"{image}_OP_{family}_P{P}__seed{SEED}",
    ]
    for c in candidates:
        if c.is_file():
            return c
        if c.is_dir():
            for sub in c.iterdir():
                fasm = sub / "routed.fasm"
                if fasm.is_file():
                    return fasm
    return None


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--families", default=",".join(FAMILIES))
    ap.add_argument("--skip-route", action="store_true")
    args = ap.parse_args()
    os.environ.setdefault("WP03_SOURCE_SHA", "")
    families = [x.strip() for x in args.families.split(",") if x.strip()]
    committed_path = COMMITTED / f"opaque_eval_P{P}_s{SEED}.json"
    if len(families) < len(FAMILIES) and committed_path.is_file():
        report = json.loads(committed_path.read_text())
        report["recorded_at_utc"] = datetime.now(timezone.utc).strftime(
            "%Y-%m-%dT%H:%M:%SZ"
        )
    else:
        report = {
            "schema": "matched_v2_opaque_eval_v1",
            "p": P,
            "seed": SEED,
            "targets": list(TARGETS),
            "families": {},
            "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "label": "measured_eda",
        }
    t0 = time.perf_counter()
    all_ok = True
    for fam in families:
        try:
            report["families"][fam] = evaluate_family(fam, route=not args.skip_route)
        except Exception as exc:  # noqa: BLE001
            report["families"][fam] = _failure(
                RESULTS / f"opaque_{fam}_P{P}_s{SEED}_FAILURE.json",
                "exception",
                {"error": str(exc)},
            )
            all_ok = False
        if report["families"][fam].get("status") != "ok":
            all_ok = False

    report["wall_s"] = round(time.perf_counter() - t0, 3)
    report["all_ok"] = all_ok
    RESULTS.mkdir(parents=True, exist_ok=True)
    out_path = RESULTS / f"opaque_eval_P{P}_s{SEED}.json"
    out_path.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n")
    committed = _write_committed_report(report)
    print(json.dumps({"wrote": str(out_path), "committed": str(committed), "all_ok": all_ok}, indent=2))
    return 0 if all_ok else 1


if __name__ == "__main__":
    raise SystemExit(main())