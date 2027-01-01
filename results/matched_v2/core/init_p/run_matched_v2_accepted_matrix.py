#!/usr/bin/env python3
"""Full INIT-P matched_v2_accepted matrix at WP02 acceptance 0a5d430."""

from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

REPO = Path("/agent/repos/taalas-sim")
COORD = REPO
RTL_SHA = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
RUNNER_SHA = "fda3e11eb86a0b6cc8ac6129f098693903f9b9a9"
LABEL = "matched_v2_accepted"
EMIT_OOC = COORD / "fpga/matched_v2/generator/emit_ooc.py"
ACCEPTED_EMIT_SHA = "37436edcd19ea7a6a8513752790af0f769bfe58825ccd33d539f94f8acdab5ca"
OPENXC7_REV = "68a64b2137d6229599ae149f43c8dfa43235cd26"
CHIPDB_PATH = "/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin"
YOSYS = Path("/home/ubuntu/taalas-ws/yosys-nix/bin")
PARALLEL = int(os.environ.get("ACCEPTED_PARALLEL", "2"))

STAGING = REPO / "results/matched_v2/core/init_p/_staging_matched_v2_accepted"
PUBLISH = REPO / "results/matched_v2/core/init_p/matched_v2_accepted"
REPL_PUBLISH = REPO / "results/matched_v2/replication/P16/init_p/matched_v2_accepted"
INTERV_DIR = REPO / "results/matched_v2/intervention_runs/init_p/matched_v2_accepted/t16_p8_s7_rearranged_synthetic"
FAIL_ARCHIVE = PUBLISH / "archived_failures"
EXPORT = REPO / "scripts/export_wp02_core_t16_receipt.py"

CORE_IMAGES = ("T16", "PR16")
CORE_WIDTHS = (8, 32, 64)
CORE_SEEDS = (7, 13, 29)
WP08_SEEDS = (1, 2, 3, 5, 7, 11, 13, 17, 23, 29)


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for block in iter(lambda: fh.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def chipdb_sha() -> str:
    return sha256_file(Path(CHIPDB_PATH))


def runner_env() -> dict[str, str]:
    env = os.environ.copy()
    openxc7 = COORD / "env/openxc7.sh"
    if not openxc7.is_file():
        openxc7 = Path("/agent/repos/taalas-sim-wp03/env/openxc7.sh")
    proc = subprocess.run(["bash", "-c", f"source '{openxc7}' && env -0"], capture_output=True, check=True)
    for entry in proc.stdout.split(b"\0"):
        if b"=" in entry:
            k, _, v = entry.partition(b"=")
            env[k.decode()] = v.decode()
    env.update({"OPENXC7_ENV": str(openxc7), "CHIPDB": CHIPDB_PATH})
    env["CHIPDB"] = CHIPDB_PATH
    if YOSYS.is_dir():
        env["PATH"] = f"{YOSYS}:{env.get('PATH', '')}"
    return env


def closure(wrapper: dict | None) -> dict:
    c = {
        "label": LABEL,
        "rtl_commit": RTL_SHA,
        "runner_commit": RUNNER_SHA,
        "openxc7_flake_rev": OPENXC7_REV,
        "chipdb_sha256": chipdb_sha(),
        "ooc_emit_ooc_sha256": sha256_file(EMIT_OOC),
        "ooc_wrapper_tag_w": 16,
    }
    if wrapper:
        c["ooc_top_sha256"] = wrapper.get("sha256")
    return c


def locate_ooc_top(attempt_dir: Path) -> Path | None:
    tops = list((attempt_dir / "gen").glob("top_*_P*.sv"))
    if tops:
        return tops[0]
    wt = attempt_dir / "worktree"
    if wt.is_dir():
        tops = sorted(wt.glob(".matched_v2_gen/*/top_*_P*.sv"))
        if tops:
            return tops[0]
    return None


def verify_wrapper(attempt_dir: Path) -> tuple[dict | None, str | None]:
    top = locate_ooc_top(attempt_dir)
    if top is None:
        return None, "missing OOC top"
    text = top.read_text()
    if "[7:0] req_tag" in text or "logic [7:0] rsp_tag" in text:
        return None, "OOC wrapper declares 8-bit tags (expected TAG_W=16)"
    if "[15:0] req_tag" not in text and not (
        "localparam int TAG_W = 16" in text and "[TAG_W-1:0] req_tag" in text
    ):
        return None, "OOC wrapper not TAG_W=16"
    return {"path": str(top), "sha256": sha256_file(top)}, None


def metrics_from_receipt(receipt: dict) -> dict:
    res = receipt.get("resources") or {}
    bel = receipt.get("routed_physical_bels") or res.get("routed_physical_bels") or {}
    census = res.get("yosys_synth_cells") or receipt.get("yosys_synth_cells")
    return {
        "nextpnr_fmax_mhz": res.get("routed_fmax_mhz") or receipt.get("routed_fmax_mhz"),
        "legal_route": (receipt.get("route") or {}).get("legal"),
        "primitive_census": census,
        "packed_lutx": res.get("slice_lutx") or receipt.get("slice_lutx"),
        "route_completed": receipt.get("route_completed"),
        "wire_overuse": res.get("wire_overuse") or bel.get("wire_overuse"),
        "datapath_gate_ok": res.get("datapath_gate_ok"),
    }


def publish_t16_canonical(receipt_path: Path) -> Path:
    proc = subprocess.run(
        [sys.executable, str(EXPORT), str(receipt_path), "--repo", str(REPO)],
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        raise RuntimeError(proc.stderr or proc.stdout)
    return Path(proc.stdout.strip())


def publish_bundle(attempt_dir: Path, dest: Path, row: dict) -> None:
    dest.mkdir(parents=True, exist_ok=True)
    (dest / "terminal_receipt.json").write_text(
        json.dumps({"schema": "matched_v2_accepted_terminal_v1", **row}, indent=2) + "\n"
    )
    for name in ("status_summary.json", "cell_meta.json", "wp02_synthesis_manifest.json", "yosys.time", "nextpnr.time", "nextpnr.log"):
        src = attempt_dir / name
        if src.is_file():
            (dest / name).write_text(src.read_text(errors="replace"))
    rec_pub = attempt_dir / "receipt_publish"
    if rec_pub.is_dir():
        for rec in rec_pub.glob("*.json"):
            (dest / rec.name).write_text(rec.read_text())


def archive_failure(attempt_dir: Path, cell_key: str, row: dict) -> None:
    FAIL_ARCHIVE.mkdir(parents=True, exist_ok=True)
    dest = FAIL_ARCHIVE / cell_key.replace("/", "__")
    if dest.exists():
        shutil.rmtree(dest)
    shutil.copytree(attempt_dir, dest, ignore=shutil.ignore_patterns("worktree"))
    (dest / "failure_record.json").write_text(json.dumps(row, indent=2) + "\n")


def publish_dest(scope: str, image: str, p: int, seed: int) -> Path:
    if scope == "core":
        if image == "T16" and p in (8, 64):
            return REPO / f"results/matched_v2/core/init_p/P{p}/s{seed}/T16/p_storage_P{p}_init_p_s{seed}.json"
        return PUBLISH / f"P{p}" / f"s{seed}" / image / "terminal_receipt.json"
    if scope == "wp08":
        return REPL_PUBLISH / f"s{seed}" / image / "terminal_receipt.json"
    return INTV_DIR / "terminal_receipt.json"


def already_published(scope: str, image: str, p: int, seed: int) -> bool:
    dest = publish_dest(scope, image, p, seed)
    if scope == "core" and image == "T16" and p in (8, 64):
        if not dest.is_file():
            return False
        doc = json.loads(dest.read_text())
        return (doc.get("inputs") or {}).get("git_head") == RTL_SHA
    return dest.is_file()


def row_from_qualified_attempt(
    attempt_dir: Path,
    *,
    scope: str,
    image: str,
    p: int,
    seed: int,
    cell_key: str,
) -> dict | None:
    summary_path = attempt_dir / "status_summary.json"
    if not summary_path.is_file():
        return None
    ev = json.loads(summary_path.read_text())
    if ev.get("terminal_status") != "qualified":
        return None
    wrapper, werr = verify_wrapper(attempt_dir)
    if werr:
        return None
    row: dict = {
        "scope": scope,
        "image_id": image,
        "p": p,
        "seed": seed,
        "cell_key": cell_key,
        "terminal_status": "qualified",
        "attempt_dir": str(attempt_dir),
        "attempt_count": 1,
        "implementation_closure": closure(wrapper),
        "reused_staging": True,
    }
    stages = {s["name"]: s for s in ev.get("stages", [])}
    row["yosys_wall_s"] = stages.get("yosys", {}).get("wall_s")
    row["nextpnr_wall_s"] = stages.get("nextpnr", {}).get("wall_s")
    receipt_path = ev.get("receipt_path")
    if receipt_path and Path(receipt_path).is_file():
        receipt = json.loads(Path(receipt_path).read_text())
        row.update(metrics_from_receipt(receipt))
        row["receipt_path"] = receipt_path
    return row


def publish_qualified_row(attempt_dir: Path, scope: str, image: str, p: int, seed: int, row: dict) -> None:
    receipt_path = Path(row["receipt_path"])
    if scope == "core":
        if image == "T16" and p in (8, 64):
            publish_t16_canonical(receipt_path)
        else:
            publish_bundle(attempt_dir, PUBLISH / f"P{p}" / f"s{seed}" / image, row)
    elif scope == "wp08":
        publish_bundle(attempt_dir, REPL_PUBLISH / f"s{seed}" / image, row)


def canonical_t16_exists(p: int, seed: int) -> bool:
    path = REPO / f"results/matched_v2/core/init_p/P{p}/s{seed}/T16/p_storage_P{p}_init_p_s{seed}.json"
    if not path.is_file():
        return False
    doc = json.loads(path.read_text())
    return (doc.get("inputs") or {}).get("git_head") == RTL_SHA


def run_cell(image: str, p: int, seed: int, env: dict[str, str], *, scope: str, attempt_tag: str) -> dict:
    cell_key = f"{scope}/{image}/P{p}/s{seed}"
    if already_published(scope, image, p, seed):
        dest = publish_dest(scope, image, p, seed)
        if scope == "core" and image == "T16" and p in (8, 64):
            doc = json.loads(dest.read_text())
            m = metrics_from_receipt(doc)
            return {
                "scope": scope,
                "image_id": image,
                "p": p,
                "seed": seed,
                "cell_key": cell_key,
                "terminal_status": "qualified",
                "skipped": "already_published",
                "receipt_path": str(dest),
                "attempt_count": 0,
                "implementation_closure": closure(None),
                **m,
            }
        prev = json.loads(dest.read_text())
        prev.setdefault("cell_key", cell_key)
        prev.setdefault("attempt_count", 0)
        prev["skipped"] = "already_published"
        if prev.get("terminal_status") is None:
            prev["terminal_status"] = "qualified"
        return prev

    attempt_dir = STAGING / f"{image}_OP_init_p_P{p}__seed{seed}" / attempt_tag
    reused = row_from_qualified_attempt(
        attempt_dir, scope=scope, image=image, p=p, seed=seed, cell_key=cell_key
    )
    if reused:
        publish_qualified_row(attempt_dir, scope, image, p, seed, reused)
        return reused

    if image == "T16" and p in (8, 64) and canonical_t16_exists(p, seed):
        path = REPO / f"results/matched_v2/core/init_p/P{p}/s{seed}/T16/p_storage_P{p}_init_p_s{seed}.json"
        doc = json.loads(path.read_text())
        m = metrics_from_receipt(doc)
        return {
            "scope": scope,
            "image_id": image,
            "p": p,
            "seed": seed,
            "cell_key": cell_key,
            "terminal_status": "qualified",
            "skipped": "canonical_t16_already_published",
            "receipt_path": str(path),
            "attempt_count": 0,
            "implementation_closure": closure(None),
            **m,
        }

    attempt_num = 1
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
            "init_p",
            "--p",
            str(p),
            "--seed",
            str(seed),
            "--candidate-label",
            LABEL,
            "--out-root",
            str(STAGING),
            "--attempt-id",
            attempt_tag,
        ],
        cwd=COORD,
        env=env,
        capture_output=True,
        text=True,
        check=False,
    )
    attempt_dir = STAGING / f"{image}_OP_init_p_P{p}__seed{seed}" / attempt_tag
    wrapper, werr = verify_wrapper(attempt_dir)
    row: dict = {
        "scope": scope,
        "image_id": image,
        "p": p,
        "seed": seed,
        "cell_key": cell_key,
        "runner_exit": proc.returncode,
        "attempt_dir": str(attempt_dir),
        "attempt_count": attempt_num,
        "implementation_closure": closure(wrapper),
    }
    summary_path = attempt_dir / "status_summary.json"
    if not summary_path.is_file():
        row["terminal_status"] = "invalid"
        row["reason"] = "missing status_summary"
        row["stderr_tail"] = (proc.stderr or "")[-2000:]
        archive_failure(attempt_dir, cell_key, row)
        return row

    ev = json.loads(summary_path.read_text())
    if ev.get("terminal_status") == "qualified" and werr:
        werr = None
        wrapper, _ = verify_wrapper(attempt_dir)
        row["implementation_closure"] = closure(wrapper)
    elif werr:
        row["terminal_status"] = "invalid"
        row["reason"] = werr
        row["stderr_tail"] = (proc.stderr or "")[-2000:]
        archive_failure(attempt_dir, cell_key, row)
        return row

    row["terminal_status"] = ev.get("terminal_status")
    stages = {s["name"]: s for s in ev.get("stages", [])}
    row["yosys_wall_s"] = stages.get("yosys", {}).get("wall_s")
    row["nextpnr_wall_s"] = stages.get("nextpnr", {}).get("wall_s")
    receipt_path = ev.get("receipt_path")
    if receipt_path and Path(receipt_path).is_file():
        receipt = json.loads(Path(receipt_path).read_text())
        row.update(metrics_from_receipt(receipt))
        row["receipt_path"] = receipt_path

    if row.get("terminal_status") != "qualified":
        archive_failure(attempt_dir, cell_key, row)
        return row

    publish_qualified_row(attempt_dir, scope, image, p, seed, row)
    return row


def run_intervention(env: dict[str, str]) -> dict:
    script = REPO / "results/matched_v2/intervention_runs/init_p/shadow_intervention_accepted.py"
    proc = subprocess.run([sys.executable, str(script)], env={**env, "MATCHED_RTL_SHA": RTL_SHA}, capture_output=True, text=True)
    intv_path = INTERV_DIR / "terminal_receipt.json"
    if intv_path.is_file():
        return json.loads(intv_path.read_text())
    return {"scope": "intervention", "terminal_status": "invalid", "stderr": (proc.stderr or "")[-2000:]}


def main() -> int:
    if sha256_file(EMIT_OOC) != ACCEPTED_EMIT_SHA:
        print("pin coordinator emit_ooc to 0a5d430 before run", file=sys.stderr)
        return 2
    env = runner_env()
    jobs: list[tuple] = []
    for image in CORE_IMAGES:
        for p in CORE_WIDTHS:
            for seed in CORE_SEEDS:
                jobs.append(("core", image, p, seed, f"acc_{image}_P{p}_s{seed}"))
    for seed in WP08_SEEDS:
        jobs.append(("wp08", "T16", 16, seed, f"acc_wp08_P16_s{seed}"))

    started = time.time()
    rows: list[dict] = []
    with ThreadPoolExecutor(max_workers=PARALLEL) as pool:
        futs = {pool.submit(run_cell, img, p, s, env, scope=sc, attempt_tag=tag): (sc, img, p, s) for sc, img, p, s, tag in jobs}
        for fut in as_completed(futs):
            rows.append(fut.result())
            print(json.dumps(rows[-1], indent=2), flush=True)

    intervention = run_intervention(env)
    rows.append(intervention)

    qualified = sum(1 for r in rows if r.get("terminal_status") == "qualified")
    summary = {
        "label": LABEL,
        "rtl_commit": RTL_SHA,
        "cell_count": len(jobs) + 1,
        "qualified": qualified,
        "failed": sum(1 for r in rows if r.get("terminal_status") == "failed"),
        "invalid": sum(1 for r in rows if r.get("terminal_status") not in ("qualified", "failed")),
        "total_attempts": sum(r.get("attempt_count", 1) for r in rows if isinstance(r.get("attempt_count"), int)),
        "total_wall_s": int(time.time() - started),
        "parallelism": PARALLEL,
        "cells": sorted(rows, key=lambda r: (r.get("scope", ""), r.get("image_id", ""), r.get("p", 0), r.get("seed", 0))),
    }
    PUBLISH.mkdir(parents=True, exist_ok=True)
    (PUBLISH / "matrix_summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    return 0 if summary["invalid"] == 0 and summary["failed"] == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())