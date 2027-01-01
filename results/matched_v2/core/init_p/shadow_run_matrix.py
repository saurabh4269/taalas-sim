#!/usr/bin/env python3
"""INIT-P shadow matrix driver (pre-acceptance). Runs on wp03 coordinator checkout."""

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
RTL_SHA = os.environ.get("MATCHED_RTL_SHA", "a2707890601b85bfd9ed3d2ec113faa1e48fdaf1")
RUNNER_SHA = os.environ.get("MATCHED_RUNNER_SHA", "fda3e11eb86a0b6cc8ac6129f098693903f9b9a9")
OPENXC7_REV = "68a64b2137d6229599ae149f43c8dfa43235cd26"
LABEL = "pre-acceptance shadow"
FAMILY = "init_p"
IMAGES = ("T16", "PR16")
WIDTHS = (8, 32, 64)
SEEDS = (7, 13, 29)
PARALLEL = int(os.environ.get("SHADOW_PARALLEL", "2"))
SBG484_CHIPDB = (
    "/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin"
)
YOSYS_BIN = Path("/home/ubuntu/taalas-ws/yosys-nix/bin")

RUN_STAGING = SHADOW / "results/matched_v2/core/init_p/_staging"
CORE_ROOT = SHADOW / "results/matched_v2/core/init_p"


def closure_record(chipdb_sha: str | None) -> dict:
    return {
        "label": LABEL,
        "rtl_commit": RTL_SHA,
        "generator_commit_executed": RUNNER_SHA,
        "generator_commit_rtl_pin": RTL_SHA,
        "runner_commit": RUNNER_SHA,
        "constraints": {"part": "xc7a200tsbg484-1", "period_ns": 10.0},
        "openxc7_flake_rev": OPENXC7_REV,
        "chipdb_sha256": chipdb_sha,
        "note": "Generator executes on runner checkout (absolute weight hex fix); RTL worktree at rtl_commit.",
    }


def chipdb_sha() -> str | None:
    env = COORD / "env/openxc7.sh"
    if not env.is_file():
        return None
    text = env.read_text()
    for line in text.splitlines():
        if "CHIPDB=" in line or "ARTIX7_CHIPDB" in line:
            pass
    chipdb = os.environ.get("CHIPDB")
    if not chipdb and env.is_file():
        subprocess.run(["bash", "-c", f"source {env} && printf %s \"$CHIPDB\""], capture_output=True)
    proc = subprocess.run(
        ["bash", "-c", f"source '{env}' && printf '%s' \"$CHIPDB\""],
        capture_output=True,
        text=True,
        check=False,
    )
    path = proc.stdout.strip()
    if Path(SBG484_CHIPDB).is_file():
        path = SBG484_CHIPDB
    elif not path or not Path(path).is_file():
        return None
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for block in iter(lambda: fh.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def cell_coords() -> list[tuple[str, int, int]]:
    out = []
    for image in IMAGES:
        for p in WIDTHS:
            for seed in SEEDS:
                out.append((image, p, seed))
    return out


def run_one(image: str, p: int, seed: int, chipdb_sha256: str | None) -> dict:
    attempt = f"shadow_{image}_P{p}_s{seed}"
    out_root = RUN_STAGING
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
    if Path(SBG484_CHIPDB).is_file():
        env["CHIPDB"] = SBG484_CHIPDB
    if YOSYS_BIN.is_dir():
        env["PATH"] = f"{YOSYS_BIN}:{env.get('PATH', '')}"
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
            str(out_root),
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
    attempt_dir = out_root / cell_id.replace("::", "__") / attempt
    summary_path = attempt_dir / "status_summary.json"
    row: dict = {
        "image_id": image,
        "p": p,
        "seed": seed,
        "family": FAMILY,
        "runner_exit": proc.returncode,
        "attempt_dir": str(attempt_dir),
        "implementation_closure": closure_record(chipdb_sha256),
    }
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
        row["nextpnr_fmax_mhz"] = receipt.get("routed_fmax_mhz")
        row["timing_evidence"] = receipt.get("routed_fmax_mhz_label")
        row["eda_label"] = receipt.get("label")
        row["legal_route"] = receipt.get("route_legal")
        row["primitive_census"] = receipt.get("yosys_synth_cells")
        row["packed_lutx"] = receipt.get("slice_lutx")
        bel = receipt.get("routed_physical_bels") or {}
        row["occupied_sites_digest"] = bel.get("occupied_sites_digest") or bel.get("digest")
        row["occupied_lut_positions"] = bel.get("occupied_lut_positions")
    publish_cell(image, p, seed, attempt_dir, row)
    return row


def publish_cell(image: str, p: int, seed: int, attempt_dir: Path, row: dict) -> None:
    dest = CORE_ROOT / f"P{p}" / f"s{seed}" / image
    dest.mkdir(parents=True, exist_ok=True)
    terminal = {
        "schema": "matched_v2_shadow_terminal_v1",
        **row,
    }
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
    rec_pub = attempt_dir / "receipt_publish"
    if rec_pub.is_dir():
        for rec in rec_pub.glob("*.json"):
            (dest / rec.name).write_text(rec.read_text())


def main() -> int:
    chip = chipdb_sha()
    coords = cell_coords()
    started = time.time()
    rows: list[dict] = []
    with ThreadPoolExecutor(max_workers=PARALLEL) as pool:
        futures = {pool.submit(run_one, *c, chip): c for c in coords}
        for fut in as_completed(futures):
            rows.append(fut.result())
            print(json.dumps(rows[-1], indent=2), flush=True)
    rows.sort(key=lambda r: (r["image_id"], r["p"], r["seed"]))
    summary = {
        "label": LABEL,
        "cell_count": len(rows),
        "qualified": sum(1 for r in rows if r.get("terminal_status") == "qualified"),
        "failed": sum(1 for r in rows if r.get("terminal_status") == "failed"),
        "invalid": sum(1 for r in rows if r.get("terminal_status") not in ("qualified", "failed")),
        "total_wall_s": int(time.time() - started),
        "parallelism": PARALLEL,
        "cells": rows,
    }
    CORE_ROOT.mkdir(parents=True, exist_ok=True)
    (CORE_ROOT / "shadow_matrix_summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps(summary, indent=2))
    return 0 if summary["invalid"] == 0 and summary["failed"] == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())