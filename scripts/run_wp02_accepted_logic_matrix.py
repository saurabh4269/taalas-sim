#!/usr/bin/env python3
"""Run full 29-cell LOGIC matrix at WP02 acceptance 0a5d430 (matched_v2_accepted)."""
from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
import tarfile
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime, timezone
from pathlib import Path

EXEC = Path("/agent/repos/taalas-sim-exec-accept")
PYTHON_BIN = Path("/agent/repos/taalas-sim-exec/.venv/bin/python")
REPO = Path(__file__).resolve().parents[1]
WP02_ACCEPT = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
RUNNER_SHA = "fda3e11eb86a0b6cc8ac6129f098693903f9b9a9"
EMIT_OOC_SHA = "37436edcd19ea7a6a8513752790af0f769bfe58825ccd33d539f94f8acdab5ca"
UNIT_SHA = "986ed8b29849349a65bcb7b9c6d5f6d9ca24dc491552c647db94ba80608d486d"
LABEL = "matched_v2_accepted"
CHIPDB = "/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin"
ARCHIVE_ROOT = REPO / "results/matched_v2/core/logic/failed_attempts_archive"
EXPORT_SCRIPT = REPO / "scripts/export_wp02_core_t16_receipt.py"
def default_parallel() -> int:
    n = os.cpu_count() or 4
    return max(1, min(n, 8))


PAR = int(os.environ.get("SHADOW_PARALLEL", str(default_parallel())))


def exec_sha() -> str:
    return subprocess.check_output(["git", "-C", str(EXEC), "rev-parse", "HEAD"], text=True).strip()


def env() -> dict[str, str]:
    e = os.environ.copy()
    e["PYTHON"] = str(PYTHON_BIN)
    ox = "/agent/repos/taalas-sim-exec/env/openxc7.sh"
    e["OPENXC7_ENV"] = ox
    p = subprocess.run(["bash", "-lc", f"source {ox}; env"], capture_output=True, text=True)
    for line in p.stdout.splitlines():
        if "=" in line:
            k, _, v = line.partition("=")
            if k in ("PATH", "CHIPDB", "NEXTPNR_XILINX_DIR", "PRJXRAY_DB_DIR"):
                e[k] = v
    e["CHIPDB"] = CHIPDB
    e["PATH"] = f"/home/ubuntu/taalas-ws/yosys-nix/bin:/agent/repos/taalas-sim-exec/env/openxc7-bin:{e.get('PATH', '')}"
    return e


def chipdb_sha() -> str:
    h = hashlib.sha256()
    with open(CHIPDB, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def gen_hashes(attempt_dir: Path) -> dict[str, str]:
    gen = attempt_dir / "gen"
    if not gen.is_dir():
        return {}
    return {
        str(p.relative_to(gen)): hashlib.sha256(p.read_bytes()).hexdigest()
        for p in gen.rglob("*")
        if p.is_file()
    }


def closure(exec_sha: str, chipdb: str, gen_hashes_map: dict[str, str] | None = None) -> dict:
    c = {
        "receipt_label": LABEL,
        "rtl_commit": WP02_ACCEPT,
        "generator_commit": WP02_ACCEPT,
        "wp02_acceptance_sha": WP02_ACCEPT,
        "runner_commit": RUNNER_SHA,
        "exec_worktree_sha": exec_sha,
        "accepted_emit_ooc_py_sha256": EMIT_OOC_SHA,
        "accepted_matched_weight_unit_sv_sha256": UNIT_SHA,
        "constraints": {"period_ns": 10, "part": "xc7a200tsbg484-1", "label": "OOC_100MHz"},
        "openxc7_flake_rev": "68a64b2137d6229599ae149f43c8dfa43235cd26",
        "chipdb_sha256": chipdb,
        "carryover_from_single_slot_shadow": False,
        "carryover_gen_byte_identical": False,
    }
    if gen_hashes_map:
        c["generated_file_sha256"] = gen_hashes_map
    return c


def attempt_count(cell_parent: Path) -> int:
    if not cell_parent.is_dir():
        return 0
    return sum(1 for d in cell_parent.iterdir() if d.is_dir() and d.name.startswith("accept_"))


def failure_message(attempt_dir: Path, ev: dict) -> str:
    parts = [
        ev.get("terminal_status", "unknown"),
        ev.get("terminal_classification", ""),
    ]
    for st in ev.get("stages") or []:
        if st.get("exit_code") not in (0, None):
            parts.append(f"{st.get('name')}_exit_{st.get('exit_code')}")
    for chk in ev.get("integrity_checks") or []:
        if not chk.get("ok"):
            parts.append(chk.get("check", "?"))
    nlog = attempt_dir / "nextpnr.log"
    if nlog.is_file():
        tail = nlog.read_text(errors="replace")[-2000:]
        for needle in ("ERROR:", "ERROR", "combinational loop", "Unroutable"):
            if needle in tail:
                idx = tail.rfind(needle)
                parts.append(tail[idx : idx + 200].split("\n")[0][:180])
                break
    return "; ".join(p for p in parts if p)


def archive_failed(attempt_dir: Path, error: str) -> str | None:
    if not attempt_dir.is_dir():
        return None
    ARCHIVE_ROOT.mkdir(parents=True, exist_ok=True)
    aid = attempt_dir.name
    dest = ARCHIVE_ROOT / aid
    if dest.exists():
        shutil.rmtree(dest)
    shutil.copytree(
        attempt_dir,
        dest,
        ignore=shutil.ignore_patterns("worktree", "*.pyc", "__pycache__"),
        dirs_exist_ok=True,
    )
    meta = {
        "archived_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "attempt_dir": str(attempt_dir.relative_to(REPO)),
        "error": error,
    }
    (dest / "archive_error.json").write_text(json.dumps(meta, indent=2) + "\n")
    tar_path = ARCHIVE_ROOT / f"{aid}.tar.gz"
    with tarfile.open(tar_path, "w:gz") as tar:
        tar.add(dest, arcname=aid)
    return str(tar_path.relative_to(REPO))


def metrics_from_attempt(attempt_dir: Path, ev: dict) -> dict:
    rec = {}
    rp = ev.get("receipt_path")
    if rp and Path(rp).is_file():
        rec = json.loads(Path(rp).read_text())
    elif (attempt_dir / "receipt_publish").is_dir():
        pubs = list((attempt_dir / "receipt_publish").glob("*.json"))
        if pubs:
            rec = json.loads(pubs[0].read_text())
    res = rec.get("resources") or {}
    stages = {s["name"]: s for s in ev.get("stages") or []}
    return {
        "routed_fmax_mhz": res.get("routed_fmax_mhz"),
        "route_legal": rec.get("route_legal"),
        "slice_lutx": res.get("slice_lutx"),
        "lut_cells_yosys": res.get("lut_cells_yosys"),
        "yosys_wall_s": stages.get("yosys", {}).get("wall_s"),
        "nextpnr_wall_s": stages.get("nextpnr", {}).get("wall_s"),
    }


def patch_receipts(attempt_dir: Path) -> None:
    for rp in (attempt_dir / "receipt_publish").glob("*.json"):
        rec = json.loads(rp.read_text())
        rec["receipt_label"] = LABEL
        rec["wp02_acceptance_sha"] = WP02_ACCEPT
        rec["accepted_emit_ooc_py_sha256"] = EMIT_OOC_SHA
        rp.write_text(json.dumps(rec, indent=2) + "\n")


def maybe_export_t16(attempt_dir: Path, ev: dict, image: str, p: int) -> str | None:
    if image != "T16" or p not in (8, 64):
        return None
    if ev.get("terminal_status") != "qualified":
        return None
    rp = ev.get("receipt_path")
    if not rp:
        pubs = list((attempt_dir / "receipt_publish").glob("*.json"))
        rp = str(pubs[0]) if pubs else None
    if not rp:
        return None
    out = subprocess.check_output(
        [str(PYTHON_BIN), str(EXPORT_SCRIPT), rp],
        text=True,
    ).strip()
    return out


def run_cell(
    image: str,
    p: int,
    seed: int,
    out_root: Path,
    aid: str,
    kind: str,
    e: dict,
    exec_sha_val: str,
    chipdb: str,
) -> dict:
    cell_parent = out_root / f"{image}_OP_logic_P{p}__seed{seed}"
    attempt_dir = cell_parent / aid
    row: dict = {
        "image": image,
        "p": p,
        "seed": seed,
        "kind": kind,
        "attempt_id": aid,
        "attempt_path": str(attempt_dir.relative_to(REPO)),
    }
    if (attempt_dir / "status_summary.json").is_file():
        ev = json.loads((attempt_dir / "status_summary.json").read_text())
        if ev.get("terminal_status") == "qualified" and ev.get("candidate_label") == LABEL:
            gh = gen_hashes(attempt_dir)
            (attempt_dir / "implementation_closure.json").write_text(
                json.dumps(closure(exec_sha_val, chipdb, gh), indent=2) + "\n"
            )
            row.update(metrics_from_attempt(attempt_dir, ev))
            row["attempt_count"] = attempt_count(cell_parent)
            row["terminal_status"] = "qualified"
            row["candidate_label"] = LABEL
            row["ok"] = True
            row["skipped"] = True
            exp = maybe_export_t16(attempt_dir, ev, image, p)
            if exp:
                row["core_t16_export"] = exp
            return row

    t0 = time.time()
    subprocess.run(
        [
            str(PYTHON_BIN),
            "-m",
            "fpga.matched_v2.runner.cli",
            "run-single",
            "--source-sha",
            exec_sha_val,
            "--image",
            image,
            "--family",
            "logic",
            "--p",
            str(p),
            "--seed",
            str(seed),
            "--candidate-label",
            LABEL,
            "--out-root",
            str(out_root),
            "--attempt-id",
            aid,
        ],
        cwd=EXEC,
        env=e,
        check=False,
    )
    ev = (
        json.loads((attempt_dir / "status_summary.json").read_text())
        if (attempt_dir / "status_summary.json").is_file()
        else {}
    )
    ok = ev.get("terminal_status") == "qualified" and ev.get("candidate_label") == LABEL
    if attempt_dir.is_dir():
        gh = gen_hashes(attempt_dir)
        (attempt_dir / "implementation_closure.json").write_text(
            json.dumps(closure(exec_sha_val, chipdb, gh), indent=2) + "\n"
        )
        patch_receipts(attempt_dir)
    row.update(metrics_from_attempt(attempt_dir, ev))
    row["attempt_count"] = attempt_count(cell_parent)
    row["terminal_status"] = ev.get("terminal_status")
    row["terminal_classification"] = ev.get("terminal_classification")
    row["candidate_label"] = ev.get("candidate_label")
    row["wall_s"] = round(time.time() - t0, 1)
    row["ok"] = ok
    if ok:
        exp = maybe_export_t16(attempt_dir, ev, image, p)
        if exp:
            row["core_t16_export"] = exp
    else:
        err = failure_message(attempt_dir, ev)
        row["error"] = err
        arch = archive_failed(attempt_dir, err)
        if arch:
            row["failure_archive"] = arch
    return row


def run_intervention(e: dict, exec_sha_val: str, chipdb: str) -> dict:
    script = REPO / "scripts/run_wp02_intervention_logic.py"
    if not script.is_file():
        return {"ok": False, "error": "missing intervention script"}
    t0 = time.time()
    proc = subprocess.run(
        [str(PYTHON_BIN), str(script), "--exec-sha", exec_sha_val, "--chipdb-sha", chipdb],
        env=e,
        cwd=REPO,
        capture_output=True,
        text=True,
    )
    row = {"image": "T16_rearranged_synthetic", "p": 8, "seed": 7, "kind": "wp09_intervention"}
    try:
        ev = json.loads(proc.stdout)
        row.update(ev)
    except json.JSONDecodeError:
        row["ok"] = False
        row["error"] = (proc.stderr or proc.stdout)[-500:]
    row["wall_s"] = round(time.time() - t0, 1)
    return row


def build_jobs() -> list[tuple]:
    summary_in = json.loads((REPO / "results/matched_v2/core/logic/single_slot_shadow_summary.json").read_text())
    jobs = []
    for row in summary_in["cells"]:
        if row["image"] == "T16_rearranged_synthetic":
            continue
        img = row["image"]
        p, s = row["p"], row["seed"]
        kind = row.get("kind", "core")
        if kind == "wp08":
            out = REPO / "results/matched_v2/replication/P16/logic" / f"s{s}" / "T16"
            aid = f"accept_t16_p16_s{s}"
        else:
            out = REPO / "results/matched_v2/core/logic" / f"P{p}" / f"s{s}" / img
            aid = f"accept_{img.lower()}_p{p}_s{s}"
        jobs.append((img, p, s, out, aid, kind))
    return jobs


def main() -> int:
    exec_sha_val = exec_sha()
    chipdb = chipdb_sha()
    e = env()
    rows = []
    jobs = build_jobs()
    with ThreadPoolExecutor(max_workers=PAR) as pool:
        futs = [
            pool.submit(run_cell, *j, e, exec_sha_val, chipdb)
            for j in jobs
        ]
        for fut in as_completed(futs):
            rows.append(fut.result())
            print(json.dumps(rows[-1]), flush=True)

    int_row = run_intervention(e, exec_sha_val, chipdb)
    print(json.dumps(int_row), flush=True)
    rows.append(int_row)

    qualified = sum(1 for r in rows if r.get("ok"))
    out = {
        "label": LABEL,
        "wp02_acceptance_sha": WP02_ACCEPT,
        "exec_worktree_sha": exec_sha_val,
        "finished_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "cell_target": 29,
        "qualified_count": qualified,
        "cells": sorted(rows, key=lambda r: (r.get("kind", ""), r.get("p", 0), r.get("image", ""), r.get("seed", 0))),
        "failures": [r for r in rows if not r.get("ok")],
    }
    logic_dir = REPO / "results/matched_v2/core/logic"
    rollup_path = logic_dir / "wp02_accepted_logic_summary.json"
    rollup_path.write_text(json.dumps(out, indent=2) + "\n")
    campaign = {
        "schema": "matched_v2_logic_campaign_summary_v1",
        "campaign": LABEL,
        "family": "logic",
        "wp02_acceptance_sha": WP02_ACCEPT,
        "exec_worktree_sha": exec_sha_val,
        "parallelism": PAR,
        "status": "complete"
        if qualified >= 29 and len(out["failures"]) == 0
        else "incomplete",
        "finished_at_utc": out["finished_at_utc"],
        "qualified": qualified,
        "total": 29,
        "failures": out["failures"],
        "failure_archive_root": str(
            ARCHIVE_ROOT.relative_to(REPO),
        ),
        "cells": out["cells"],
    }
    (logic_dir / "campaign_summary.json").write_text(
        json.dumps(campaign, indent=2) + "\n"
    )
    return 0 if qualified >= 29 and len(out["failures"]) == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())