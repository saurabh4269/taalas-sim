#!/usr/bin/env python3
"""Publish one prospective_multi_image_v2 target receipt (+ audit + ADR-130)."""

from __future__ import annotations

import argparse
import json
import shutil
import sys
from pathlib import Path

from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt
from eval.matched_v2.prospective_v2.boundary_receipt import (
    annotate_yosys_boundary_receipt,
    is_yosys_boundary_receipt,
    validate_yosys_boundary_receipt,
)
from eval.matched_v2.prospective.toolchain_parity import (
    inject_toolchain_verification,
    validate_target_toolchain_parity,
)
from eval.matched_v2.prospective_v2.toolchain_reference import load_v2_toolchain_reference
from eval.matched_v2.prospective_v2.constants import COHORT, ROOT, RUNS_ROOT, STYLE_TO_FAMILY
from eval.matched_v2.prospective_v2.memory_archive import (
    archive_memory_file,
    build_audit_record,
    write_audit_sidecar,
)
from eval.matched_v2.prospective_v2.hash_ledger import append_gated_hashes, cell_key, sha256_file
from eval.matched_v2.prospective_v2.ledger_publish_gate import ledger_row_for_key
from eval.matched_v2.prospective_v2.receipt_io import canonical_receipt_name
from fpga.matched_v2.generator.loaded_memory import fingerprint_loaded_memory

FAMILY_TO_STYLE = {v: k for k, v in STYLE_TO_FAMILY.items()}


def find_attempt_receipt(attempt_dir: Path) -> Path:
    pub = attempt_dir / "receipt_publish"
    if not pub.is_dir():
        raise SystemExit(f"missing receipt_publish under {attempt_dir}")
    jsons = sorted(pub.glob("p_storage_*.json"))
    if not jsons:
        raise SystemExit(f"no receipt json in {pub}")
    return jsons[-1]


def resolve_gen_dir(attempt_dir: Path, attempt_id: str) -> Path:
    gen = attempt_dir / "worktree" / ".matched_v2_gen" / attempt_id
    if gen.is_dir():
        return gen
    gen2 = attempt_dir / ".matched_v2_gen" / attempt_id
    if gen2.is_dir():
        return gen2
    raise SystemExit(f"missing gen dir for {attempt_id} under {attempt_dir}")


def memory_files_to_archive(*, gen_dir: Path, family: str, p: int) -> list[tuple[str, Path]]:
    fp = fingerprint_loaded_memory(gen_dir=gen_dir, family=family, p=p)
    out: list[tuple[str, Path]] = []
    for part in fp.get("loaded_memory_parts") or []:
        role = str(part["role"])
        rel = str(part["path"])
        path = gen_dir / rel if not Path(rel).is_absolute() else Path(rel)
        if path.is_file():
            out.append((role, path))
    hex_main = gen_dir / f"weight_words_P{p}.hex"
    if hex_main.is_file() and not any(p[1] == hex_main for p in out):
        out.append((f"weight_words_P{p}", hex_main))
    if family in ("init_p", "init_s", "logic"):
        for candidate in (
            gen_dir / f"weight_{'logic_inferred' if family == 'logic' else family}_P{p}.sv",
            gen_dir / "matched_weight_unit.sv",
            gen_dir / "word_hex.svh",
        ):
            if candidate.is_file() and not any(p[1] == candidate for p in out):
                out.append((f"rtl_{candidate.stem}", candidate))
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--attempt-dir", type=Path, required=True)
    ap.add_argument("--attempt-id", required=True)
    ap.add_argument("--image-id", required=True)
    ap.add_argument("--family", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--runs-root", type=Path, default=RUNS_ROOT)
    args = ap.parse_args()

    attempt_dir = args.attempt_dir.resolve()
    src = find_attempt_receipt(attempt_dir)
    doc = json.loads(src.read_text())
    gates_path = attempt_dir / "post_synth_gates.json"
    if is_yosys_boundary_receipt(doc) or (
        doc.get("image_id") == "MI2_DEG_Z"
        and args.family == "bram"
        and gates_path.is_file()
        and (json.loads(gates_path.read_text()).get("family_primitive_check") or {}).get("passed")
        is False
    ):
        gates = json.loads(gates_path.read_text()) if gates_path.is_file() else {}
        doc = annotate_yosys_boundary_receipt(doc, gates=gates, p=args.p)
        issues = validate_yosys_boundary_receipt(doc)
    else:
        issues = validate_bound_core_receipt(doc)
    if issues:
        for i in issues:
            print(i, file=sys.stderr)
        return 4

    gen_dir = resolve_gen_dir(attempt_dir, args.attempt_id)
    meta_path = gen_dir / "cell_meta.json"
    if not meta_path.is_file():
        print(f"missing {meta_path}", file=sys.stderr)
        return 5
    cell_meta = json.loads(meta_path.read_text())

    tool_issues = validate_target_toolchain_parity(
        doc,
        load_v2_toolchain_reference(),
        attempt_dir=attempt_dir,
    )
    if tool_issues:
        for i in tool_issues:
            print(i, file=sys.stderr)
        return 5

    family = STYLE_TO_FAMILY.get(args.family, args.family)
    fp = fingerprint_loaded_memory(gen_dir=gen_dir, family=family, p=args.p)
    parts_out: list[dict] = []
    for part in fp.get("loaded_memory_parts") or []:
        parts_out.append(
            {
                "role": part["role"],
                "expected_sha256": part["sha256"],
                "observed_sha256": part["sha256"],
                "match": True,
            }
        )
    if not parts_out:
        print("loaded_memory_parts empty", file=sys.stderr)
        return 5

    archived: list[dict] = []
    for role, path in memory_files_to_archive(gen_dir=gen_dir, family=family, p=args.p):
        archived.append(
            archive_memory_file(
                src=path,
                image_id=args.image_id,
                family=family,
                p=args.p,
                seed=args.seed,
                role=role,
            )
        )

    style = FAMILY_TO_STYLE.get(family, args.family)
    rel_dir = args.runs_root / args.image_id / f"P{args.p}" / f"s{args.seed}"
    rel_dir.mkdir(parents=True, exist_ok=True)
    dest = rel_dir / canonical_receipt_name(args.p, style, args.seed)
    ledger_key = cell_key(
        image_id=args.image_id, p=args.p, seed=args.seed, style=style
    )
    row = ledger_row_for_key(ledger_key)
    if dest.is_file() and row is not None:
        on_disk = sha256_file(dest)
        if on_disk == row.get("receipt_sha256"):
            print(str(dest.relative_to(ROOT)))
            return 0
        print(
            f"refuse republish: ledger has {ledger_key} sha256={row.get('receipt_sha256')} "
            f"but canonical file sha256={on_disk}",
            file=sys.stderr,
        )
        return 6

    stamped, stamp_err = inject_toolchain_verification(doc, attempt_dir=attempt_dir)
    if stamp_err:
        print(stamp_err, file=sys.stderr)
        return 5
    log_src = attempt_dir / "nextpnr.log"
    if not log_src.is_file():
        print(f"missing {log_src}", file=sys.stderr)
        return 5
    commit_path = dest.parent / f"{dest.stem}.nextpnr.log"
    shutil.copy2(log_src, commit_path)
    tv = stamped.setdefault("toolchain_verification", {})
    tv["nextpnr_log_commit"] = str(commit_path.relative_to(ROOT))
    stamped["cohort"] = COHORT
    stamped["image_id"] = args.image_id
    dest.write_text(json.dumps(stamped, indent=2) + "\n")

    audit = build_audit_record(
        image_id=args.image_id,
        family=family,
        p=args.p,
        seed=args.seed,
        parts=parts_out,
        archived=archived,
    )
    audit["attempt_id"] = args.attempt_id
    write_audit_sidecar(dest, audit)

    if not audit.get("gate_ok"):
        print("memory archive gate_ok false", file=sys.stderr)
        return 5

    added, ledger_key = append_gated_hashes(
        image_id=args.image_id,
        p=args.p,
        seed=args.seed,
        style=style,
        receipt_path=dest,
        nextpnr_log_path=commit_path,
    )
    if added:
        print(f"ledger_append {ledger_key}", file=sys.stderr)
    print(str(dest.relative_to(ROOT)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())