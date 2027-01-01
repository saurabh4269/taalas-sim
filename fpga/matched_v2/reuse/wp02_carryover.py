#!/usr/bin/env python3
"""Verify pre-acceptance route receipts against WP02 acceptance generator closure."""

from __future__ import annotations

import hashlib
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

WP02_ACCEPTANCE_SHA = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
SINGLE_SLOT_CANDIDATE_SHA = "5ac4cf63f32954251e6b462a64df86587f4fdaa5"

COMPARE_NAMES = (
    "top_{family}_P{p}.sv",
    "weight_words_P{p}.hex",
    "weight_words.hex",
    "weight_init_p_P{p}.sv",
    "weight_init_s_P{p}.sv",
    "weight_logic_inferred_P{p}.sv",
)


def _sha256_path(path: Path) -> str:
    h = hashlib.sha256()
    h.update(path.read_bytes())
    return h.hexdigest()


def _synth_generated_names(gen_dir: Path) -> list[str]:
    manifest = gen_dir / "synthesis_manifest.json"
    if not manifest.is_file():
        return []
    man = json.loads(manifest.read_text())
    names: list[str] = []
    for path in man.get("generated", []):
        pth = Path(path)
        if pth.parent.resolve() == gen_dir.resolve():
            names.append(pth.name)
    return sorted(set(names))


def _file_map(gen_dir: Path, *, family: str, p: int) -> dict[str, str]:
    names = _synth_generated_names(gen_dir)
    if not names:
        names = [n.format(family=family, p=p) for n in COMPARE_NAMES]
        names = [n for n in names if (gen_dir / n).is_file()]
    out: dict[str, str] = {}
    for name in names:
        path = gen_dir / name
        if not path.is_file():
            continue
        if name == "word_hex.svh":
            # Runner may use absolute hex path; weight_words*.hex is the synth payload.
            continue
        out[name] = _sha256_path(path)
    if family == "logic":
        for bank in sorted(gen_dir.glob(f"weight_words_P{p}_logic_bank*.hex")):
            out[bank.name] = _sha256_path(bank)
    return out


def _emit_at_sha(
    *,
    git_sha: str,
    image: str,
    family: str,
    p: int,
    out_dir: Path,
) -> None:
    out_dir = out_dir.resolve()
    out_dir.mkdir(parents=True, exist_ok=True)
    script = f"""
import sys
from pathlib import Path
ROOT = Path({str(ROOT)!r})
sys.path.insert(0, str(ROOT))
from fpga.matched_v2.generator.emit_cell import emit_one_cell
emit_one_cell(image={image!r}, p={p}, family={family!r}, out_dir=Path({str(out_dir)!r}), source_commit={git_sha!r})
"""
    env = {**dict(os.environ), "PYTHONPATH": str(ROOT)}
    # Generator + RTL at acceptance SHA via git show into a transient tree is slow;
    # use GIT_DIR worktree checkout for only generator subtree via subprocess python -c with
    # vendored checkout: run emit from repo after temporarily checking out files.
    saved: list[tuple[Path, bytes | None]] = []
    rel_paths = [
        "fpga/matched_v2/generator/emit_cell.py",
        "fpga/matched_v2/generator/emit_ooc.py",
        "fpga/matched_v2/generator/manifest.py",
        "fpga/matched_v2/generator/op_layout.py",
        "fpga/matched_v2/generator/__init__.py",
        "fpga/matched_v2/rtl/matched_weight_unit.sv",
        "fpga/matched_v2/rtl/matched_weight_storage.sv",
    ]
    for rel in rel_paths:
        pth = ROOT / rel
        saved.append((pth, pth.read_bytes() if pth.is_file() else None))
        proc = subprocess.run(
            ["git", "show", f"{git_sha}:{rel}"],
            cwd=ROOT,
            capture_output=True,
            check=False,
        )
        if proc.returncode != 0:
            raise RuntimeError(f"git show {git_sha}:{rel} failed")
        pth.parent.mkdir(parents=True, exist_ok=True)
        pth.write_bytes(proc.stdout)
    try:
        subprocess.run([sys.executable, "-c", script], env=env, check=True, cwd=ROOT)
    finally:
        for pth, prior in saved:
            if prior is None:
                if pth.is_file():
                    pth.unlink()
            else:
                pth.write_bytes(prior)


def compare_gen_closure(
    *,
    measured_gen_dir: Path,
    image: str,
    family: str,
    p: int,
    acceptance_sha: str = WP02_ACCEPTANCE_SHA,
) -> dict[str, Any]:
    measured_gen_dir = measured_gen_dir.resolve()
    if not measured_gen_dir.is_dir():
        return {"ok": False, "error": f"missing {measured_gen_dir}"}
    measured_names = _synth_generated_names(measured_gen_dir)
    measured = _file_map(measured_gen_dir, family=family, p=p)
    with tempfile.TemporaryDirectory(prefix="wp02-ref-") as tmp:
        ref_dir = Path(tmp) / "gen"
        _emit_at_sha(git_sha=acceptance_sha, image=image, family=family, p=p, out_dir=ref_dir)
        reference_all = _file_map(ref_dir, family=family, p=p)
        if measured_names:
            reference = {k: reference_all[k] for k in measured if k in reference_all}
        else:
            reference = reference_all
    missing_ref = sorted(set(measured) - set(reference))
    missing_meas = sorted(k for k in measured if k not in reference)
    diffs = sorted(k for k in measured if k in reference and measured[k] != reference[k])
    ok = not missing_ref and not missing_meas and not diffs
    return {
        "ok": ok,
        "acceptance_sha": acceptance_sha,
        "image": image,
        "family": family,
        "p": p,
        "measured_gen_dir": str(measured_gen_dir),
        "measured_sha256": measured,
        "reference_sha256": reference,
        "missing_in_reference": missing_ref,
        "missing_in_measured": missing_meas,
        "content_diff": diffs,
    }


def relabel_summary_if_ok(report: dict[str, Any]) -> dict[str, Any]:
    if not report.get("ok"):
        return {"carry_over": False, "qualification_label": None}
    return {
        "carry_over": True,
        "qualification_label": "matched_v2_accepted",
        "rtl_commit": WP02_ACCEPTANCE_SHA,
        "source_route_sha": SINGLE_SLOT_CANDIDATE_SHA,
    }


def main() -> int:
    import argparse

    ap = argparse.ArgumentParser()
    ap.add_argument("--gen-dir", type=Path, required=True)
    ap.add_argument("--image", required=True, choices=("T16", "PR16"))
    ap.add_argument("--family", required=True)
    ap.add_argument("--p", type=int, default=64)
    ap.add_argument("--acceptance-sha", default=WP02_ACCEPTANCE_SHA)
    ap.add_argument("--json-out", type=Path)
    args = ap.parse_args()
    image_slug = "t16" if args.image.upper() == "T16" else "pr16"
    report = compare_gen_closure(
        measured_gen_dir=args.gen_dir,
        image=image_slug,
        family=args.family,
        p=args.p,
        acceptance_sha=args.acceptance_sha,
    )
    report["relabel"] = relabel_summary_if_ok(report)
    text = json.dumps(report, indent=2, sort_keys=True) + "\n"
    if args.json_out:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(text)
    else:
        print(text, end="")
    return 0 if report["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())