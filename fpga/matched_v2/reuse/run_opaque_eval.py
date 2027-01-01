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

from fpga.box_queue.route_log import analyze_nextpnr_log
from fpga.matched_v2.generator.emit_cell import emit_one_cell
from fpga.matched_v2.generator.images import REARRANGED_SYNTHETIC_IMAGE_ID
from fpga.matched_v2.reuse.content_patch import graft_routed_init_from_donor, write_patched
from fpga.matched_v2.reuse.decode_words import load_words_hex
from fpga.matched_v2.reuse.fasm_coefficient import patch_parent_fasm_from_donor_coefficients
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed
from fpga.matched_v2.reuse.structural import CROSS_IMAGE_EXCLUDE_CELLS, fingerprints_match
from fpga.matched_v2.reuse.wp03_runner import FEASIBILITY_SEED, run_wp03_single
from fpga.matched_v2.runner.cell import EMIT_IMAGE
from fpga.p_storage.layout import trit_at_word

RESULTS = ROOT / "results" / "matched_v2" / "reuse" / "opaque_eval"
N_TRITS = 16384
TARGETS = ("T16", "B2Q", "REARRANGED_SYNTHETIC")
FAMILIES = ("init_p", "lutram", "bram")
P = 8
SEED = FEASIBILITY_SEED

# WP02 canonical baseline runs (frozen profile, not opaque).
WP02_BASE = ROOT / "results/matched_v2/reuse/eda_runs_wp03"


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


def _trit_mismatch(words_a: list[int], words_b: list[int], *, p: int, depth: int) -> int:
    mm = 0
    for addr in range(depth):
        for lane in range(p):
            if trit_at_word(words_a, p, addr, lane) != trit_at_word(words_b, p, addr, lane):
                mm += 1
    return mm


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


def _timing(run_dir: Path) -> dict[str, Any]:
    log = run_dir / "nextpnr.log"
    if not log.is_file():
        return {"label": "unverified"}
    analyzed = analyze_nextpnr_log(
        log.read_text(errors="replace"),
        target_mhz=100.0,
        routed_json_path=run_dir / "routed.json",
        exit_code=0,
    )
    rec: dict[str, Any] = {
        "routed_fmax_mhz": analyzed.get("routed_fmax_mhz"),
        "slice_lutx": analyzed.get("slice_lutx"),
        "label": "nextpnr_timed",
    }
    if (run_dir / "status_summary.json").is_file():
        stages = {
            s["name"]: s
            for s in json.loads((run_dir / "status_summary.json").read_text()).get("stages", [])
        }
        y, n = stages.get("yosys", {}).get("wall_s"), stages.get("nextpnr", {}).get("wall_s")
        if y is not None and n is not None:
            rec["full_route_wall_s"] = round(float(y) + float(n), 3)
    return rec


def _wp02_baseline_dir(family: str, image: str) -> Path | None:
    d = WP02_BASE / family / f"{image}_OP_{family}_P{P}__seed{SEED}"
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

    parent_run: Path | None = None
    if route:
        os.environ["MATCHED_SYNTH_PROFILE"] = "opaque"
        rep = run_wp03_single(
            image_id="T16",
            family=family,
            out_root=RESULTS / "eda_opaque",
            attempt_id=f"opaque_parent_t16_s{SEED}",
            candidate_label="EXT2 weight-opaque parent T16",
            p=P,
            seed=SEED,
            source_sha=None,
        )
        out["parent_route"] = rep
        parent_run = Path(rep.get("attempt_dir") or "")
        if not (parent_run / "routed.json").is_file():
            return _failure(
                RESULTS / f"opaque_{family}_P{P}_s{SEED}_FAILURE.json",
                "opaque_parent_route_missing_routed_json",
                out,
            )
        out["parent_route_qualified"] = rep.get("terminal_status") == "qualified"

    reuse_rows: dict[str, Any] = {}
    reuse_failures: dict[str, Any] = {}
    for image in TARGETS:
        if image == "T16" or not parent_run:
            continue
        patched_json = RESULTS / "patch_artifacts" / family / f"T16_to_{image}.json"
        donor_routed = _canonical_routed_json(family, image)
        if donor_routed is None:
            reuse_failures[image] = _failure(
                RESULTS / f"opaque_{family}_{image}_P{P}_FAILURE.json",
                reason="missing_canonical_donor_routed_json",
                detail={"family": family, "image": image},
            )
            continue
        parent_doc = json.loads((parent_run / "routed.json").read_text())
        donor_doc = json.loads(donor_routed.read_text())
        patched_doc, patch_rep = graft_routed_init_from_donor(parent_doc, donor_doc)
        write_patched(patched_json, patched_doc)
        fasm_rep: dict[str, Any] = {"skipped": True, "label": "unverified"}
        donor_fasm = _canonical_routed_fasm(family, image)
        if donor_fasm is not None:
            fasm_rep = patch_parent_fasm_from_donor_coefficients(
                parent_run / "routed.fasm",
                donor_fasm,
                patched_json.with_suffix(".fasm"),
            )
        meta_path = synth_work / image / "opaque" / "gen" / "cell_meta.json"
        meta = json.loads(meta_path.read_text())
        depth = int(meta["depth_words"])
        hex_path = synth_work / image / "opaque" / "gen" / "weight_words.hex"
        target_words = load_words_hex(hex_path)[:depth]
        words_rep = read_op_words_from_patched_routed(
            patched_json, family=family, p=P, depth_words=depth
        )
        decoded = words_rep.get("words") or []
        trit_mm = _trit_mismatch(decoded[:depth], target_words, p=P, depth=depth)
        row = {
            "json_patch": patch_rep,
            "fasm": fasm_rep,
            "trit_mismatch_16384": trit_mm,
            "readback_ok": trit_mm == 0
            and (
                fasm_rep.get("skipped")
                or bool(fasm_rep.get("target_coefficient_readback_ok"))
            ),
        }
        if trit_mm != 0:
            reuse_failures[image] = _failure(
                RESULTS / f"opaque_{family}_{image}_P{P}_FAILURE.json",
                "trit_readback_mismatch",
                row,
            )
            continue
        reuse_rows[image] = row

    out["reuse"] = reuse_rows
    if reuse_failures:
        out["reuse_failures"] = reuse_failures

    wp02 = _wp02_baseline_dir(family, "T16")
    if parent_run and wp02:
        out["timing_compare"] = {
            "opaque_parent": _timing(parent_run),
            "wp02_canonical_t16": _timing(wp02),
            "label": "measured_eda",
        }

    sim_gen = synth_work / "B2Q" / "canonical" / "gen"
    if sim_gen.is_dir():
        try:
            out["verilator_smoke"] = run_verilator_smoke(family=family, gen_dir=sim_gen)
        except FileNotFoundError:
            out["verilator_smoke"] = {"ok": False, "skipped": True, "reason": "verilator_missing"}

    out["status"] = "ok" if not reuse_failures and reuse_rows else "failed"
    out["label"] = "measured_eda"
    return out


def _canonical_routed_json(family: str, image: str) -> Path | None:
    fasm = _canonical_routed_fasm(family, image)
    if fasm is not None:
        routed = fasm.parent / "routed.json"
        if routed.is_file():
            return routed
    return None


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
        WP02_BASE / family / f"{image}_OP_{family}_P{P}__seed{SEED}",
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
    report: dict[str, Any] = {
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
    out_path = RESULTS / f"opaque_eval_P{P}_s{SEED}.json"
    RESULTS.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(out_path), "all_ok": all_ok}, indent=2))
    return 0 if all_ok else 1


if __name__ == "__main__":
    raise SystemExit(main())