#!/usr/bin/env python3
"""Reviewer-facing UpdateMEM / Data2Mem vs openXC7 FASM-path baseline (Track C EXT2).

Doc-sourced AMD capability facts plus measured openXC7 timings from committed reuse
receipts. Vivado updatemem timings are recorded only when tooling is present on PATH.
"""

from __future__ import annotations

import json
import shutil
import subprocess
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]

INCREMENTAL_BENEFIT = ROOT / "results/matched_v2/reuse/committed/incremental_benefit_measure.json"
VERIFIED_UPDATE = ROOT / "results/matched_v2/reuse/committed/verified_independent_update.json"

COMMITTED_JSON = ROOT / "results/matched_v2/reuse/committed/vendor_updatemem_baseline.json"
DOC_MD = ROOT / "docs/matched_v2/vendor_updatemem_baseline.md"
DEFAULT_TEX = ROOT / "paper/track_c/generated/table_vendor_updatemem_baseline.tex"

DOC_REFERENCES: list[dict[str, str]] = [
    {
        "id": "ug1580",
        "title": "UpdateMEM User Guide (UG1580)",
        "url": "https://docs.amd.com/r/en-US/ug1580-updatemem",
        "verified_url_fetch": "2027-01-02",
        "fact": "updatemem merges ELF/MEM data into an existing BIT using an MMI file; targets block RAM init.",
    },
    {
        "id": "ug898_ch7",
        "title": "UG898 Ch.7 (Embedded Processor Hardware Design)",
        "url": "https://docs.amd.com/api/khub/documents/LMrDynoMIY0C2Ppn86Jj_w/content",
        "verified_url_fetch": "2027-01-02",
        "fact": "Documents UpdateMEM inputs: BIT, MMI, ELF/MEM; maps contiguous data across block RAMs only.",
    },
    {
        "id": "ug835_write_mem_info",
        "title": "write_mem_info (UG835)",
        "url": "https://docs.amd.com/r/en-US/ug835-vivado-tcl-commands/write_mem_info",
        "verified_url_fetch": "2027-01-02",
        "fact": "MMI requires an open implemented design with placed BRAM locations.",
    },
    {
        "id": "ug658",
        "title": "Data2MEM User Guide (UG658)",
        "url": "https://docs.amd.com/v/u/en-US/data2mem",
        "verified_url_fetch": "2027-01-02",
        "fact": "Legacy BRAM init refresh in a fixed .bit via a BMM address map (predecessor to UpdateMEM).",
    },
    {
        "id": "ug901_incr",
        "title": "Incremental Synthesis (UG901, 2025.2)",
        "url": "https://docs.amd.com/r/2025.2-English/ug901-vivado-synthesis/Incremental-Synthesis",
        "verified_url_fetch": "2027-01-02",
        "fact": "Partition-level re-synthesis for small RTL edits; not an updatemem substitute for LUT INIT.",
    },
    {
        "id": "ug901_ooc",
        "title": "UG901 OOC note",
        "url": "https://docs.amd.com/r/2025.2-English/ug901-vivado-synthesis/Incremental-Synthesis",
        "verified_url_fetch": "2027-01-02",
        "fact": "Incremental synthesis is not supported for out-of-context runs (matched OOC macros).",
    },
]


def _vivado_tooling_probe() -> dict[str, Any]:
    vivado = shutil.which("vivado")
    updatemem = shutil.which("updatemem")
    version: str | None = None
    if vivado:
        try:
            proc = subprocess.run(
                [vivado, "-version"],
                capture_output=True,
                text=True,
                timeout=120,
                check=False,
            )
            version = (proc.stdout or proc.stderr or "").strip().split("\n")[0] or None
        except (OSError, subprocess.TimeoutExpired):
            version = None
    available = bool(vivado and updatemem)
    return {
        "vivado_on_path": bool(vivado),
        "updatemem_on_path": bool(updatemem),
        "vivado_version_line": version,
        "available": available,
        "label": "measured_eda" if available else "unverified",
        "note": (
            "Vivado+updatemem on PATH; run fpga/vivado/run_updatemem_baseline.sh for timed reps."
            if available
            else "No Vivado install on PATH on this host (see docs/vivado-host.md)."
        ),
    }


def _row_from_verified(*, family: str, p: int) -> dict[str, Any] | None:
    if not VERIFIED_UPDATE.is_file():
        return None
    doc = json.loads(VERIFIED_UPDATE.read_text())
    for row in doc.get("rows") or []:
        if row.get("family") == family and int(row.get("p") or 0) == p:
            timing = (row.get("steps") or {}).get("incremental_update_timing") or {}
            return {
                "wall_s": timing.get("wall_s"),
                "label": timing.get("label", "measured_wall-clock"),
                "reps": 1,
                "scope": timing.get("note", "verified independent update harness"),
                "receipt": str(VERIFIED_UPDATE.relative_to(ROOT)),
            }
    return None


def _lutram_outer_timing(p: int) -> dict[str, Any] | None:
    if not INCREMENTAL_BENEFIT.is_file():
        return None
    doc = json.loads(INCREMENTAL_BENEFIT.read_text())
    for row in doc.get("rows") or []:
        if row.get("family") != "lutram" or int(row.get("p") or 0) != p:
            continue
        outer = (row.get("incremental_update") or {}).get("outer_wall") or {}
        return {
            "mean_s": outer.get("mean_s"),
            "min_s": outer.get("min_s"),
            "max_s": outer.get("max_s"),
            "n": outer.get("n"),
            "label": outer.get("label", "measured_wall-clock"),
            "receipt": str(INCREMENTAL_BENEFIT.relative_to(ROOT)),
            "note": "Outer harness timer in fresh processes; equal-arm campaign (ADR-146).",
        }
    return None


def build_capability_rows() -> list[dict[str, Any]]:
    """Doc-sourced mechanism capabilities (not timed)."""
    return [
        {
            "mechanism": "AMD UpdateMEM",
            "cite_keys": ["amdupdatemem", "amdug898updatemem"],
            "doc_scope": "Block RAM initialization in an existing .bit",
            "needs_mmi": True,
            "needs_prior_impl_bit": True,
            "lut_init": "no (not in UG898/UG1580 scope)",
            "lutram_init": "no",
            "distributed_ram": "no",
            "label": "doc_sourced",
        },
        {
            "mechanism": "Xilinx Data2Mem (legacy)",
            "cite_keys": ["xilinxdata2mem"],
            "doc_scope": "Block RAM init via BMM map into fixed .bit",
            "needs_mmi": False,
            "needs_bmm": True,
            "needs_prior_impl_bit": True,
            "lut_init": "no",
            "lutram_init": "no",
            "distributed_ram": "no",
            "label": "doc_sourced",
        },
        {
            "mechanism": "Vivado incremental synthesis",
            "cite_keys": ["vivadoincremental"],
            "doc_scope": "Re-synthesize changed RTL partitions; can affect LUT INIT via RTL",
            "needs_mmi": False,
            "needs_prior_impl_bit": True,
            "ooc_supported": False,
            "lut_init": "yes (via RTL re-synth, not updatemem)",
            "lutram_init": "partition-dependent",
            "distributed_ram": "unverified",
            "label": "doc_sourced",
        },
        {
            "mechanism": "openXC7 FASM init patch (this work)",
            "cite_keys": ["yosysnextpnr2019"],
            "doc_scope": "Post-route FASM INIT/RAMB fields at fixed sites; template map not vendor MMI",
            "needs_mmi": False,
            "needs_prior_impl_bit": False,
            "needs_routed_parent": True,
            "lut_init": "yes (LUTRAM/INIT families)",
            "lutram_init": "yes",
            "distributed_ram": "yes (LUTRAM/DISTROM)",
            "bram": "yes",
            "label": "measured_eda",
        },
    ]


def build_measured_comparison() -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    for family, p in (("bram", 8), ("bram", 64), ("lutram", 8), ("lutram", 64)):
        entry: dict[str, Any] = {"family": family, "p": p, "updatemem": {"label": "not_measured"}}
        entry["vivado_incremental_lutram"] = {"label": "not_measured"}
        tooling = _vivado_tooling_probe()
        if not tooling["available"]:
            entry["updatemem"]["reason"] = tooling["note"]
            entry["vivado_incremental_lutram"]["reason"] = tooling["note"]
        if family == "lutram":
            outer = _lutram_outer_timing(p)
            entry["openxc7_fasm_path"] = outer or {"label": "unverified"}
        else:
            entry["openxc7_fasm_path"] = _row_from_verified(family=family, p=p) or {"label": "unverified"}
        rows.append(entry)
    return rows


def build_document() -> dict[str, Any]:
    now = datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")
    tooling = _vivado_tooling_probe()
    return {
        "schema": "vendor_updatemem_baseline_v1",
        "recorded_at_utc": now,
        "design_context": {
            "image": "B2Q",
            "seed": 7,
            "device": "xc7a200tsbg484",
            "template_parent": "bound_wp02_0a5d430 @ 0a5d4304530de95c5bf3864ae9bb1c7e67f97eea",
            "note": "Fair baseline for EXT2: vendor BRAM bit-merge vs open FASM patch on matched P-storage OOC.",
        },
        "doc_references": DOC_REFERENCES,
        "capability_rows": build_capability_rows(),
        "vivado_tooling": tooling,
        "updatemem_timed": {
            "label": "not_measured",
            "reps_requested": 5,
            "designs": ["T16_OP_bram_P8", "T16_OP_bram_P64"],
            "procedure": "fpga/vivado/run_updatemem_baseline.sh",
            "reason": None if tooling["available"] else tooling["note"],
        },
        "vivado_incremental_lutram_timed": {
            "label": "not_measured",
            "reps_requested": 5,
            "design": "T16_OP_lutram_P8 (incremental synth checkpoint flow)",
            "procedure": "unverified (WP11 Vivado branch; cross-check manifests in fpga/vivado/)",
            "reason": tooling["note"],
        },
        "measured_comparisons": build_measured_comparison(),
    }


def _fmt_time(cell: dict[str, Any] | None) -> str:
    if not cell:
        return "---"
    lab = cell.get("label", "")
    if lab == "not_measured":
        return "n.m."
    if lab == "unverified":
        return "unver."
    if "mean_s" in cell and cell["mean_s"] is not None:
        n = cell.get("n")
        suffix = f" (n={n})" if n else ""
        return f"{cell['mean_s']:.3f}{suffix}"
    if cell.get("wall_s") is not None:
        return f"{cell['wall_s']:.3f}"
    return "---"


def _p8_p64_times(
    comparisons: list[dict[str, Any]], family: str, field: str
) -> tuple[str, str]:
    by_p = {
        int(r["p"]): r.get(field) or {}
        for r in comparisons
        if r.get("family") == family
    }
    return _fmt_time(by_p.get(8)), _fmt_time(by_p.get(64))


def write_table_tex(doc: dict[str, Any], path: Path) -> None:
    cmp_rows = doc.get("measured_comparisons") or []
    upd8, upd64 = _p8_p64_times(cmp_rows, "bram", "updatemem")
    br8, br64 = _p8_p64_times(cmp_rows, "bram", "openxc7_fasm_path")
    lut8, lut64 = _p8_p64_times(cmp_rows, "lutram", "openxc7_fasm_path")
    v8, v64 = _p8_p64_times(cmp_rows, "lutram", "vivado_incremental_lutram")

    lines = [
        "% auto-generated from vendor_updatemem_baseline.json",
        r"\begin{tabular}{@{}l l r r l@{}}",
        r"\toprule",
        r"Baseline & Scope (doc) & $P{=}8$ (s) & $P{=}64$ (s) & Time label \\",
        r"\midrule",
        f"AMD UpdateMEM & BRAM + MMI & {upd8} & {upd64} & not\\_measured \\\\",
        f"openXC7 FASM (BRAM) & RAMB INIT @ template & {br8} & {br64} & measured\\_wall-clock \\\\",
        f"openXC7 FASM (LUTRAM) & outer harness & {lut8} & {lut64} & measured\\_wall-clock \\\\",
        f"Vivado incr.\\ synth & LUTRAM RTL (OOC n/a) & {v8} & {v64} & not\\_measured \\\\",
        r"\bottomrule",
        r"\end{tabular}",
        r"{\footnotesize LUTRAM openXC7: mean outer timer, $n{=}3$ reps (ADR-146). BRAM openXC7: "
        r"single-rep verified-update harness. UpdateMEM not run: no Vivado on cloud VM.}",
    ]
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines) + "\n")


def write_doc_md(doc: dict[str, Any], path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tooling = doc.get("vivado_tooling") or {}
    lines = [
        "# Vendor UpdateMEM vs openXC7 FASM-path baseline",
        "",
        f"Generated: `{doc.get('recorded_at_utc')}`",
        "",
        "## Tooling on this host",
        "",
        f"- Vivado on PATH: **{tooling.get('vivado_on_path')}**",
        f"- updatemem on PATH: **{tooling.get('updatemem_on_path')}**",
        f"- Label: `{tooling.get('label')}`",
        f"- Note: {tooling.get('note')}",
        "",
        "## Doc references (URL verified 2027-01-02)",
        "",
    ]
    for ref in doc.get("doc_references") or []:
        lines.append(f"- [{ref['id']}]({ref['url']}): {ref['fact']}")
    lines.extend(["", "## Measured openXC7 timings (committed receipts)", ""])
    lines.append("| family | P | openXC7 FASM path | label | receipt |")
    lines.append("|--------|--:|-------------------|-------|---------|")
    for row in doc.get("measured_comparisons") or []:
        oxc = row.get("openxc7_fasm_path") or {}
        val = oxc.get("mean_s") if oxc.get("mean_s") is not None else oxc.get("wall_s")
        lines.append(
            f"| {row.get('family')} | {row.get('p')} | {val} | {oxc.get('label')} | "
            f"{oxc.get('receipt', '')} |"
        )
    lines.extend(
        [
            "",
            "## Not measured",
            "",
            f"- **updatemem** (5 reps, outer wall-clock): {doc.get('updatemem_timed', {}).get('reason')}",
            f"- **Vivado incremental LUTRAM**: {doc.get('vivado_incremental_lutram_timed', {}).get('reason')}",
            "",
            "Procedure when Vivado is available: `bash fpga/vivado/run_updatemem_baseline.sh`.",
        ]
    )
    path.write_text("\n".join(lines) + "\n")


def write_bundle(
    *,
    out_tex: Path = DEFAULT_TEX,
    committed_json: Path = COMMITTED_JSON,
    doc_md: Path = DOC_MD,
) -> dict[str, str]:
    doc = build_document()
    committed_json.parent.mkdir(parents=True, exist_ok=True)
    committed_json.write_text(json.dumps(doc, indent=2) + "\n")
    write_table_tex(doc, out_tex)
    write_doc_md(doc, doc_md)
    return {
        "vendor_updatemem_baseline_json": str(committed_json.resolve()),
        "table_vendor_updatemem_baseline_tex": str(out_tex.resolve()),
        "vendor_updatemem_baseline_md": str(doc_md.resolve()),
    }


def main() -> None:
    paths = write_bundle()
    print(json.dumps(paths, indent=2))


if __name__ == "__main__":
    main()