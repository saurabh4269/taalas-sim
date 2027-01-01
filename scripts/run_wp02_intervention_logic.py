#!/usr/bin/env python3
"""WP09 LOGIC intervention at WP02 acceptance: T16 P8 seed 7 rearranged synthetic."""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
EXEC = Path("/agent/repos/taalas-sim-exec-accept")
PYTHON_BIN = Path("/agent/repos/taalas-sim-exec/.venv/bin/python")
LABEL = "matched_v2_accepted"
WP02 = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"

if str(EXEC) not in sys.path:
    sys.path.insert(0, str(EXEC))

from eval.matched_v2.receipt_check.validate_attempt import classify_terminal, validate_attempt_artifacts
from fpga.matched_v2.generator.emit_cell import (
    build_manifest,
    emit_word_hex_svh,
    patch_logic_hex_paths,
    synth_defines,
    verilator_defines,
    write_hex_words,
    write_logic_bank_hex_files,
)
from fpga.matched_v2.generator.emit_ooc import emit_ooc_top_sv
from fpga.p_storage.explicit_init import emit_logic_inferred_sv
from fpga.matched_v2.generator.op_layout import OpLayout, digest_scheduled_op_stream_canonical, digest_words_canonical, pack_words
from fpga.matched_v2.runner.cell import CLOSURE_MATCHED_V2, CellSpec
from fpga.matched_v2.runner.evidence import (
    attach_stage,
    build_evidence_skeleton,
    finalize_evidence,
    maybe_archive_raw,
    write_status_summary,
)
from fpga.matched_v2.runner.worktree import ensure_worktree

INTERVENTION_CODES = (
    Path("/agent/repos/taalas-sim-exec/results/matched_v2/intervention_definition/t16_p8_op_rearranged_synthetic.codes")
)


def load_op_stream(path: Path) -> list[int]:
    return [int(b) & 3 for b in path.read_bytes()]


def emit_intervention_gen(gen_dir: Path, op_stream: list[int], source_commit: str) -> None:
    p = 8
    family = "logic"
    words = pack_words(op_stream, p)
    layout = OpLayout(
        image_id="T16",
        p=p,
        i_extent=128,
        j_extent=128,
        rowmajor_codes=tuple(0 for _ in range(16384)),
        op_stream=tuple(op_stream),
        words=tuple(words),
    )
    gen_dir.mkdir(parents=True, exist_ok=True)
    hex_path = gen_dir / f"weight_words_P{p}.hex"
    write_hex_words(list(words), p, hex_path)
    emit_word_hex_svh(gen_dir, hex_path)
    write_logic_bank_hex_files(list(words), p, gen_dir)
    gen_logic = emit_logic_inferred_sv(list(op_stream), p, layout.n_trits, depth_label="N_TRITS")
    gen_logic = patch_logic_hex_paths(gen_logic, gen_dir, p)
    (gen_dir / f"weight_logic_inferred_P{p}.sv").write_text(gen_logic)
    top_sv = emit_ooc_top_sv(
        family=family,
        p=p,
        depth_words=layout.depth_words,
        addr_w=layout.addr_w,
        n_trits=layout.n_trits,
    )
    (gen_dir / f"top_{family}_P{p}.sv").write_text(top_sv)
    manifest = build_manifest(
        family=family,
        p=p,
        out_dir=gen_dir,
        layout=layout,
        verilator_defs=verilator_defines(family),
        synth_defs=synth_defines(family),
    )
    (gen_dir / "synthesis_manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    meta = {
        "package": "WP09_intervention",
        "image": "T16",
        "intervention": "histogram_preserving_lane_sort_within_64_word_blocks",
        "variant": "rearranged_synthetic",
        "p": p,
        "family": family,
        "n_trits": layout.n_trits,
        "layout": "S0_OP",
        "op_stream_digest": digest_scheduled_op_stream_canonical(op_stream),
        "word_digest": digest_words_canonical(words, p),
        "source_commit": source_commit,
        "private_out_dir": str(gen_dir.resolve()),
    }
    (gen_dir / "cell_meta.json").write_text(json.dumps(meta, indent=2) + "\n")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--exec-sha", required=True)
    ap.add_argument("--chipdb-sha", default=None)
    ap.add_argument("--attempt-id", default="accept_intervention_s7")
    args = ap.parse_args()

    if not INTERVENTION_CODES.is_file():
        subprocess.run(
            [
                "git",
                "-C",
                str(EXEC),
                "checkout",
                "origin/cursor/fccm-matched-v2-wp04",
                "--",
                "results/matched_v2/intervention_definition",
            ],
            check=True,
        )

    out_root = REPO / "results/matched_v2/intervention_runs/logic"
    attempt_id = args.attempt_id
    attempt_dir = (out_root / "T16_OP_logic_P8__seed7" / attempt_id).resolve()
    status_path = attempt_dir / "status_summary.json"
    if status_path.is_file():
        ev = json.loads(status_path.read_text())
        if ev.get("terminal_status") == "qualified" and ev.get("candidate_label") == LABEL:
            rec_path = ev.get("receipt_path")
            res = json.loads(Path(rec_path).read_text()) if rec_path else {}
            resources = res.get("resources") or {}
            print(
                json.dumps(
                    {
                        "ok": True,
                        "skipped": True,
                        "attempt_id": attempt_id,
                        "attempt_path": str(attempt_dir.relative_to(REPO)),
                        "routed_fmax_mhz": resources.get("routed_fmax_mhz"),
                        "attempt_count": 1,
                        "terminal_status": "qualified",
                    }
                )
            )
            return 0

    attempt_dir.mkdir(parents=True, exist_ok=True)
    gen_dir = attempt_dir / "gen"
    emit_intervention_gen(gen_dir, load_op_stream(INTERVENTION_CODES), args.exec_sha)
    import shutil

    shutil.copy(gen_dir / "cell_meta.json", attempt_dir / "cell_meta.json")
    shutil.copy(gen_dir / "synthesis_manifest.json", attempt_dir / "wp02_synthesis_manifest.json")

    cell = CellSpec(
        image_id="T16",
        family="logic",
        p=8,
        implementation_seed=7,
        series="matched_v2_intervention",
        attempt_label=attempt_id,
        closure=CLOSURE_MATCHED_V2,
        candidate_label=LABEL,
    )
    worktree = ensure_worktree(EXEC, source_sha=args.exec_sha, dest=attempt_dir / "worktree")
    evidence = build_evidence_skeleton(
        cell,
        attempt_id=attempt_id,
        source_sha=args.exec_sha,
        attempt_dir=attempt_dir,
        worktree_root=worktree,
    )
    evidence["intervention"] = {
        "intervention_id": "histogram_preserving_regularity_v1",
        "variant": "rearranged_synthetic",
        "codes_path": str(INTERVENTION_CODES),
    }
    write_status_summary(attempt_dir, evidence)

    script = EXEC / "fpga/matched_v2/runner/run_matched_cell.sh"
    env = os.environ.copy()
    ox = "/agent/repos/taalas-sim-exec/env/openxc7.sh"
    if os.path.isfile(ox):
        env["OPENXC7_ENV"] = ox
    env.update(
        {
            "PYTHON": str(PYTHON_BIN),
            "WORKTREE_ROOT": str(worktree),
            "COORDINATOR_ROOT": str(EXEC),
            "CELL_ATTEMPT_DIR": str(attempt_dir),
            "S0_IMAGE_ID": "T16",
            "IMPLEMENTATION_SEED": "7",
            "IMPLEMENTATION_ATTEMPT": attempt_id,
            "P": "8",
            "SOURCE_GIT_SHA": args.exec_sha,
            "MATCHED_IMAGE": "t16",
            "MATCHED_FAMILY": "logic",
            "MATCHED_SKIP_GENERATE": "1",
            "MATCHED_SKIP_LEGACY_VERIFY": "1",
            "CANDIDATE_LABEL": LABEL,
        }
    )
    proc = subprocess.run(["bash", str(script)], env=env, cwd=worktree, capture_output=True, text=True)
    (attempt_dir / "runner_stdout.log").write_text(proc.stdout)
    (attempt_dir / "runner_stderr.log").write_text(proc.stderr)
    yrc = 0 if (attempt_dir / "netlist.json").is_file() else 1
    attach_stage(evidence, "yosys", yrc, attempt_dir / "yosys.time")
    attach_stage(evidence, "nextpnr", proc.returncode, attempt_dir / "nextpnr.time")
    checks = validate_attempt_artifacts(attempt_dir, cell=cell, expected_seed=7)
    terminal_status, terminal_class = classify_terminal(proc.returncode, checks)
    receipt_path = None
    lines = [ln.strip() for ln in proc.stdout.splitlines() if ln.strip().endswith(".json")]
    if lines:
        receipt_path = Path(lines[-1])
    evidence["candidate_label"] = LABEL
    maybe_archive_raw(attempt_dir, evidence)
    evidence = finalize_evidence(
        evidence,
        terminal_status=terminal_status,
        terminal_classification=terminal_class,
        integrity_checks=checks,
        artifact_index=evidence.get("artifact_index", {}),
        receipt_path=receipt_path,
    )
    write_status_summary(attempt_dir, evidence)

    closure = {
        "receipt_label": LABEL,
        "rtl_commit": WP02,
        "wp02_acceptance_sha": WP02,
        "exec_worktree_sha": args.exec_sha,
    }
    if args.chipdb_sha:
        closure["chipdb_sha256"] = args.chipdb_sha
    (attempt_dir / "implementation_closure.json").write_text(json.dumps(closure, indent=2) + "\n")

    resources = {}
    if receipt_path and receipt_path.is_file():
        rec = json.loads(receipt_path.read_text())
        rec["wp02_acceptance_sha"] = WP02
        receipt_path.write_text(json.dumps(rec, indent=2) + "\n")
        resources = rec.get("resources") or {}

    ok = terminal_status == "qualified"
    result = {
        "ok": ok,
        "attempt_id": attempt_id,
        "attempt_path": str(attempt_dir.relative_to(REPO)),
        "attempt_count": 1,
        "terminal_status": terminal_status,
        "terminal_classification": terminal_class,
        "routed_fmax_mhz": resources.get("routed_fmax_mhz"),
        "slice_lutx": resources.get("slice_lutx"),
    }
    if not ok:
        result["error"] = terminal_class or terminal_status
    print(json.dumps(result))
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())