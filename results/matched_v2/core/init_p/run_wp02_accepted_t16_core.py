#!/usr/bin/env python3
"""Run INIT-P T16 P8/P64 seeds 7,13,29 at WP02 acceptance 0a5d430 and publish core receipts."""

from __future__ import annotations

import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

COORD = Path("/agent/repos/taalas-sim-wp03")
SHADOW = Path("/agent/repos/taalas-sim")
RTL_SHA = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
RUNNER_SHA = "fda3e11eb86a0b6cc8ac6129f098693903f9b9a9"
LABEL = "matched_v2_accepted"
EMIT_OOC = COORD / "fpga/matched_v2/generator/emit_ooc.py"
ACCEPTED_EMIT_SHA = "37436edcd19ea7a6a8513752790af0f769bfe58825ccd33d539f94f8acdab5ca"
SBG484 = "/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin"
YOSYS = Path("/home/ubuntu/taalas-ws/yosys-nix/bin")
STAGING = SHADOW / "results/matched_v2/core/init_p/_staging_accepted_wp02"
COORDS = [(8, s) for s in (7, 13, 29)] + [(64, s) for s in (7, 13, 29)]


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for block in iter(lambda: fh.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def env_openxc7() -> dict[str, str]:
    env = os.environ.copy()
    openxc7 = COORD / "env/openxc7.sh"
    proc = subprocess.run(["bash", "-c", f"source '{openxc7}' && env -0"], capture_output=True, check=True)
    for entry in proc.stdout.split(b"\0"):
        if b"=" in entry:
            k, _, v = entry.partition(b"=")
            env[k.decode()] = v.decode()
    env["OPENXC7_ENV"] = str(openxc7)
    env["CHIPDB"] = SBG484
    if YOSYS.is_dir():
        env["PATH"] = f"{YOSYS}:{env.get('PATH', '')}"
    return env


def gen_hashes_at_acceptance(image: str, p: int) -> dict[str, str]:
    """Regenerate gen/ for one cell at RTL_SHA without nextpnr."""
    import tempfile

    out = Path(tempfile.mkdtemp(prefix=f"wp02_gen_P{p}_"))
    proc = subprocess.run(
        [
            sys.executable,
            "-m",
            "fpga.matched_v2.generator.generate",
            "--image",
            image.lower(),
            "--p",
            str(p),
            "--family",
            "init_p",
            "--out-dir",
            str(out),
            "--source-commit",
            RTL_SHA,
        ],
        cwd=COORD,
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        raise RuntimeError(proc.stderr[-2000:])
    return {f.name: sha256_file(f) for f in sorted(out.glob("*")) if f.is_file()}


def compare_gen(attempt_gen: Path, ref: dict[str, str]) -> list[str]:
    mismatches = []
    for name, ref_sha in ref.items():
        p = attempt_gen / name
        if not p.is_file():
            mismatches.append(f"missing {name}")
            continue
        if sha256_file(p) != ref_sha:
            mismatches.append(f"sha mismatch {name}")
    return mismatches


def publish(attempt_dir: Path, dest: Path, closure: dict) -> None:
    dest.mkdir(parents=True, exist_ok=True)
    rec_pub = attempt_dir / "receipt_publish"
    published = list(rec_pub.glob("p_storage_*.json"))
    if not published:
        raise RuntimeError("no receipt_publish json")
    receipt_src = published[0]
    receipt = json.loads(receipt_src.read_text())
    receipt["inputs"]["git_head"] = RTL_SHA
    receipt["label"] = LABEL
    meta_label = closure.copy()
    if "generated_file_sha256" in closure:
        receipt.setdefault("matched_v2_closure", meta_label)
    dest_name = receipt_src.name.replace("shadow_", "").replace("slot_", "accepted_").replace("fix_", "")
    if "accepted" not in dest_name:
        dest_name = dest_name.replace("p_storage_", "p_storage_").replace(
            f"P{receipt['read_parallelism_p']}_init_p",
            f"P{receipt['read_parallelism_p']}_init_p",
        )
    # Stable name for prospective agent
    dest_name = (
        f"p_storage_P{receipt['read_parallelism_p']}_init_p_s"
        f"{receipt['seed']['implementation']}_matched_v2_accepted_T16.json"
    )
    (dest / dest_name).write_text(json.dumps(receipt, indent=2) + "\n")
    terminal = {
        "schema": "matched_v2_shadow_terminal_v1",
        "image_id": "T16",
        "p": receipt["read_parallelism_p"],
        "seed": receipt["seed"]["implementation"],
        "family": "init_p",
        "terminal_status": "qualified",
        "label": LABEL,
        "receipt_path": str(dest / dest_name),
        "implementation_closure": closure,
        "nextpnr_fmax_mhz": receipt.get("resources", {}).get("routed_fmax_mhz"),
        "legal_route": (receipt.get("route") or {}).get("legal"),
        "primitive_census": receipt.get("resources", {}).get("yosys_synth_cells"),
        "packed_lutx": receipt.get("resources", {}).get("slice_lutx"),
    }
    (dest / "terminal_receipt.json").write_text(json.dumps(terminal, indent=2) + "\n")
    for name in ("cell_meta.json", "wp02_synthesis_manifest.json", "top_init_p_P8.sv", "top_init_p_P64.sv"):
        src = attempt_dir / name
        if src.is_file():
            (dest / name).write_text(src.read_text())
        srcg = attempt_dir / "gen" / name
        if srcg.is_file():
            (dest / name).write_text(srcg.read_text())


def run_one(p: int, seed: int, env: dict[str, str]) -> dict:
    ref_gen = gen_hashes_at_acceptance("T16", p)
    tag = f"accepted_T16_P{p}_s{seed}"
    proc = subprocess.run(
        [
            sys.executable,
            "-m",
            "fpga.matched_v2.runner.cli",
            "run-single",
            "--source-sha",
            RTL_SHA,
            "--image",
            "T16",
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
            tag,
        ],
        cwd=COORD,
        env=env,
        capture_output=True,
        text=True,
        check=False,
    )
    attempt_dir = STAGING / f"T16_OP_init_p_P{p}__seed{seed}" / tag
    gen_dir = attempt_dir / "gen"
    top = list(gen_dir.glob("top_*.sv"))
    gen_sha = {f.name: sha256_file(f) for f in sorted(gen_dir.glob("*")) if f.is_file()}
    mismatches = compare_gen(gen_dir, ref_gen)
    if top and "[15:0] req_tag" not in top[0].read_text():
        mismatches.append("OOC wrapper not TAG_W=16")
    closure = {
        "label": LABEL,
        "rtl_commit": RTL_SHA,
        "runner_commit": RUNNER_SHA,
        "ooc_emit_ooc_sha256": sha256_file(EMIT_OOC),
        "ooc_emit_ooc_expected": ACCEPTED_EMIT_SHA,
        "ooc_wrapper_tag_w": 16,
        "generated_file_sha256": gen_sha,
        "generator_match_acceptance": len(mismatches) == 0,
        "generator_mismatches": mismatches,
    }
    if proc.returncode != 0 or mismatches:
        return {
            "p": p,
            "seed": seed,
            "terminal_status": "invalid",
            "runner_exit": proc.returncode,
            "closure": closure,
            "stderr": proc.stderr[-1500:] if proc.stderr else None,
        }
    dest = SHADOW / f"results/matched_v2/core/init_p/P{p}/s{seed}/T16"
    publish(attempt_dir, dest, closure)
    return {"p": p, "seed": seed, "terminal_status": "qualified", "dest": str(dest), "closure": closure}


def main() -> int:
    if sha256_file(EMIT_OOC) != ACCEPTED_EMIT_SHA:
        print("coordinator emit_ooc sha != acceptance; pin 0a5d430 emit_ooc first", file=sys.stderr)
        return 2
    env = env_openxc7()
    rows = [run_one(p, s, env) for p, s in COORDS]
    summary = {"rtl_commit": RTL_SHA, "label": LABEL, "cells": rows}
    out = SHADOW / "results/matched_v2/core/init_p/wp02_accepted_t16_summary.json"
    out.write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps(summary, indent=2))
    ok = all(r.get("terminal_status") == "qualified" for r in rows)
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())