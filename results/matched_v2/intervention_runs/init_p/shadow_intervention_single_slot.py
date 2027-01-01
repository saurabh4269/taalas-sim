#!/usr/bin/env python3
"""WP09 intervention under single_slot_shadow with TAG_W=16 OOC wrapper."""

from __future__ import annotations

import hashlib
import importlib.util
import json
import os
import subprocess
import sys
from pathlib import Path

COORD = Path("/agent/repos/taalas-sim-wp03")
SHADOW = Path("/agent/repos/taalas-sim")
RTL_SHA = os.environ.get("MATCHED_RTL_SHA", "5ac4cf63f32954251e6b462a64df86587f4fdaa5")
RUNNER_SHA = "fda3e11eb86a0b6cc8ac6129f098693903f9b9a9"
WP04_REF = "origin/cursor/fccm-matched-v2-wp04"
LABEL = os.environ.get("SINGLE_SLOT_LABEL", "single_slot_shadow")
CHIPDB_SHA = os.environ.get("SINGLE_SLOT_CHIPDB_SHA") or None
EMIT_OOC = COORD / "fpga/matched_v2/generator/emit_ooc.py"
OUT = (
    SHADOW
    / "results/matched_v2/intervention_runs/init_p/single_slot_shadow/t16_p8_s7_rearranged_synthetic"
)

_wp09_path = SHADOW / "results/matched_v2/intervention_runs/init_p/shadow_intervention_wp09.py"
_spec = importlib.util.spec_from_file_location("shadow_intervention_wp09", _wp09_path)
assert _spec and _spec.loader
wp09 = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(wp09)
wp09.RTL_SHA = RTL_SHA
emit_intervention_gen = wp09.emit_intervention_gen
load_rearranged_codes = wp09.load_rearranged_codes


def file_sha256(path: Path) -> str | None:
    if not path.is_file():
        return None
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for block in iter(lambda: fh.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def run_pipeline() -> dict:
    codes = load_rearranged_codes()
    attempt_dir = OUT / "attempt"
    gen_dir = attempt_dir / "gen"
    emit_intervention_gen(gen_dir, codes)
    top = gen_dir / "top_init_p_P8.sv"
    if "[15:0] req_tag" not in top.read_text():
        raise SystemExit("intervention OOC top missing 16-bit tags")
    wt = attempt_dir / "worktree"
    subprocess.run(
        ["git", "-C", str(COORD), "worktree", "add", "--detach", "-f", str(wt), RTL_SHA],
        check=True,
    )
    env = os.environ.copy()
    openxc7 = COORD / "env/openxc7.sh"
    proc_env = subprocess.run(
        ["bash", "-c", f"source '{openxc7}' && env -0"],
        capture_output=True,
        check=True,
    )
    for entry in proc_env.stdout.split(b"\0"):
        if b"=" in entry:
            k, _, v = entry.partition(b"=")
            env[k.decode()] = v.decode()
    sbg484 = "/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin"
    yosys = "/home/ubuntu/taalas-ws/yosys-nix/bin"
    env.update(
        {
            "WORKTREE_ROOT": str(wt),
            "COORDINATOR_ROOT": str(COORD),
            "CELL_ATTEMPT_DIR": str(attempt_dir),
            "P": "8",
            "IMPLEMENTATION_SEED": "7",
            "S0_IMAGE_ID": "T16",
            "MATCHED_FAMILY": "init_p",
            "CANDIDATE_LABEL": LABEL,
            "OPENXC7_ENV": str(openxc7),
            "CHIPDB": sbg484,
            "PATH": f"{yosys}:{env.get('PATH', '')}",
            "IMPLEMENTATION_ATTEMPT": "single_slot_intervention_rearranged_s7",
        }
    )
    script = SHADOW / "results/matched_v2/intervention_runs/init_p/run_eda_from_gen.sh"
    proc = subprocess.run(["bash", str(script)], env=env, capture_output=True, text=True, check=False)
    (attempt_dir / "eda_stdout.log").write_text(proc.stdout)
    (attempt_dir / "eda_stderr.log").write_text(proc.stderr)
    receipt_path = proc.stdout.strip().splitlines()[-1] if proc.stdout.strip() else None
    receipt_data = {}
    if receipt_path and Path(receipt_path).is_file():
        receipt_data = json.loads(Path(receipt_path).read_text())
    res = receipt_data.get("resources") or {}
    terminal = {
        "schema": "matched_v2_shadow_terminal_v1",
        "scope": "intervention",
        "label": LABEL,
        "variant": "rearranged_synthetic",
        "terminal_status": "qualified" if proc.returncode == 0 else "failed",
        "nextpnr_exit": proc.returncode,
        "receipt_path": receipt_path,
        "nextpnr_fmax_mhz": res.get("routed_fmax_mhz"),
        "legal_route": (receipt_data.get("route") or {}).get("legal"),
        "primitive_census": res.get("yosys_synth_cells"),
        "packed_lutx": res.get("slice_lutx"),
        "implementation_closure": {
            "label": LABEL,
            "rtl_commit": RTL_SHA,
            "rtl_branch": "codex/wp02-single-slot",
            "generator_commit": RTL_SHA,
            "runner_commit": RUNNER_SHA,
            "wp04_manifest_ref": WP04_REF,
            "constraints": {"part": "xc7a200tsbg484-1", "period_ns": 10.0},
            "openxc7_flake_rev": "68a64b2137d6229599ae149f43c8dfa43235cd26",
            "chipdb_sha256": CHIPDB_SHA,
            "ooc_wrapper_tag_w": 16,
            "ooc_emit_ooc_sha256": file_sha256(EMIT_OOC),
            "ooc_top_sha256": file_sha256(top),
            "ooc_top_path": str(top),
            "synthesis_recipe": "unchanged matched_v2 init_p (manual gen from WP04 stream)",
        },
    }
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "terminal_receipt.json").write_text(json.dumps(terminal, indent=2) + "\n")
    (OUT / top.name).write_text(top.read_text())
    if receipt_path and Path(receipt_path).is_file():
        dest = OUT / Path(receipt_path).name
        dest.write_text(Path(receipt_path).read_text())
    return terminal


if __name__ == "__main__":
    print(json.dumps(run_pipeline(), indent=2))