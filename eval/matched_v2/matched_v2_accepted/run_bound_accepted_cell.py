#!/usr/bin/env python3
"""Run one matched_v2_accepted cell with WP03 bound runner and publish under campaign tree."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import traceback
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt
from fpga.matched_v2.runner.cell import CellSpec
from fpga.matched_v2.runner.run_cell import run_cell

CAMPAIGN = "matched_v2_accepted"
RTL_SHA = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
SUMMARY_PATH = ROOT / "results/matched_v2/core/init_s/matched_v2_accepted/campaign_summary.json"
INTERVENTION_CODES = (
    ROOT / "results/matched_v2/intervention_definition/t16_p8_op_rearranged_synthetic.codes"
)
INTERVENTION_MANIFEST = ROOT / "results/matched_v2/intervention_definition/intervention_manifest.json"
OUT_ROOT = ROOT / "results/matched_v2/runner_tests/bound_cells_accepted"
CONTROL_CORE_META = (
    ROOT
    / "results/matched_v2/core/init_s/matched_v2_accepted/P8/s7/T16/cell_meta.json"
)


def dest_for(cell: CellSpec) -> Path:
    base = ROOT / "results/matched_v2"
    if cell.series == "matched_v2_core":
        return (
            base
            / f"core/init_s/{CAMPAIGN}/P{cell.p}/s{cell.implementation_seed}/{cell.image_id}"
        )
    if cell.series == "matched_v2_replication":
        return (
            base
            / f"replication/P{cell.p}/init_s/{CAMPAIGN}/s{cell.implementation_seed}/{cell.image_id}"
        )
    if cell.series == "matched_v2_intervention":
        return base / f"intervention_runs/init_s/{CAMPAIGN}/rearranged_synthetic"
    raise ValueError(cell.series)


def archive_unbound(dest: Path) -> None:
    prov = dest / "provisional_unbound"
    prov.mkdir(parents=True, exist_ok=True)
    for pat in ("p_storage_*.json",):
        for src in dest.glob(pat):
            if "provisional_unbound" in str(src):
                continue
            dst = prov / src.name
            if dst.is_file():
                continue
            shutil.move(str(src), str(dst))


def assert_wp09(cell: CellSpec, receipt: dict, meta: dict) -> None:
    if cell.series != "matched_v2_intervention":
        return
    man = json.loads(INTERVENTION_MANIFEST.read_text())
    variant = man["variants"]["rearranged_synthetic"]
    expect_stream = variant["scheduled_stream_sha256"]
    expect_words = variant["packed_words_sha256"]
    if meta.get("op_stream_digest") != expect_stream:
        raise SystemExit(
            f"WP09 op_stream_digest mismatch: expected {expect_stream}, got {meta.get('op_stream_digest')}"
        )
    if meta.get("word_digest") != expect_words:
        raise SystemExit(
            f"WP09 word_digest mismatch (loaded banks): expected {expect_words}, got {meta.get('word_digest')}"
        )
    family_key = f"init_s_P{cell.p}"
    control_mem = (man["variants"]["original"].get("loaded_memory_sha256") or {}).get(family_key)
    loaded_mem = meta.get("loaded_memory_sha256")
    if not loaded_mem:
        raise SystemExit("WP09 missing loaded_memory_sha256 in cell_meta")
    if control_mem and loaded_mem == control_mem:
        raise SystemExit(
            f"WP09 treatment loaded_memory_sha256 equals control ({loaded_mem})"
        )
    expect_mem = (variant.get("loaded_memory_sha256") or {}).get(family_key)
    if expect_mem and loaded_mem != expect_mem:
        raise SystemExit(
            f"WP09 loaded_memory_sha256 mismatch: expected {expect_mem}, got {loaded_mem}"
        )
    control_stream = man["variants"]["original"]["scheduled_stream_sha256"]
    if meta.get("op_stream_digest") == control_stream:
        raise SystemExit("WP09 treatment stream digest equals control original")
    if CONTROL_CORE_META.is_file():
        control = json.loads(CONTROL_CORE_META.read_text())
        if meta.get("op_stream_digest") == control.get("op_stream_digest"):
            raise SystemExit("WP09 treatment op_stream_digest equals control core cell_meta")
        treat_loaded = meta.get("loaded_memory_sha256")
        control_loaded = control.get("loaded_memory_sha256")
        if treat_loaded and control_loaded and treat_loaded == control_loaded:
            raise SystemExit("WP09 treatment loaded_memory_sha256 equals control core")
    gates = (receipt.get("resolved_sources") or {}).get("gates") or {}
    if gates.get("treatment_ne_control_digest") is False:
        raise SystemExit("WP09 post_synth loaded-memory gate failed (treatment equals control)")


def _receipt_path_for(attempt: Path, evidence: dict) -> Path:
    rp = evidence.get("receipt_path")
    if rp and Path(rp).is_file():
        return Path(rp)
    pub = attempt / "receipt_publish"
    if pub.is_dir():
        files = sorted(pub.glob("p_storage_*.json"))
        if files:
            return files[0]
    raise SystemExit(f"qualified run missing receipt under {attempt}")


def publish_cell(cell: CellSpec, evidence: dict) -> Path:
    attempt = Path(evidence["paths"]["attempt_dir"])
    receipt_path = _receipt_path_for(attempt, evidence)
    doc = json.loads(receipt_path.read_text())
    issues = validate_bound_core_receipt(doc)
    if issues:
        raise SystemExit(f"validate_bound_core_receipt failed: {issues}")

    meta_path = attempt / "cell_meta.json"
    if meta_path.is_file():
        assert_wp09(cell, doc, json.loads(meta_path.read_text()))

    dest = dest_for(cell)
    dest.mkdir(parents=True, exist_ok=True)
    archive_unbound(dest)

    campaign_name = (
        f"p_storage_P{cell.p}_init_s_s{cell.implementation_seed}_"
        f"{CAMPAIGN}__{cell.cell_id.replace('::', '__')}__a1.json"
    )
    if cell.series == "matched_v2_intervention":
        campaign_name = f"p_storage_P{cell.p}_init_s_s{cell.implementation_seed}_{CAMPAIGN}__intervention.json"
    shutil.copy2(receipt_path, dest / campaign_name)

    for name in (
        "status_summary.json",
        "yosys.time",
        "nextpnr.time",
        "cell_meta.json",
        "wp02_synthesis_manifest.json",
    ):
        src = attempt / name
        if src.is_file():
            shutil.copy2(src, dest / name)

    # Flat T16 canonical for P32 / replication seeds not in WP02 six-pack.
    if cell.series == "matched_v2_core" and cell.image_id == "T16" and cell.p == 32:
        flat_dir = ROOT / f"results/matched_v2/core/init_s/P{cell.p}/s{cell.implementation_seed}/T16"
        flat_dir.mkdir(parents=True, exist_ok=True)
        prov = flat_dir / "provisional_unbound"
        prov.mkdir(exist_ok=True)
        flat_name = f"p_storage_P{cell.p}_init_s_s{cell.implementation_seed}.json"
        old = flat_dir / flat_name
        if old.is_file():
            shutil.move(str(old), str(prov / flat_name))
        shutil.copy2(receipt_path, flat_dir / flat_name)

    return dest


def update_summary(cell: CellSpec, evidence: dict, dest: Path) -> None:
    SUMMARY_PATH.parent.mkdir(parents=True, exist_ok=True)
    doc = (
        json.loads(SUMMARY_PATH.read_text())
        if SUMMARY_PATH.is_file()
        else {
            "campaign": CAMPAIGN,
            "rtl_commit": RTL_SHA,
            "started_at": datetime.now(timezone.utc).isoformat(),
            "cells": {},
        }
    )
    key = f"{cell.image_id}|P{cell.p}|s{cell.implementation_seed}|{cell.series}"
    fmax = None
    rp = evidence.get("receipt_path")
    if rp and Path(rp).is_file():
        fmax = json.loads(Path(rp).read_text()).get("resources", {}).get("routed_fmax_mhz")
    doc["cells"][key] = {
        "status": evidence.get("terminal_status"),
        "bound": True,
        "classification": evidence.get("terminal_classification"),
        "attempt_count": evidence.get("attempt_count", 1),
        "routed_fmax_mhz": fmax,
        "dest": str(dest),
        "failure_archive": None,
    }
    doc["updated_at"] = datetime.now(timezone.utc).isoformat()
    qualified = sum(1 for c in doc["cells"].values() if c.get("status") == "qualified")
    doc["qualified_count"] = qualified
    doc["bound_qualified_count"] = sum(
        1 for c in doc["cells"].values() if c.get("status") == "qualified" and c.get("bound")
    )
    doc["cell_count"] = len(doc["cells"])
    SUMMARY_PATH.write_text(json.dumps(doc, indent=2) + "\n")


def run_bound(cell: CellSpec, attempt_id_base: str) -> dict:
    last_ev: dict = {}
    for attempt_n in range(1, 4):
        attempt_id = f"{attempt_id_base}::a{attempt_n}"
        ev = run_cell(
            repo_root=ROOT,
            cell=cell,
            output_root=OUT_ROOT,
            source_sha=RTL_SHA,
            attempt_id=attempt_id,
        )
        ev["attempt_count"] = attempt_n
        last_ev = ev
        if ev.get("terminal_status") == "qualified":
            break
    return last_ev


def main() -> int:
    if len(sys.argv) < 4:
        raise SystemExit(
            "usage: run_bound_accepted_cell.py IMAGE P SEED [series]"
        )
    image, p_s, seed_s = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    if image.upper().endswith("_OP"):
        image = image[: -len("_OP")]
    series = sys.argv[4] if len(sys.argv) > 4 else "matched_v2_core"
    sched = None
    iv = None
    if series == "matched_v2_intervention":
        sched = INTERVENTION_CODES
        iv = "rearranged_synthetic"
    cell = CellSpec(
        image_id=image,
        family="init_s",
        p=p_s,
        implementation_seed=seed_s,
        series=series,
        attempt_label=CAMPAIGN,
        candidate_label=CAMPAIGN,
        scheduled_codes_file=sched,
        intervention_variant=iv,
    )
    attempt_id = f"bound_accepted::{series}::{cell.cell_id}"
    try:
        ev = run_bound(cell, attempt_id)
        if ev.get("terminal_status") != "qualified":
            print(json.dumps(ev, indent=2), file=sys.stderr)
            return 1
        dest = publish_cell(cell, ev)
        update_summary(cell, ev, dest)
        print(
            json.dumps(
                {"dest": str(dest), "status": "qualified", "bound": True},
                indent=2,
            )
        )
        return 0
    except Exception as e:
        traceback.print_exc()
        fail_dir = OUT_ROOT / "failures" / cell.cell_id.replace("::", "__")
        fail_dir.mkdir(parents=True, exist_ok=True)
        (fail_dir / "error.txt").write_text(str(e) + "\n" + traceback.format_exc())
        return 2


if __name__ == "__main__":
    raise SystemExit(main())