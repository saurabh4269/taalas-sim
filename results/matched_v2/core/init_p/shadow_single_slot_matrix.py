#!/usr/bin/env python3
"""INIT-P single_slot_shadow matrix on codex/wp02-single-slot @ 5ac4cf6."""

from __future__ import annotations

import hashlib
import json
import os
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

COORD = Path(os.environ.get("MATCHED_COORD_ROOT", "/agent/repos/taalas-sim-wp03"))
SHADOW = Path(os.environ.get("MATCHED_SHADOW_ROOT", "/agent/repos/taalas-sim"))
RTL_SHA = os.environ.get("MATCHED_RTL_SHA", "5ac4cf63f32954251e6b462a64df86587f4fdaa5")
RUNNER_SHA = os.environ.get("MATCHED_RUNNER_SHA", "fda3e11eb86a0b6cc8ac6129f098693903f9b9a9")
OPENXC7_REV = "68a64b2137d6229599ae149f43c8dfa43235cd26"
LABEL = "single_slot_shadow"
FAMILY = "init_p"
EMIT_OOC_PATH = COORD / "fpga/matched_v2/generator/emit_ooc.py"
OOC_TAG_W = 16
CORE_IMAGES = ("T16", "PR16")
CORE_WIDTHS = (8, 32, 64)
CORE_SEEDS = (7, 13, 29)
WP08_IMAGE = "T16"
WP08_P = 16
WP08_SEEDS = (1, 2, 3, 5, 7, 11, 13, 17, 23, 29)
PARALLEL = int(os.environ.get("SHADOW_PARALLEL", "2"))
SBG484_CHIPDB = (
    "/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin"
)
YOSYS_BIN = Path("/home/ubuntu/taalas-ws/yosys-nix/bin")

RUN_STAGING = SHADOW / "results/matched_v2/core/init_p/_staging_single_slot"
CORE_PUBLISH = SHADOW / "results/matched_v2/core/init_p/single_slot_shadow"
REPL_PUBLISH = SHADOW / "results/matched_v2/replication/P16/init_p/single_slot_shadow"


def file_sha256(path: Path) -> str | None:
    if not path.is_file():
        return None
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for block in iter(lambda: fh.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def closure_record(chipdb_sha: str | None, wrapper: dict | None) -> dict:
    base = {
        "label": LABEL,
        "rtl_commit": RTL_SHA,
        "rtl_branch": "codex/wp02-single-slot",
        "generator_commit_executed": RUNNER_SHA,
        "generator_commit_rtl_pin": RTL_SHA,
        "runner_commit": RUNNER_SHA,
        "constraints": {"part": "xc7a200tsbg484-1", "period_ns": 10.0},
        "openxc7_flake_rev": OPENXC7_REV,
        "chipdb_sha256": chipdb_sha,
        "ooc_wrapper_tag_w": OOC_TAG_W,
        "ooc_emit_ooc_sha256": file_sha256(EMIT_OOC_PATH),
        "ooc_emit_ooc_pin": f"{RTL_SHA}:fpga/matched_v2/generator/emit_ooc.py",
        "note": (
            "OOC top generated from coordinator emit_ooc pinned to RTL TAG_W=16 "
            "(prior shadow passes used fda3e11 8-bit tags vs 16-bit RTL)."
        ),
    }
    if wrapper:
        base["ooc_top_path"] = wrapper.get("path")
        base["ooc_top_sha256"] = wrapper.get("sha256")
    return base


def chipdb_sha() -> str | None:
    return file_sha256(Path(SBG484_CHIPDB))


def runner_env(chipdb_sha256: str | None) -> dict[str, str]:
    env = os.environ.copy()
    openxc7 = COORD / "env/openxc7.sh"
    if openxc7.is_file():
        proc = subprocess.run(
            ["bash", "-c", f"source '{openxc7}' && env -0"],
            capture_output=True,
            check=False,
        )
        if proc.returncode == 0:
            for entry in proc.stdout.split(b"\0"):
                if b"=" in entry:
                    k, _, v = entry.partition(b"=")
                    env[k.decode()] = v.decode()
    env["OPENXC7_ENV"] = str(openxc7)
    env["CHIPDB"] = SBG484_CHIPDB
    if YOSYS_BIN.is_dir():
        env["PATH"] = f"{YOSYS_BIN}:{env.get('PATH', '')}"
    return env


def verify_ooc_wrapper(attempt_dir: Path) -> tuple[dict | None, str | None]:
    tops = list((attempt_dir / "gen").glob("top_*_P*.sv"))
    if not tops:
        return None, "missing OOC top in gen/"
    top = tops[0]
    text = top.read_text()
    if "[7:0] req_tag" in text or "logic [7:0] rsp_tag" in text:
        return None, "OOC wrapper declares 8-bit tags (expected TAG_W=16)"
    if "[15:0] req_tag" not in text:
        return None, "OOC wrapper missing [15:0] req_tag"
    return {"path": str(top), "sha256": file_sha256(top)}, None


def publish_bundle(attempt_dir: Path, dest: Path, row: dict) -> None:
    dest.mkdir(parents=True, exist_ok=True)
    terminal = {"schema": "matched_v2_shadow_terminal_v1", **row}
    (dest / "terminal_receipt.json").write_text(json.dumps(terminal, indent=2) + "\n")
    for name in (
        "status_summary.json",
        "cell_meta.json",
        "wp02_synthesis_manifest.json",
        "yosys.time",
        "nextpnr.time",
        "nextpnr.log",
    ):
        src = attempt_dir / name
        if src.is_file():
            (dest / name).write_text(src.read_text(errors="replace"))
    gen = attempt_dir / "gen"
    if gen.is_dir():
        for top in gen.glob("top_*_P*.sv"):
            (dest / top.name).write_text(top.read_text())
    rec_pub = attempt_dir / "receipt_publish"
    if rec_pub.is_dir():
        for rec in rec_pub.glob("*.json"):
            (dest / rec.name).write_text(rec.read_text())


def run_cell(
    image: str,
    p: int,
    seed: int,
    chipdb_sha256: str | None,
    *,
    scope: str,
    attempt_tag: str,
) -> dict:
    attempt = attempt_tag
    env = runner_env(chipdb_sha256)
    proc = subprocess.run(
        [
            sys.executable,
            "-m",
            "fpga.matched_v2.runner.cli",
            "run-single",
            "--source-sha",
            RTL_SHA,
            "--image",
            image,
            "--family",
            FAMILY,
            "--p",
            str(p),
            "--seed",
            str(seed),
            "--candidate-label",
            LABEL,
            "--out-root",
            str(RUN_STAGING),
            "--attempt-id",
            attempt,
        ],
        cwd=COORD,
        env=env,
        capture_output=True,
        text=True,
        check=False,
    )
    cell_id = f"{image}_OP_{FAMILY}_P{p}__seed{seed}"
    attempt_dir = RUN_STAGING / cell_id.replace("::", "__") / attempt
    summary_path = attempt_dir / "status_summary.json"
    wrapper, werr = verify_ooc_wrapper(attempt_dir)
    row: dict = {
        "scope": scope,
        "image_id": image,
        "p": p,
        "seed": seed,
        "family": FAMILY,
        "runner_exit": proc.returncode,
        "attempt_dir": str(attempt_dir),
        "implementation_closure": closure_record(chipdb_sha256, wrapper),
    }
    if werr:
        row["terminal_status"] = "invalid"
        row["reason"] = werr
        return row
    if not summary_path.is_file():
        row["terminal_status"] = "invalid"
        row["reason"] = "missing status_summary.json"
        row["stderr_tail"] = proc.stderr[-2000:] if proc.stderr else None
        return row
    ev = json.loads(summary_path.read_text())
    row["terminal_status"] = ev.get("terminal_status")
    row["terminal_classification"] = ev.get("terminal_classification")
    stages = {s["name"]: s for s in ev.get("stages", [])}
    row["yosys_wall_s"] = stages.get("yosys", {}).get("wall_s")
    row["yosys_peak_rss_kib"] = stages.get("yosys", {}).get("peak_rss_kib")
    row["nextpnr_wall_s"] = stages.get("nextpnr", {}).get("wall_s")
    row["nextpnr_peak_rss_kib"] = stages.get("nextpnr", {}).get("peak_rss_kib")
    receipt_path = ev.get("receipt_path")
    if receipt_path and Path(receipt_path).is_file():
        receipt = json.loads(Path(receipt_path).read_text())
        row["receipt_path"] = receipt_path
        res = receipt.get("resources") or {}
        bel = receipt.get("routed_physical_bels") or {}
        row["nextpnr_fmax_mhz"] = receipt.get("routed_fmax_mhz") or res.get("routed_fmax_mhz")
        row["timing_evidence"] = receipt.get("routed_fmax_mhz_label") or res.get("routed_fmax_mhz_label")
        row["eda_label"] = receipt.get("label")
        row["legal_route"] = receipt.get("route_legal")
        if row["legal_route"] is None:
            row["legal_route"] = (receipt.get("route") or {}).get("legal")
        row["primitive_census"] = receipt.get("yosys_synth_cells") or res.get("yosys_synth_cells")
        row["packed_lutx"] = receipt.get("slice_lutx") or res.get("slice_lutx")
        row["occupied_sites_digest"] = bel.get("occupied_sites_digest") or bel.get("digest")
        row["occupied_lut_positions"] = bel.get("occupied_lut_positions")
    if scope == "core":
        publish_bundle(attempt_dir, CORE_PUBLISH / f"P{p}" / f"s{seed}" / image, row)
    else:
        publish_bundle(attempt_dir, REPL_PUBLISH / f"s{seed}" / image, row)
    return row


def run_intervention(chipdb_sha256: str | None) -> dict:
    env = os.environ.copy()
    env["MATCHED_RTL_SHA"] = RTL_SHA
    env["SINGLE_SLOT_LABEL"] = LABEL
    env["SINGLE_SLOT_CHIPDB_SHA"] = chipdb_sha256 or ""
    script = SHADOW / "results/matched_v2/intervention_runs/init_p/shadow_intervention_single_slot.py"
    proc = subprocess.run(
        [sys.executable, str(script)],
        env=env,
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        return {
            "scope": "intervention",
            "terminal_status": "invalid",
            "stderr_tail": proc.stderr[-3000:] if proc.stderr else None,
        }
    out_path = (
        SHADOW
        / "results/matched_v2/intervention_runs/init_p/single_slot_shadow/t16_p8_s7_rearranged_synthetic/terminal_receipt.json"
    )
    if out_path.is_file():
        return json.loads(out_path.read_text())
    return {"scope": "intervention", "terminal_status": "invalid", "reason": "missing terminal receipt"}


def main() -> int:
    emit_sha = file_sha256(EMIT_OOC_PATH)
    if not EMIT_OOC_PATH.read_text().count("[15:0] req_tag"):
        print("coordinator emit_ooc missing 16-bit tags; pin to 5ac4cf6 before run", file=sys.stderr)
        return 2
    chip = chipdb_sha()
    jobs: list[tuple] = []
    for image in CORE_IMAGES:
        for p in CORE_WIDTHS:
            for seed in CORE_SEEDS:
                jobs.append(("core", image, p, seed, f"slot_{image}_P{p}_s{seed}"))
    for seed in WP08_SEEDS:
        jobs.append(("wp08", WP08_IMAGE, WP08_P, seed, f"slot_wp08_T16_P16_s{seed}"))

    started = time.time()
    rows: list[dict] = []
    with ThreadPoolExecutor(max_workers=PARALLEL) as pool:
        futures = {
            pool.submit(run_cell, img, p, seed, chip, scope=scope, attempt_tag=tag): (scope, img, p, seed)
            for scope, img, p, seed, tag in jobs
        }
        for fut in as_completed(futures):
            rows.append(fut.result())
            print(json.dumps(rows[-1], indent=2), flush=True)

    intervention = run_intervention(chip)
    rows.append(intervention)
    print(json.dumps(intervention, indent=2), flush=True)

    rows.sort(key=lambda r: (r.get("scope", ""), r.get("image_id", ""), r.get("p", 0), r.get("seed", 0)))
    summary = {
        "label": LABEL,
        "rtl_commit": RTL_SHA,
        "ooc_emit_ooc_sha256": emit_sha,
        "cell_count": len(jobs) + 1,
        "qualified": sum(1 for r in rows if r.get("terminal_status") == "qualified"),
        "failed": sum(1 for r in rows if r.get("terminal_status") == "failed"),
        "invalid": sum(1 for r in rows if r.get("terminal_status") not in ("qualified", "failed")),
        "total_wall_s": int(time.time() - started),
        "parallelism": PARALLEL,
        "cells": rows,
    }
    CORE_PUBLISH.mkdir(parents=True, exist_ok=True)
    (CORE_PUBLISH / "shadow_matrix_summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    return 0 if summary["invalid"] == 0 and summary["failed"] == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())