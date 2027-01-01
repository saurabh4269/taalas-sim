#!/usr/bin/env python3
"""WP02 acceptance hard gates for matched_v2 Vivado OOC runs."""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.wp02_carryover_closure import closure_hashes, manifest_sources  # noqa: E402
from fpga.vivado.parse_reports import parse_utilization  # noqa: E402
from fpga.vivado.post_synth_datapath_gate import check_utilization  # noqa: E402

ACCEPTANCE_RECORD = ROOT / "results/matched_v2/qualification/wp02_acceptance_record.json"
DEFAULT_ACCEPT_SHA = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
UNIT_SHA = "986ed8b29849349a65bcb7b9c6d5f6d9ca24dc491552c647db94ba80608d486d"


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def load_acceptance_artifacts() -> dict[str, str]:
    if ACCEPTANCE_RECORD.is_file():
        doc = json.loads(ACCEPTANCE_RECORD.read_text())
        arts = doc.get("artifact_sha256") or {}
        return {Path(k).name: str(v) for k, v in arts.items()}
    return {"matched_weight_unit.sv": UNIT_SHA}


def check_tag_width_16(manifest_path: Path, manifest: dict[str, Any]) -> list[str]:
    errors: list[str] = []
    unit_paths = [Path(p) for p in manifest.get("rtl") or [] if "matched_weight_unit" in p]
    if unit_paths:
        text = unit_paths[0].read_text()
        if not re.search(r"parameter\s+int\s+TAG_W\s*=\s*16\b", text):
            errors.append("tag_w: matched_weight_unit.sv TAG_W != 16")
        if sha256_file(unit_paths[0]) != load_acceptance_artifacts().get("matched_weight_unit.sv"):
            errors.append("tag_w: matched_weight_unit.sv sha256 != acceptance 986ed8b2…")
    ooc_mod = str(manifest.get("ooc_top_module") or "")
    if ooc_mod.startswith("matched_v2_"):
        top = manifest_path.parent / f"{ooc_mod.replace('matched_v2_', 'top_')}.sv"
        if top.is_file():
            body = top.read_text()
            if re.search(r"req_tag\s*\[\s*7\s*:\s*0\s*\]", body):
                errors.append(f"tag_w: 8-bit req_tag in {top.name}")
            if "req_tag" in body and not re.search(
                r"(req_tag\s*\[\s*15\s*:\s*0\s*\]|logic\s+\[15:0\]\s+req_tag|TAG_W-1:0\]\s+req_tag)",
                body,
            ):
                errors.append(f"tag_w: no 16-bit req_tag in {top.name}")
            if "TAG_W" in body and re.search(r"TAG_W\s*=\s*8\b", body):
                errors.append(f"tag_w: TAG_W=8 in {top.name}")
    return errors


def check_source_closure(
    manifest_path: Path,
    *,
    dynamic: bool,
    acceptance_sha: str,
    acceptance_rtl_dir: Path | None,
) -> list[str]:
    errors: list[str] = []
    manifest = json.loads(manifest_path.read_text())
    manifest["_manifest_dir"] = str(manifest_path.parent)
    hashes = closure_hashes(manifest_path, dynamic=dynamic)
    artifacts = load_acceptance_artifacts()

    for _name, path in manifest_sources(manifest, dynamic=dynamic):
        if not path.is_file():
            errors.append(f"source_closure: missing {path}")
            continue
        digest = sha256_file(path)
        base = path.name
        if base == "matched_weight_unit.sv":
            want = artifacts.get("matched_weight_unit.sv", UNIT_SHA)
            if digest != want:
                errors.append(f"source_closure: {base} sha256 {digest[:12]}… != acceptance {want[:12]}…")
    if acceptance_rtl_dir and acceptance_rtl_dir.is_dir():
        unit = acceptance_rtl_dir / "fpga/matched_v2/rtl/matched_weight_unit.sv"
        if unit.is_file() and sha256_file(unit) != artifacts.get("matched_weight_unit.sv"):
            errors.append("source_closure: worktree unit sha256 != acceptance record")
    meta_p = manifest_path.parent / "cell_meta.json"
    if meta_p.is_file():
        meta = json.loads(meta_p.read_text())
        sc = str(meta.get("source_commit") or "")
        if sc and sc != acceptance_sha:
            errors.append(f"source_commit: cell_meta {sc[:12]}… != acceptance {acceptance_sha[:12]}…")
    return errors


def check_label_not_only_evidence(
    *,
    release_label: str,
    wp02_commit: str,
    acceptance_sha: str,
) -> list[str]:
    errors: list[str] = []
    if release_label == "matched_v2_accepted" and wp02_commit != acceptance_sha:
        errors.append(
            "label_reuse: release_label matched_v2_accepted but wp02_commit "
            f"{wp02_commit[:12]}… != {acceptance_sha[:12]}…"
        )
    return errors


def run_gates(
    *,
    manifest_path: Path,
    synth_util_path: Path,
    dynamic: bool,
    wp02_commit: str,
    release_label: str,
    acceptance_sha: str,
    acceptance_rtl_dir: Path | None,
) -> dict[str, Any]:
    manifest = json.loads(manifest_path.read_text())
    family = str(manifest.get("family") or "")
    util = parse_utilization(synth_util_path)
    util_errors = check_utilization(util, family=family)
    errors: list[str] = []
    errors.extend(util_errors)
    errors.extend(check_tag_width_16(manifest_path, manifest))
    errors.extend(
        check_source_closure(
            manifest_path,
            dynamic=dynamic,
            acceptance_sha=acceptance_sha,
            acceptance_rtl_dir=acceptance_rtl_dir,
        )
    )
    errors.extend(
        check_label_not_only_evidence(
            release_label=release_label,
            wp02_commit=wp02_commit,
            acceptance_sha=acceptance_sha,
        )
    )
    return {
        "ok": not errors,
        "errors": errors,
        "acceptance_sha": acceptance_sha,
        "wp02_commit": wp02_commit,
        "release_label": release_label,
        "dynamic": dynamic,
        "post_synth": {
            "slice_lutx": util.slice_luts,
            "ff": util.slice_ff,
            "ramb36": util.ramb36,
            "lut_as_memory": util.lut_as_memory,
            "distributed_ram_cells": util.distributed_ram_cells,
        },
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--manifest", type=Path, required=True)
    ap.add_argument("--synth-util", type=Path, required=True)
    ap.add_argument("--dynamic", action="store_true")
    ap.add_argument("--wp02-commit", default=DEFAULT_ACCEPT_SHA)
    ap.add_argument("--release-label", default="matched_v2_accepted")
    ap.add_argument("--acceptance-rtl-dir", type=Path, default=None)
    args = ap.parse_args()
    if not args.dynamic:
        ooc = json.loads(args.manifest.read_text()).get("ooc_top_module", "")
        args.dynamic = ooc.endswith("_dynready")
    report = run_gates(
        manifest_path=args.manifest,
        synth_util_path=args.synth_util,
        dynamic=args.dynamic,
        wp02_commit=args.wp02_commit,
        release_label=args.release_label,
        acceptance_sha=DEFAULT_ACCEPT_SHA,
        acceptance_rtl_dir=args.acceptance_rtl_dir,
    )
    gate_json = args.synth_util.parent / "acceptance_gates.json"
    gate_json.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))
    if not report["ok"]:
        raise SystemExit(1)


if __name__ == "__main__":
    main()