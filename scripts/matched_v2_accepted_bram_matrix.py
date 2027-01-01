#!/usr/bin/env python3
"""Full BRAM matched_v2_accepted matrix at WP02 acceptance 0a5d430."""

from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Iterator

RUN_ROOT = Path(os.environ.get("MATCHED_RUN_ROOT", "/agent/repos/taalas-sim-run"))
REPO = Path(__file__).resolve().parents[1]
RUN_ATTEMPTS = RUN_ROOT / "results/matched_v2/accepted_bram_runs"
ACCEPT_SHA = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
RUNNER_SHA = "fda3e11eb86a0b6cc8ac6129f098693903f9b9a9"
WP04_SHA = "a31a6d4d95375e3da945bbe74916bd3826b8c9d0"
LABEL = "matched_v2_accepted"
OOC_WRAPPER_SHA = "37436edcd19ea7a6a8513752790af0f769bfe58825ccd33d539f94f8acdab5ca"
UNIT_SHA = "986ed8b29849349a65bcb7b9c6d5f6d9ca24dc491552c647db94ba80608d486d"
INTERVENTION_HEX = (
    RUN_ROOT / "results/matched_v2/intervention_definition/t16_p8_op_rearranged_synthetic_packed.hex"
)
INTERVENTION_CODES = (
    REPO / "results/matched_v2/intervention_definition/t16_p8_op_rearranged_synthetic.codes"
)
MANIFEST_PATH = REPO / "results/matched_v2/accepted/bram/attempt_manifest.json"
ARCHIVE_ROOT = REPO / "results/matched_v2/accepted/bram/archive_failures"
PROGRESS = REPO / "results/matched_v2/accepted/bram/batch_progress.jsonl"

# Cells already qualified during T16 core publish (skip re-EDA).
PRECACHED: dict[tuple[str, int, int], str] = {
    ("T16", 8, 7): "accepted_T16_P8_s7",
    ("T16", 8, 13): "accepted_T16_P8_s13",
    ("T16", 8, 29): "accepted_T16_P8_s29",
    ("T16", 64, 7): "accepted_T16_P64_s7",
    ("T16", 64, 13): "accepted_T16_P64_s13",
    ("T16", 64, 29): "accepted_T16_P64_s29_r2",
}


@dataclass(frozen=True)
class CellJob:
    series: str
    image_id: str
    p: int
    seed: int
    intervention: bool = False

    @property
    def cell_id(self) -> str:
        if self.intervention:
            return f"{self.image_id}_OP_bram_P{self.p}::seed{self.seed}::intervention_rearranged_synthetic"
        return f"{self.image_id}_OP_bram_P{self.p}::seed{self.seed}"

    @property
    def manifest_key(self) -> str:
        return self.cell_id

    def publish_dir(self) -> Path:
        if self.series == "matched_v2_core":
            return REPO / f"results/matched_v2/core/bram/P{self.p}/s{self.seed}/{self.image_id}"
        if self.series == "matched_v2_replication":
            return REPO / f"results/matched_v2/replication/P{self.p}/bram/s{self.seed}/T16"
        return REPO / "results/matched_v2/intervention_runs/bram/T16_P8_s7_rearranged_synthetic"


def iter_jobs() -> Iterator[CellJob]:
    for image in ("T16", "PR16"):
        for p in (8, 32, 64):
            for seed in (7, 13, 29):
                yield CellJob("matched_v2_core", image, p, seed)
    for seed in (1, 2, 3, 5, 7, 11, 13, 17, 23, 29):
        yield CellJob("matched_v2_replication", "T16", 16, seed)
    for seed in (1, 2, 3, 5, 11, 17, 23):
        yield CellJob("matched_v2_replication", "T16", 64, seed)
    yield CellJob("matched_v2_intervention", "T16", 8, 7, intervention=True)


def toolchain_env(base: dict[str, str] | None = None) -> dict[str, str]:
    env = dict(base or os.environ)
    env["PATH"] = "/usr/bin:/bin:" + env.get("PATH", "")
    openxc7 = RUN_ROOT / "env/openxc7.sh"
    if openxc7.is_file():
        proc = subprocess.run(
            [
                "bash",
                "-lc",
                f"source '{openxc7}' && "
                "export CHIPDB=\"${ARTIX7_CHIPDB}/xc7a200tsbg484.bin\" && "
                "printf '%s\\n' \"$PATH\" \"$CHIPDB\"",
            ],
            cwd=str(RUN_ROOT),
            capture_output=True,
            text=True,
            check=False,
        )
        lines = [ln for ln in (proc.stdout or "").splitlines() if ln.strip()]
        if len(lines) >= 2:
            env["PATH"] = lines[-2]
            env["CHIPDB"] = lines[-1]
    yosys = "/home/ubuntu/taalas-ws/yosys-nix/bin"
    if Path(yosys).is_dir():
        env["PATH"] = f"{yosys}:{env['PATH']}"
    os.environ.update({k: env[k] for k in ("PATH", "CHIPDB") if k in env})
    return env


def load_env() -> None:
    toolchain_env()


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for block in iter(lambda: fh.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def gen_file_digests(gen_dir: Path) -> dict[str, str]:
    out: dict[str, str] = {}
    if not gen_dir.is_dir():
        return out
    for p in sorted(gen_dir.rglob("*")):
        if p.is_file():
            out[str(p.relative_to(gen_dir))] = sha256_file(p)
    return out


def closure_record(gen_digests: dict[str, str]) -> dict[str, Any]:
    xdc = RUN_ROOT / "fpga/constraints/p_storage_ooc.xdc"
    chipdb = os.environ.get("CHIPDB")
    cl = {
        "receipt_label": LABEL,
        "rtl_commit": ACCEPT_SHA,
        "wp02_acceptance_record": "results/matched_v2/qualification/wp02_acceptance_record.json",
        "matched_weight_unit_sv_sha256": UNIT_SHA,
        "emit_ooc_py_sha256": OOC_WRAPPER_SHA,
        "ooc_tag_width_bits": 16,
        "runner_git_sha": RUNNER_SHA,
        "runner_readmemh_shim": "absolute weight_words path in word_hex.svh after generate",
        "wp04_intervention_manifest_git_sha": WP04_SHA,
        "constraints_sha256": sha256_file(xdc),
        "openxc7_flake_rev": "68a64b2137d6229599ae149f43c8dfa43235cd26",
        "device": "xc7a200tsbg484-1",
        "clock_ns": 10.0,
        "chipdb_sha256": sha256_file(Path(chipdb)) if chipdb and Path(chipdb).is_file() else None,
        "generated_files_sha256": gen_digests,
    }
    payload = json.dumps({k: cl[k] for k in sorted(cl)}, sort_keys=True, separators=(",", ":"))
    cl["implementation_closure_sha256"] = hashlib.sha256(payload.encode()).hexdigest()
    return cl


def load_manifest() -> dict[str, Any]:
    if MANIFEST_PATH.is_file():
        return json.loads(MANIFEST_PATH.read_text())
    return {"cells": {}, "infra_attempts": []}


def save_manifest(m: dict[str, Any]) -> None:
    MANIFEST_PATH.parent.mkdir(parents=True, exist_ok=True)
    MANIFEST_PATH.write_text(json.dumps(m, indent=2) + "\n")


def record_infra_chipdb_miss() -> None:
    """Document P64 s29 first attempt (CHIPDB env literal in worktree)."""
    fail_dir = (
        RUN_ROOT
        / "results/matched_v2/t16_core_accepted_runs/T16_OP_bram_P64__seed29/accepted_T16_P64_s29"
    )
    summary = fail_dir / "status_summary.json"
    if not summary.is_file():
        return
    m = load_manifest()
    key = "T16_OP_bram_P64::seed29"
    cell = m["cells"].setdefault(key, {"attempts": []})
    if any(a.get("attempt_id") == "accepted_T16_P64_s29" for a in cell["attempts"]):
        return
    ev = json.loads(summary.read_text())
    arch = ARCHIVE_ROOT / "T16_OP_bram_P64__seed29__accepted_T16_P64_s29"
    arch.mkdir(parents=True, exist_ok=True)
    shutil.copy2(summary, arch / "status_summary.json")
    if (fail_dir / "runner_stderr.log").is_file():
        shutil.copy2(fail_dir / "runner_stderr.log", arch / "runner_stderr.log")
    cell["attempts"].append(
        {
            "attempt_id": "accepted_T16_P64_s29",
            "attempt_index": 1,
            "classification": "infra_chipdb_env_miss",
            "terminal_status": ev.get("terminal_status"),
            "terminal_classification": ev.get("terminal_classification"),
            "detail": "CHIPDB unresolved (${ARTIX7_CHIPDB}/...) in runner env; nextpnr exit 125",
            "archive_dir": str(arch.relative_to(REPO)),
        }
    )
    m["infra_attempts"].append(
        {
            "cell_id": key,
            "attempt_id": "accepted_T16_P64_s29",
            "classification": "infra_chipdb_env_miss",
        }
    )
    save_manifest(m)


def canonical_t16_name(p: int, seed: int) -> str:
    return f"p_storage_P{p}_bram_s{seed}.json"


def maybe_publish_canonical_t16(job: CellJob, receipt: dict[str, Any]) -> None:
    if job.image_id != "T16" or job.series != "matched_v2_core":
        return
    name = canonical_t16_name(job.p, job.seed)
    t16 = REPO / f"results/matched_v2/core/bram/P{job.p}/s{job.seed}/T16"
    t16.mkdir(parents=True, exist_ok=True)
    out = t16 / name
    doc = json.loads(json.dumps(receipt))
    rel = str(out.relative_to(REPO))
    doc["inputs"]["git_head"] = ACCEPT_SHA
    if isinstance(doc.get("tools"), dict):
        doc["tools"]["git_head"] = ACCEPT_SHA
    doc["git_sha"] = ACCEPT_SHA
    doc["source"] = rel
    out.write_text(json.dumps(doc, indent=2) + "\n")
    shadow = t16.parent / "shadow_publish"
    for stray in list(t16.glob("p_storage_*.json")):
        if stray.name != name:
            shadow.mkdir(parents=True, exist_ok=True)
            shutil.move(str(stray), str(shadow / stray.name))


def publish(job: CellJob, ev: dict[str, Any], attempt_id: str, attempt_index: int) -> dict[str, Any]:
    attempt = Path(ev["paths"]["attempt_dir"])
    gen_digests = gen_file_digests(attempt / "gen")
    closure = closure_record(gen_digests)
    stages = {s["name"]: s for s in ev.get("stages", [])}
    receipt: dict[str, Any] = {}
    rp = ev.get("receipt_path")
    if rp and Path(rp).is_file():
        receipt = json.loads(Path(rp).read_text())
    res = receipt.get("resources") or {}
    terminal = {
        **closure,
        "cell_id": ev.get("cell_id"),
        "candidate_label": ev.get("candidate_label"),
        "terminal_status": ev.get("terminal_status"),
        "terminal_classification": ev.get("terminal_classification"),
        "integrity_checks": ev.get("integrity_checks"),
        "attempt_id": attempt_id,
        "attempt_index": attempt_index,
        "measured_eda_resources": res,
        "nextpnr_timed_fmax_mhz": res.get("routed_fmax_mhz"),
        "legal_route": receipt.get("route_legal"),
        "yosys_wall_s": stages.get("yosys", {}).get("wall_s"),
        "nextpnr_wall_s": stages.get("nextpnr", {}).get("wall_s"),
        "yosys_peak_rss_kib": stages.get("yosys", {}).get("peak_rss_kib"),
        "nextpnr_peak_rss_kib": stages.get("nextpnr", {}).get("peak_rss_kib"),
    }
    dest = job.publish_dir()
    dest.mkdir(parents=True, exist_ok=True)
    (dest / "terminal_receipt.json").write_text(json.dumps(terminal, indent=2) + "\n")
    shutil.copy2(attempt / "status_summary.json", dest / "status_summary.json")
    if rp and Path(rp).is_file():
        dest_receipt = dest / Path(rp).name
        shutil.copy2(rp, dest_receipt)
        if job.series == "matched_v2_core" and job.image_id == "T16":
            maybe_publish_canonical_t16(job, receipt)
        elif job.series == "matched_v2_core":
            style = "bram"
            flat = dest / f"p_storage_P{job.p}_{style}_s{job.seed}.json"
            doc = json.loads(Path(rp).read_text())
            doc["inputs"]["git_head"] = ACCEPT_SHA
            doc["git_sha"] = ACCEPT_SHA
            doc["source"] = str(flat.relative_to(REPO))
            flat.write_text(json.dumps(doc, indent=2) + "\n")
    return {
        "fmax_mhz": res.get("routed_fmax_mhz"),
        "yosys_s": stages.get("yosys", {}).get("wall_s"),
        "nextpnr_s": stages.get("nextpnr", {}).get("wall_s"),
    }


def archive_failure(job: CellJob, attempt_id: str, attempt_index: int, ev: dict[str, Any]) -> None:
    attempt = Path(ev["paths"]["attempt_dir"])
    safe = job.cell_id.replace("::", "__").replace("/", "_")
    arch = ARCHIVE_ROOT / f"{safe}__{attempt_id}"
    arch.mkdir(parents=True, exist_ok=True)
    shutil.copy2(attempt / "status_summary.json", arch / "status_summary.json")
    for name in ("runner_stderr.log", "runner_stdout.log", "nextpnr.log", "yosys.log"):
        p = attempt / name
        if p.is_file():
            shutil.copy2(p, arch / name)


def attempt_dir_for(job: CellJob, attempt_id: str) -> Path:
    return RUN_ATTEMPTS / f"{job.image_id}_OP_bram_P{job.p}__seed{job.seed}" / attempt_id


def load_ev_from_attempt(job: CellJob, attempt_id: str) -> dict[str, Any] | None:
    summary = attempt_dir_for(job, attempt_id) / "status_summary.json"
    if summary.is_file():
        return json.loads(summary.read_text())
    return None


def run_job(job: CellJob, manifest: dict[str, Any]) -> dict[str, Any]:
    cell_m = manifest["cells"].setdefault(job.manifest_key, {"attempts": []})
    attempt_index = len(cell_m["attempts"]) + 1
    if cell_m.get("terminal_status") == "qualified":
        return {
            "cell_id": job.cell_id,
            "terminal_status": "qualified",
            "skipped": True,
            "qualified_attempt_id": cell_m.get("qualified_attempt_id"),
        }
    if job.intervention:
        canon = job.publish_dir() / "p_storage_P8_bram_s7_matched_v2_accepted__intervention.json"
        if canon.is_file():
            cell_m["terminal_status"] = "qualified"
            cell_m["qualified_attempt_id"] = "bound_bram_intervention_P8_s7"
            cell_m["attempts"].append(
                {
                    "attempt_id": "bound_bram_intervention_P8_s7",
                    "attempt_index": 1,
                    "terminal_status": "qualified",
                    "source": "wp09_bound_intervention_publish",
                    "receipt_path": str(canon.relative_to(REPO)),
                }
            )
            save_manifest(manifest)
            return {"cell_id": job.cell_id, "terminal_status": "qualified", "precached": True}
    cache_key = (job.image_id, job.p, job.seed)
    precached = PRECACHED.get(cache_key)
    if precached:
        ev = load_ev_from_attempt(job, precached)
        if ev and ev.get("terminal_status") == "qualified":
            pub = publish(job, ev, precached, attempt_index)
            cell_m["attempts"].append(
                {
                    "attempt_id": precached,
                    "attempt_index": attempt_index,
                    "terminal_status": "qualified",
                    "source": "precached_t16_core",
                    **pub,
                }
            )
            cell_m["terminal_status"] = "qualified"
            cell_m["qualified_attempt_id"] = precached
            save_manifest(manifest)
            return {"cell_id": job.cell_id, "terminal_status": "qualified", "precached": True, **pub}

    attempt_id = f"accepted_{job.series}_{job.image_id}_P{job.p}_s{job.seed}"
    if job.intervention:
        attempt_id += "_intervention"
    label = LABEL
    if job.intervention:
        label = f"{LABEL}; WP09 rearranged_synthetic"
    env = toolchain_env()
    env["PYTHONPATH"] = str(RUN_ROOT)
    cmd = [
        sys.executable,
        "-m",
        "fpga.matched_v2.runner.cli",
        "run-single",
        "--source-sha",
        ACCEPT_SHA,
        "--image",
        job.image_id,
        "--family",
        "bram",
        "--p",
        str(job.p),
        "--seed",
        str(job.seed),
        "--series",
        job.series,
        "--candidate-label",
        label,
        "--out-root",
        str(RUN_ATTEMPTS),
        "--attempt-id",
        attempt_id,
    ]
    if job.intervention:
        cmd.extend(
            [
                "--intervention-variant",
                "rearranged_synthetic",
                "--scheduled-codes-file",
                str(INTERVENTION_CODES),
            ]
        )
    subprocess.run(
        cmd,
        cwd=RUN_ROOT,
        env=env,
        check=False,
    )
    summary = attempt_dir_for(job, attempt_id) / "status_summary.json"
    if not summary.is_file():
        row = {"cell_id": job.cell_id, "error": "missing summary", "attempt_id": attempt_id}
        cell_m["attempts"].append({"attempt_id": attempt_id, "attempt_index": attempt_index, **row})
        save_manifest(manifest)
        return row
    ev = json.loads(summary.read_text())
    status = ev.get("terminal_status")
    att_row: dict[str, Any] = {
        "attempt_id": attempt_id,
        "attempt_index": attempt_index,
        "terminal_status": status,
        "terminal_classification": ev.get("terminal_classification"),
    }
    if status == "qualified":
        pub = publish(job, ev, attempt_id, attempt_index)
        att_row.update(pub)
        cell_m["terminal_status"] = "qualified"
        cell_m["qualified_attempt_id"] = attempt_id
    else:
        archive_failure(job, attempt_id, attempt_index, ev)
        att_row["archive_dir"] = str(
            (ARCHIVE_ROOT / f"{job.cell_id.replace('::', '__').replace('/', '_')}__{attempt_id}").relative_to(REPO)
        )
    cell_m["attempts"].append(att_row)
    save_manifest(manifest)
    return {"cell_id": job.cell_id, "terminal_status": status, "attempt_id": attempt_id, **att_row}


def write_summary(manifest: dict[str, Any]) -> None:
    jobs = list(iter_jobs())
    qualified = 0
    wall = 0
    for job in jobs:
        c = manifest["cells"].get(job.manifest_key, {})
        if c.get("terminal_status") == "qualified":
            qualified += 1
        for a in c.get("attempts", []):
            wall += int(a.get("yosys_s") or 0) + int(a.get("nextpnr_s") or 0)
    out = {
        "label": LABEL,
        "rtl_commit": ACCEPT_SHA,
        "cells_total": len(jobs),
        "cells_qualified": qualified,
        "summed_yosys_nextpnr_wall_s": wall,
        "attempt_manifest": str(MANIFEST_PATH.relative_to(REPO)),
        "infra_attempts": manifest.get("infra_attempts", []),
    }
    path = REPO / "results/matched_v2/accepted/bram/status_summary.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(out, indent=2) + "\n")


def main() -> int:
    load_env()
    record_infra_chipdb_miss()
    manifest = load_manifest()
    jobs = list(iter_jobs())
    start = int(sys.argv[1]) if len(sys.argv) > 1 else 0
    end = int(sys.argv[2]) if len(sys.argv) > 2 else len(jobs)
    PROGRESS.parent.mkdir(parents=True, exist_ok=True)
    for i, job in enumerate(jobs[start:end]):
        print(f"[{start + i + 1}/{len(jobs)}] {job.cell_id}", flush=True)
        row = run_job(job, manifest)
        with PROGRESS.open("a") as fh:
            fh.write(json.dumps(row) + "\n")
        write_summary(manifest)
        manifest = load_manifest()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())