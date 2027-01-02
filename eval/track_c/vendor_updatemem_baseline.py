#!/usr/bin/env python3
"""Reviewer-facing UpdateMEM / Data2Mem vs openXC7 FASM-path baseline (Track C EXT2).

Doc-sourced AMD capability facts plus measured openXC7 timings from committed reuse
receipts. Vivado updatemem timings are recorded only when tooling is present on PATH.
"""

from __future__ import annotations

import json
import shutil
import statistics
import subprocess
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]

INCREMENTAL_BENEFIT = ROOT / "results/matched_v2/reuse/committed/incremental_benefit_measure.json"
INCREMENTAL_BENEFIT_SCHEMA = "matched_v2_incremental_benefit_v3"

COMMITTED_JSON = ROOT / "results/matched_v2/reuse/committed/vendor_updatemem_baseline.json"
DOC_MD = ROOT / "docs/matched_v2/vendor_updatemem_baseline.md"
DEFAULT_TEX = ROOT / "paper/track_c/generated/table_vendor_updatemem_baseline.tex"

OPENXC7_FAMILIES = ("lutram", "bram", "init_s", "init_p")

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


def _load_incremental_benefit_v3() -> dict[str, Any]:
    if not INCREMENTAL_BENEFIT.is_file():
        raise FileNotFoundError(INCREMENTAL_BENEFIT)
    doc = json.loads(INCREMENTAL_BENEFIT.read_text())
    schema = doc.get("schema", "")
    if schema != INCREMENTAL_BENEFIT_SCHEMA:
        raise ValueError(
            f"Expected {INCREMENTAL_BENEFIT_SCHEMA} in {INCREMENTAL_BENEFIT.name}, got {schema!r}"
        )
    return doc


def _v3_outer_timing(
    *,
    family: str,
    p: int,
    require_fasm_path: bool = True,
) -> dict[str, Any] | None:
    doc = _load_incremental_benefit_v3()
    for row in doc.get("rows") or []:
        if row.get("family") != family or int(row.get("p") or 0) != p:
            continue
        is_json = bool(row.get("use_routed_json_decode"))
        if require_fasm_path and is_json:
            continue
        if not require_fasm_path and not is_json:
            continue
        outer = (row.get("incremental_update") or {}).get("outer_wall") or {}
        samples = outer.get("samples_s") or []
        median_s = outer.get("median_s")
        if median_s is None and samples:
            median_s = float(statistics.median(samples))
        n = outer.get("n")
        if n is None and samples:
            n = len(samples)
        scope = (
            "Fair Task C v3 subprocess harness: fresh Python per rep; outer wall on "
            "encode+patch+decode+verify (ADR-155)."
        )
        if is_json:
            scope += " Parent FASM unchanged; routed.json decode-only JSON update."
        return {
            "median_s": median_s,
            "mean_s": outer.get("mean_s"),
            "min_s": outer.get("min_s"),
            "max_s": outer.get("max_s"),
            "n": n,
            "label": outer.get("label", "measured_wall-clock"),
            "receipt": str(INCREMENTAL_BENEFIT.relative_to(ROOT)),
            "receipt_schema": INCREMENTAL_BENEFIT_SCHEMA,
            "scope": scope,
            "use_routed_json_decode": is_json,
        }
    return None


def _v3_outer_timing_or_raise(*, family: str, p: int) -> dict[str, Any]:
    got = _v3_outer_timing(family=family, p=p, require_fasm_path=True)
    if got is None:
        raise KeyError(f"no v3 FASM-path row for family={family} P={p}")
    return got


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
    tooling = _vivado_tooling_probe()
    for family in OPENXC7_FAMILIES:
        for p in (8, 64):
            fasm_path = _v3_outer_timing(family=family, p=p, require_fasm_path=True)
            entry: dict[str, Any] = {
                "family": family,
                "p": p,
                "updatemem": {"label": "not_measured"},
                "vivado_incremental_lutram": {"label": "not_measured"},
                "openxc7_fasm_path": fasm_path or {"label": "not_measured"},
            }
            json_path = _v3_outer_timing(family=family, p=p, require_fasm_path=False)
            if json_path:
                entry["openxc7_routed_json_decode"] = json_path
            if not tooling["available"]:
                entry["updatemem"]["reason"] = tooling["note"]
                entry["vivado_incremental_lutram"]["reason"] = tooling["note"]
            rows.append(entry)
    return rows


def build_document() -> dict[str, Any]:
    now = datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")
    tooling = _vivado_tooling_probe()
    v3 = _load_incremental_benefit_v3()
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
        "openxc7_timing_source": {
            "receipt": str(INCREMENTAL_BENEFIT.relative_to(ROOT)),
            "schema": INCREMENTAL_BENEFIT_SCHEMA,
            "recorded_at_utc": v3.get("recorded_at_utc"),
            "statistic": "median_s",
            "reps_per_cell": 5,
            "adr": "ADR-155",
            "supersedes": (
                "Single-rep verified_independent_update.json incremental_update_timing "
                "(unequal-arm harness; not used in this table)."
            ),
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
        return "n.m."
    lab = cell.get("label", "")
    if lab == "not_measured":
        return "n.m."
    if lab == "unverified":
        return "unver."
    if cell.get("median_s") is not None:
        n = cell.get("n")
        suffix = f" (n={n})" if n else ""
        return f"{cell['median_s']:.3f}{suffix}"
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


def _family_label(family: str) -> str:
    return {
        "lutram": "LUTRAM",
        "bram": "BRAM",
        "init_s": "INIT-S",
        "init_p": "INIT-P",
    }.get(family, family)


def write_table_tex(doc: dict[str, Any], path: Path) -> None:
    cmp_rows = doc.get("measured_comparisons") or []
    upd8, upd64 = _p8_p64_times(cmp_rows, "bram", "updatemem")

    lines = [
        "% generated by eval/track_c/fccm_committed_tables.py",
        r"\begin{tabular}{@{}l l r r l@{}}",
        r"\toprule",
        r"Baseline & Scope (doc) & $P{=}8$ (s) & $P{=}64$ (s) & Time label \\",
        r"\midrule",
        f"AMD UpdateMEM & BRAM + MMI & {upd8} & {upd64} & not\\_measured \\\\",
    ]
    for family in OPENXC7_FAMILIES:
        t8, t64 = _p8_p64_times(cmp_rows, family, "openxc7_fasm_path")
        if t8 != "n.m." or t64 != "n.m.":
            lines.append(
                f"openXC7 FASM ({_family_label(family)}) & Task C v3 outer & {t8} & {t64} & "
                f"measured\\_wall-clock \\\\"
            )
        j8, j64 = _p8_p64_times(cmp_rows, family, "openxc7_routed_json_decode")
        if j8 != "n.m." or j64 != "n.m.":
            lines.append(
                f"openXC7 JSON upd.\\ ({_family_label(family)}) & routed.json decode & {j8} & {j64} & "
                f"measured\\_wall-clock \\\\"
            )
    v8, v64 = _p8_p64_times(cmp_rows, "lutram", "vivado_incremental_lutram")
    lines.extend(
        [
            f"Vivado incr.\\ synth & LUTRAM RTL (OOC n/a) & {v8} & {v64} & not\\_measured \\\\",
            r"\bottomrule",
            r"\end{tabular}",
            r"{\footnotesize openXC7: median outer wall-clock, $n{=}5$ fresh-process reps per "
            r"(\texttt{matched\_v2\_incremental\_benefit\_v3}, ADR-155). "
            r"INIT-S JSON rows: parent FASM unchanged (\texttt{use\_routed\_json\_decode}). "
            r"UpdateMEM not run: no Vivado on cloud VM. Receipt: "
            r"\texttt{vendor\_updatemem\_baseline.json}.}",
        ]
    )
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines) + "\n")


def write_doc_md(doc: dict[str, Any], path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tooling = doc.get("vivado_tooling") or {}
    src = doc.get("openxc7_timing_source") or {}
    lines = [
        "# Vendor UpdateMEM vs openXC7 FASM-path baseline",
        "",
        f"Generated: `{doc.get('recorded_at_utc')}`",
        "",
        "## openXC7 timing source",
        "",
        f"- Receipt: `{src.get('receipt')}` (`{src.get('schema')}`)",
        f"- Statistic: **{src.get('statistic')}**, `{src.get('reps_per_cell')}` reps",
        f"- Recorded: `{src.get('recorded_at_utc')}` ({src.get('adr')})",
        f"- Not used: {src.get('supersedes')}",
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
    lines.extend(["", "## Measured openXC7 timings (v3 fair Task C)", ""])
    lines.append("| family | P | median outer (s) | label | receipt |")
    lines.append("|--------|--:|------------------:|-------|---------|")
    for row in doc.get("measured_comparisons") or []:
        oxc = row.get("openxc7_fasm_path") or {}
        lines.append(
            f"| {row.get('family')} | {row.get('p')} | {oxc.get('median_s')} | {oxc.get('label')} | "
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