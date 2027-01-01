#!/usr/bin/env python3
"""WP09 INIT-P intervention: rearranged synthetic T16 P8 seed 7 (pre-acceptance shadow)."""

from __future__ import annotations

import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

COORD = Path("/agent/repos/taalas-sim-wp03")
SHADOW = Path("/agent/repos/taalas-sim")
RTL_SHA = "a2707890601b85bfd9ed3d2ec113faa1e48fdaf1"
RUNNER_SHA = "fda3e11eb86a0b6cc8ac6129f098693903f9b9a9"
WP04_REF = "origin/cursor/fccm-matched-v2-wp04"
LABEL = "pre-acceptance shadow"
EXPECTED_REARRANGED_SHA = "6e4f0c74b2850356340eb1b0ecdbcce3095f8cc7900bbb154658d22f6bf2902c"
OUT = SHADOW / "results/matched_v2/intervention_runs/init_p/t16_p8_s7_rearranged_synthetic"


def load_rearranged_codes() -> list[int]:
    proc = subprocess.run(
        [
            "git",
            "-C",
            str(SHADOW),
            "show",
            f"{WP04_REF}:results/matched_v2/intervention_definition/t16_p8_op_rearranged_synthetic.codes",
        ],
        capture_output=True,
        check=True,
    )
    digest = hashlib.sha256(proc.stdout).hexdigest()
    if digest != EXPECTED_REARRANGED_SHA:
        raise SystemExit(f"rearranged stream sha mismatch: {digest}")
    return list(proc.stdout)


def emit_intervention_gen(gen_dir: Path, codes: list[int], repo_root: Path | None = None) -> None:
    root = repo_root or COORD
    sys.path.insert(0, str(root))
    from fpga.matched_v2.generator.emit_cell import emit_word_hex_svh, write_hex_words
    from fpga.matched_v2.generator.emit_ooc import MATCHED_N_TRITS, emit_ooc_top_sv, synth_defines, verilator_defines
    from fpga.matched_v2.generator.images import load_image_codes
    from fpga.matched_v2.generator.manifest import build_manifest
    from fpga.matched_v2.generator.op_layout import (
        OpLayout,
        build_op_layout,
        digest_scheduled_op_stream_canonical,
        digest_words_canonical,
        pack_words,
    )
    from fpga.p_storage.explicit_init import emit_init_p_read_sv, expected_init_p_leaves
    from fpga.p_storage.layout import digest_trits

    p = 8
    family = "init_p"
    image_id, rowmajor, i_ext, j_ext = load_image_codes("t16")
    ref_layout = build_op_layout(image_id, rowmajor, i_extent=i_ext, j_extent=j_ext, p=p)
    layout = OpLayout(
        image_id=image_id,
        p=p,
        i_extent=i_ext,
        j_extent=j_ext,
        rowmajor_codes=ref_layout.rowmajor_codes,
        op_stream=tuple(int(c) & 3 for c in codes),
        words=tuple(pack_words(codes, p)),
    )
    if layout.n_trits != MATCHED_N_TRITS:
        raise SystemExit(f"bad N {layout.n_trits}")

    gen_dir.mkdir(parents=True, exist_ok=True)
    op_stream = list(layout.op_stream)
    words = list(layout.words)
    hex_path = gen_dir / f"weight_words_P{p}.hex"
    write_hex_words(words, p, hex_path)
    emit_word_hex_svh(gen_dir, hex_path, root)
    (gen_dir / f"weight_init_p_P{p}.sv").write_text(
        emit_init_p_read_sv(op_stream, p, layout.n_trits, depth_label="N_TRITS")
    )
    (gen_dir / f"top_{family}_P{p}.sv").write_text(
        emit_ooc_top_sv(
            family=family,
            p=p,
            depth_words=layout.depth_words,
            addr_w=layout.addr_w,
            n_trits=layout.n_trits,
        )
    )
    gen_rel = gen_dir.resolve().relative_to(root.resolve()).as_posix()
    manifest = {
        "schema": "matched_v2_synthesis_manifest_v1",
        "family": family,
        "p": p,
        "layout": "S0_OP",
        "n_trits": layout.n_trits,
        "depth_words": layout.depth_words,
        "addr_w": layout.addr_w,
        "generated": [
            f"{gen_rel}/top_{family}_P{p}.sv",
            f"{gen_rel}/weight_init_p_P{p}.sv",
        ],
        "rtl": [
            "fpga/matched_v2/rtl/matched_weight_unit.sv",
            "fpga/matched_v2/rtl/matched_weight_storage.sv",
            "fpga/rtl/lut6_trit_cell.sv",
            "fpga/rtl/ternary_mac_p.sv",
        ],
        "include_dirs": [gen_rel],
        "verilator_defines": verilator_defines(family),
        "synthesis_defines": synth_defines(family),
        "ooc_top_module": f"matched_v2_{family}_P{p}",
    }
    (gen_dir / "synthesis_manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    meta = {
        "package": "WP09_intervention",
        "image": image_id,
        "p": p,
        "family": family,
        "intervention_id": "histogram_preserving_regularity_v1",
        "variant": "rearranged_synthetic",
        "n_trits": layout.n_trits,
        "op_stream_digest": digest_scheduled_op_stream_canonical(op_stream),
        "word_digest": digest_words_canonical(words, p),
        "rowmajor_logical_digest": digest_trits(list(layout.rowmajor_codes)),
        "source_commit": RTL_SHA,
        "init_p_leaves": expected_init_p_leaves(p, layout.depth_words),
    }
    (gen_dir / "cell_meta.json").write_text(json.dumps(meta, indent=2) + "\n")


def run_pipeline() -> dict:
    codes = load_rearranged_codes()
    attempt_dir = OUT / "attempt"
    gen_dir = attempt_dir / "gen"
    emit_intervention_gen(gen_dir, codes)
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
            "IMPLEMENTATION_ATTEMPT": "shadow_intervention_rearranged_s7",
        }
    )
    script = SHADOW / "results/matched_v2/intervention_runs/init_p/run_eda_from_gen.sh"
    proc = subprocess.run(["bash", str(script)], env=env, capture_output=True, text=True, check=False)
    (attempt_dir / "eda_stdout.log").write_text(proc.stdout)
    (attempt_dir / "eda_stderr.log").write_text(proc.stderr)
    receipt = proc.stdout.strip().splitlines()[-1] if proc.stdout.strip() else None
    terminal = {
        "label": LABEL,
        "variant": "rearranged_synthetic",
        "terminal_status": "qualified" if proc.returncode == 0 else "failed",
        "nextpnr_exit": proc.returncode,
        "receipt_path": receipt,
        "implementation_closure": {
            "rtl_commit": RTL_SHA,
            "generator_commit": RTL_SHA,
            "runner_commit": RUNNER_SHA,
            "wp04_manifest_ref": WP04_REF,
            "synthesis_recipe": "unchanged matched_v2 init_p (manual gen from WP04 stream)",
        },
    }
    (OUT / "terminal_receipt.json").write_text(json.dumps(terminal, indent=2) + "\n")
    return terminal


if __name__ == "__main__":
    print(json.dumps(run_pipeline(), indent=2))