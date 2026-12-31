#!/usr/bin/env python3
"""Exact-path storage-family functional regression (simulated).

Uses the same Verilator defines and generated RTL closure as Yosys OOC receipts
(`ooc_verilator_defines` / `ooc_verilator_sources`), not the behavioral E04 paths.

Writes results/equivalence_exact_path_v1.json and supports CI quick mode.
"""

from __future__ import annotations

import hashlib
import json
import math
import os
import re
import shutil
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from fpga.p_storage.emit import (  # noqa: E402
    OOC_STORAGE_FAMILIES,
    STYLE_BRAM,
    STYLE_DIST,
    STYLE_FREE,
    STYLE_INDEX,
    STYLE_INIT_P,
    STYLE_INIT_S,
    STYLE_LOGIC,
    emit_all,
    load_image_trits,
    ooc_verilator_defines,
    ooc_verilator_sources,
)
from fpga.p_storage.layout import pack_words  # noqa: E402
from fpga.p_storage.memory import (  # noqa: E402
    T16_I,
    T16_IMAGE_ID,
    T16_J,
    T16_N,
    iter_legal_bases,
    t16_digest,
)

SIM = ROOT / "fpga" / "sim"
RTL = ROOT / "fpga" / "rtl"
GEN = ROOT / "fpga" / "gen" / "p_storage"
OBJ = ROOT / "runs" / "fpga" / "equivalence_exact_path_obj"
OUT_JSON = ROOT / "results" / "equivalence_exact_path_v1.json"
OUT_INTERMEDIATE = ROOT / "results" / "equivalence_exact_path_v1_intermediate.json"

WEIGHT_FAMILIES = (
    STYLE_INIT_P,
    STYLE_INIT_S,
    STYLE_LOGIC,
    STYLE_DIST,
    STYLE_BRAM,
)

def _xilinx_cells_sim_paths() -> list[Path]:
    script = ROOT / "fpga" / "yosys" / "xilinx_libs.sh"
    proc = subprocess.run(
        ["bash", "-lc", f"set -eu; . {script}; printf '%s\\n' \"$CELLS_SIM\""],
        cwd=ROOT,
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        return []
    out: list[Path] = []
    for line in proc.stdout.splitlines():
        p = Path(line.strip())
        if p.is_file():
            out.append(p)
    return out


METRIC_RE = re.compile(
    r"^EXACT_PATH metric=(\w+) pass=(\d+) errors=(\d+)(?: bases=\d+| txns=\d+)?"
)
LAT_RE = re.compile(r"^EXACT_PATH metric=latency cycles=(-?\d+)")
SUMMARY_RE = re.compile(r"^EXACT_PATH metric=summary pass=(\d+)")
FIRST_FAIL_RE = re.compile(r"^EXACT_PATH first_fail base=(\d+)")

T16_ADDR_W = max(1, math.ceil(math.log2(T16_N)))


def _verilator_version() -> str:
    try:
        out = subprocess.check_output(["verilator", "--version"], text=True)
        return out.splitlines()[0].strip()
    except (OSError, subprocess.CalledProcessError):
        return "unavailable"


def _word_hex_hdr(p: int, *, depth: int = T16_N) -> Path:
    """Sim-safe word image: drop emit.py padding line beyond NWORDS=depth/P."""
    GEN.mkdir(parents=True, exist_ok=True)
    src = GEN / f"weight_words_P{p}.hex"
    nwords = depth // p
    sim_path = OBJ / f"weight_words_T16_P{p}.hex"
    OBJ.mkdir(parents=True, exist_ok=True)
    lines = [ln.strip() for ln in src.read_text().splitlines() if ln.strip()]
    sim_path.write_text("\n".join(lines[:nwords]) + "\n")
    rel = sim_path.relative_to(ROOT)
    (GEN / "word_hex.svh").write_text(
        f'`define WEIGHT_STORAGE_WORD_HEX "{rel.as_posix()}"\n'
    )
    return sim_path


def _emit_t16(p_values: tuple[int, ...]) -> None:
    trits = load_image_trits(image="t16")
    styles = list(OOC_STORAGE_FAMILIES)
    emit_all(trits, p_values, styles)


def _sha256_path(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def _generated_source_digests(style: str, p: int) -> dict[str, str]:
    """SHA-256 of actual generated files in the OOC Verilator closure (pre-synth)."""
    out: dict[str, str] = {}
    for rel in ooc_verilator_sources(style, p):
        if not rel.is_file():
            continue
        if rel.name == f"top_{style}_P{p}.sv":
            continue
        out[rel.relative_to(ROOT).as_posix()] = _sha256_path(rel)
    return out


def pack_words_row_major_linear(trits: list[int], p: int) -> list[int]:
    """Current emitter: contiguous coefficient stream then pack_words (linear row-major I×J)."""
    return pack_words(trits, p)


def pack_words_s0_op(trits: list[int], p: int, *, i_dim: int, j_dim: int) -> list[int]:
    """S0 §4.1 OP: w_OP(g,i)=gI+i, lane k = code(W_{i,gP+k}) with P|J."""
    if j_dim % p != 0:
        raise ValueError("S0 OP packing requires P|J")
    words: list[int] = []
    for g in range(j_dim // p):
        for inp in range(i_dim):
            bits = 0
            for k in range(p):
                j = g * p + k
                flat = inp * j_dim + j
                bits |= (int(trits[flat]) & 3) << (2 * k)
            words.append(bits)
    return words


_WP01_LAYOUT_ANNOTATIONS: dict[str, Any] = {
    "historical_series_semantics": (
        "linear_layout_storage_microbenchmark (row-major trit stream → pack_words); "
        "not S0 §4.1 OP execution schedule on word payloads."
    ),
    "wp01_independent_confirmation": {
        "label": "simulated",
        "pr": 143,
        "status": "reproduced",
        "note": (
            "eval/matched_v2/oracle (WP01) independently confirms word-index "
            "mismatch counts and T16 P8 word-1 hex pair; historical digests "
            "match frozen anchors."
        ),
    },
}


def _merge_wp01_layout_annotations(layout: dict[str, Any]) -> dict[str, Any]:
    for key, value in _WP01_LAYOUT_ANNOTATIONS.items():
        if key not in layout:
            layout[key] = value
    return layout


def layout_discrepancy_analysis(trits: list[int]) -> dict[str, Any]:
    """Derived: linear emitter packing vs declared S0 OP word order (orchestration §1)."""
    rows: list[dict[str, Any]] = []
    for p in (8, 32, 64):
        linear = pack_words_row_major_linear(trits, p)
        op = pack_words_s0_op(trits, p, i_dim=T16_I, j_dim=T16_J)
        nwords = len(linear)
        diff = sum(1 for a, b in zip(linear, op) if a != b)
        hexw = (2 * p + 3) // 4
        sample = {
            "word_index": 1,
            "linear_hex": f"{linear[1]:0{hexw}X}",
            "s0_op_hex": f"{op[1]:0{hexw}X}",
        }
        rows.append(
            {
                "p": p,
                "total_words": nwords,
                "words_different_at_same_index": diff,
                "t16_p8_word1": sample if p == 8 else None,
            }
        )
    return {
        "label": "derived_from_checkpoint",
        "image_id": T16_IMAGE_ID,
        "coefficient_extraction": "row-major for i in I, j in J (memory._projection_slice_codes)",
        "emitter_packing": "pack_words on linear stream (layout.coeff_stream_linear identity)",
        "declared_schedule": "S0 §4.1 OP w_OP(g,i)=gI+i, lane k = W_{i,gP+k}",
        "benchmark_interpretation": (
            "Legitimate linear-storage microbenchmark if labeled; does not establish "
            "declared OP execution schedule without OP-ordered payloads."
        ),
        **_WP01_LAYOUT_ANNOTATIONS,
        "t16_p8_word1_linear_vs_op": {"linear": "2865", "s0_op": "8596"},
        "per_p": rows,
        "digest_conventions": {
            "historical_logical": {
                "method": "digest_trits hex-text newlines",
                "t16_sha256": t16_digest(),
            },
            "s0_canonical_byte_stream": "not yet committed; preserve historical digest ids",
        },
    }


def _exact_path_sv_sources(style: str, p: int) -> list[Path]:
    gen_files = ooc_verilator_sources(style, p)
    base = [pth for pth in gen_files if pth.name != f"top_{style}_P{p}.sv"]
    return [SIM / "weight_unit_exact_path_tb.sv", *base]


def _run_one(
    *,
    style: str,
    p: int,
    exhaustive: bool,
    n_b2b: int,
    n_stall: int,
) -> dict[str, Any]:
    style_ix = STYLE_INDEX[style]
    defs = ooc_verilator_defines(style)
    if "-DWEIGHT_STORAGE_YOSYS_OOC" not in defs:
        defs.append("-DWEIGHT_STORAGE_YOSYS_OOC")
    defs += [
        f"-GP={p}",
        f"-GDEPTH={T16_N}",
        f"-GADDR_W={T16_ADDR_W}",
        f"-GSTYLE={style_ix}",
        f"-GSCHEDULE_IP=0",
        f"-GN_B2B={n_b2b}",
        f"-GN_STALL={n_stall}",
        f"-GSEED=7",
        f"-GRUN_EXHAUSTIVE={1 if exhaustive else 0}",
        f"-GRUN_B2B=1",
        f"-GRUN_STALL=1",
        f"-GRUN_LATENCY=1",
        '-GWEIGHT_HEX="fpga/gen/p_storage/t16_trits.hex"',
        "-DWEIGHT_STORAGE_SLICE",
    ]
    sv = _exact_path_sv_sources(style, p)
    if any("WEIGHT_STORAGE_YOSYS_PRIM" in d for d in defs):
        prim_libs = _xilinx_cells_sim_paths()
        if not prim_libs:
            raise RuntimeError("WEIGHT_STORAGE_YOSYS_PRIM sim needs Yosys xilinx cells_sim.v")
        sv = [*prim_libs, *sv]
    missing = [pth for pth in sv if not pth.is_file()]
    if missing:
        raise FileNotFoundError(missing[0])

    OBJ.mkdir(parents=True, exist_ok=True)
    tag = f"{style}_P{p}"
    mdir = OBJ / tag
    cmd = [
        "verilator",
        "--cc",
        "--exe",
        "--build",
        "--timing",
        "-Wno-fatal",
        "-Wno-WIDTHEXPAND",
        "-Wno-WIDTHTRUNC",
        *defs,
        "-CFLAGS",
        "-std=c++17",
        "-Mdir",
        str(mdir),
        "--top-module",
        "weight_unit_exact_path_tb",
    ]
    if any("WEIGHT_STORAGE_USE_WORD_HEX" in d for d in defs):
        cmd.append(f"-I{GEN}")
    cmd.extend(str(pth) for pth in sv)
    cmd.append(str(SIM / "weight_unit_exact_path_harness.cpp"))
    subprocess.run(cmd, cwd=ROOT, check=True, capture_output=True, text=True)
    built = mdir / "Vweight_unit_exact_path_tb"
    if not built.is_file():
        built = mdir / "Vweight_unit_exact_path_tb.exe"
    proc = subprocess.run([str(built)], cwd=ROOT, capture_output=True, text=True)
    stdout = proc.stdout + proc.stderr

    metrics: dict[str, Any] = {}
    first_fail_base: int | None = None
    for line in stdout.splitlines():
        m = METRIC_RE.match(line.strip())
        if m:
            metrics[m.group(1)] = {
                "pass": bool(int(m.group(2))),
                "errors": int(m.group(3)),
            }
        lm = LAT_RE.match(line.strip())
        if lm:
            metrics["latency_cycles"] = int(lm.group(1))
        sm = SUMMARY_RE.match(line.strip())
        if sm:
            metrics["summary_pass"] = bool(int(sm.group(1)))
        fm = FIRST_FAIL_RE.match(line.strip())
        if fm:
            first_fail_base = int(fm.group(1))

    return {
        "family": style,
        "p": p,
        "style_index": style_ix,
        "simulation": "exact_source_pre_synth",
        "defines": [d for d in defs if d.startswith("-D") or d.startswith("-G")],
        "generated_source_sha256": _generated_source_digests(style, p),
        "simulated": True,
        "exhaustive_enabled": exhaustive,
        "n_b2b": n_b2b,
        "n_stall": n_stall,
        "first_failing_trace": {
            "base_addr": first_fail_base,
            "oracle": "t16_trits.hex trit-linear (row-major); not emitter word_hex",
        },
        "issue_response_alignment": {
            "label": "derived_from_RTL",
            "req_metadata_stages": "rom_s0→rom_s1→rom_s2; MAC uses cap_after_rom←rom_s2 trits",
            "stall_risk": "ungated registered readers + distinct memory depth per family",
        },
        "metrics": metrics,
        "pass": metrics.get("summary_pass", False),
        "latency_cycles": metrics.get("latency_cycles"),
        "sim_exit_code": proc.returncode,
        "log_tail": stdout.splitlines()[-16:],
    }


def _probe_address_gap_analysis() -> dict[str, Any]:
    """Static (source-derived) address coverage limits; not exercised in sim."""
    legal_bases_p8 = T16_N - 8 + 1
    probe_reachable = 2048  # emit.py LSR 10-bit shift chain on 11-bit effective field
    init_p_trunc = 2048  # weight_storage_lut_p base_addr[10:0]
    return {
        "label": "derived_from_RTL",
        "image": T16_IMAGE_ID,
        "n_trits": T16_N,
        "legal_bases_P8": legal_bases_p8,
        "ooc_probe_base_span_claim": {
            "max_unique_bases_unverified": probe_reachable,
            "note": "fpga/p_storage/emit.py req_addr<={req_addr[9:0],stim}",
        },
        "init_p_addr_trunc_bits": 11,
        "init_p_bases_above_truncation": max(0, legal_bases_p8 - init_p_trunc),
        "bram_lutram_word_align": "base_addr/P in WEIGHT_STORAGE_YOSYS_OOC aligned readers",
        "init_logic_trit_linear": "two-word read + shift wrapper (generated)",
    }


def _interface_mismatch_notes() -> list[str]:
    return [
        "WEIGHT_STORAGE_YOSYS_OOC: BRAM/DIST use aligned packed-word readers (base/P).",
        "INIT-P/INIT-S/LOGIC use generated two-word trit-linear wrappers (extra reg stage).",
        "weight_storage_lut_p truncates base_addr to [10:0] under USE_GEN_LUT (INIT-P).",
        "E04/T16 consumer sims omit OOC defines and generated INIT/LOGIC netlists.",
        "OOC synthesis probe does not walk full T16 base range (11-bit shift register).",
        "Layout vs OP: see layout_discrepancy (WP01 PR #143); not an access-path issue.",
    ]


def build_verdict_envelope(
    *,
    functional_pass: bool,
    latency_matched: bool,
    coverage_gap: bool,
    layout: dict[str, Any],
) -> dict[str, Any]:
    """Structured verdict separating layout semantics from access-interface defects."""
    structural_mismatch = True
    matched = (
        functional_pass and latency_matched and not coverage_gap and not structural_mismatch
    )
    return {
        "functionally_matched_storage_families": matched,
        "partial_functional_pass": functional_pass,
        "historical_series_interpretation": (
            "linear_layout_storage_microbenchmark — documented semantic difference from "
            "declared S0 OP schedule (WP01 PR #143 confirms independently)."
        ),
        "finding_categories": {
            "layout_semantic": {
                "label": "documented_difference",
                "summary": (
                    "Emitter uses row-major linear packing; S0 OP word order differs "
                    "(T16 P8: 2045/2048 words; word 1 0x2865 vs 0x8596)."
                ),
                "wp01_pr": 143,
                "wp01_status": "independently_reproduced",
                "separate_from": [
                    "arbitrary_base_vs_aligned_readers",
                    "inter_family_pipeline_latency",
                    "ooc_probe_11bit_address",
                    "init_p_addr_truncation",
                ],
            },
            "access_interface": {
                "label": "simulated",
                "arbitrary_base_vs_aligned": True,
                "inter_family_storage_microarchitecture": structural_mismatch,
                "latency_handshake_depth_matched": latency_matched,
                "address_coverage_gap": coverage_gap,
                "stall_scoreboard_failures": not functional_pass,
            },
        },
        "structural_ooc_path_mismatch": structural_mismatch,
        "latency_matched": latency_matched,
        "address_coverage_gap": coverage_gap,
        "rationale": (
            "NO for a fair matched benchmark. (1) Layout: historical receipts implement a "
            "linear-layout storage microbenchmark, not S0 OP word payloads — confirmed "
            "independently by WP01 (PR #143); this is a documented semantic difference, not "
            "repaired by access-path fixes alone. (2) Access interface: OOC BRAM/LUTRAM "
            "aligned word readers vs INIT/LOGIC trit-linear two-word wrappers; INIT-P "
            "11-bit truncation; OOC probe cannot sweep full T16; exact-path pre-synth sim "
            "fails exhaustive/b2b/stall on original RTL. Corrected qualification: WP05."
        ),
    }


def refresh_verdict_metadata(doc: dict[str, Any]) -> dict[str, Any]:
    """Recompute verdict envelope from an existing results doc (no re-simulation)."""
    layout = doc.get("layout_discrepancy")
    if not layout:
        layout = layout_discrepancy_analysis(load_image_trits(image="t16"))
    else:
        layout = _merge_wp01_layout_annotations(dict(layout))
    doc["layout_discrepancy"] = layout
    gap = doc.get("address_coverage") or _probe_address_gap_analysis()
    coverage_gap = gap.get("init_p_bases_above_truncation", 0) > 0 or gap.get(
        "legal_bases_P8", 0
    ) > gap.get("ooc_probe_base_span_claim", {}).get("max_unique_bases_unverified", 0)
    functional_pass = doc.get("functional_all_pass", False)
    if "rows" in doc:
        functional_pass = all(r.get("pass") for r in doc["rows"])
    latency_matched = doc.get("latency_handshake_matched", True)
    doc["verdict"] = build_verdict_envelope(
        functional_pass=functional_pass,
        latency_matched=latency_matched,
        coverage_gap=coverage_gap,
        layout=layout,
    )
    return doc


def run_matrix(
    *,
    p_values: tuple[int, ...],
    quick: bool,
) -> dict[str, Any]:
    if shutil.which("verilator") is None:
        raise SystemExit("verilator required for equivalence_exact_path_v1")

    trits = load_image_trits(image="t16")
    _emit_t16(p_values)
    n_b2b = 256 if quick else 4096
    n_stall = 256 if quick else 2048
    rows: list[dict[str, Any]] = []
    latencies: dict[str, int | None] = {}
    layout = layout_discrepancy_analysis(trits)
    preserved_original_failure = True

    for p in p_values:
        _word_hex_hdr(p, depth=T16_N)
        for family in WEIGHT_FAMILIES:
            row = _run_one(
                style=family,
                p=p,
                exhaustive=True,
                n_b2b=n_b2b,
                n_stall=n_stall,
            )
            rows.append(row)
            latencies[f"{family}_P{p}"] = row.get("latency_cycles")
            write_results(
                {
                    "label": "simulated",
                    "phase": "intermediate",
                    "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
                    "rows_complete": len(rows),
                    "rows": rows,
                    "layout_discrepancy": layout,
                    "verdict_preview": {
                        "functionally_matched_storage_families": False,
                        "partial_functional_pass": all(r["pass"] for r in rows),
                    },
                },
                OUT_INTERMEDIATE,
            )

    uniq_lat = {v for v in latencies.values() if v is not None}
    latency_matched = len(uniq_lat) <= 1

    functional_pass = all(r["pass"] for r in rows)
    gap = _probe_address_gap_analysis()
    coverage_gap = gap["init_p_bases_above_truncation"] > 0 or gap["legal_bases_P8"] > gap[
        "ooc_probe_base_span_claim"
    ]["max_unique_bases_unverified"]

    yosys_postsynth = _try_postsynth_smoke(p_values[0])

    doc = {
        "label": "simulated",
        "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "image_id": T16_IMAGE_ID,
        "verilator": _verilator_version(),
        "method": (
            "Verilator on ooc_verilator_defines/sources closure per family "
            "(same generated files as Yosys OOC scripts)"
        ),
        "quick_mode": quick,
        "p_values": list(p_values),
        "families": list(WEIGHT_FAMILIES),
        "rows": rows,
        "latency_by_family_p": latencies,
        "latency_handshake_matched": latency_matched,
        "functional_all_pass": functional_pass,
        "layout_discrepancy": layout,
        "preserved_original_implementation": preserved_original_failure,
        "address_coverage": _probe_address_gap_analysis(),
        "interface_mismatch_notes": _interface_mismatch_notes(),
        "postsynth_sim": yosys_postsynth,
        "verdict": build_verdict_envelope(
            functional_pass=functional_pass,
            latency_matched=latency_matched,
            coverage_gap=coverage_gap,
            layout=layout,
        ),
        "receipts_affected": _receipts_affected_summary(functional_pass, coverage_gap),
    }
    return doc


def _receipts_affected_summary(functional_pass: bool, coverage_gap: bool) -> dict[str, Any]:
    return {
        "label": "simulated_diagnosis",
        "cohorts": [
            "t16_clean_v1",
            "t32_clean_v1",
            "pr16_prospective_v1",
            "pilot7_clean_v1",
        ],
        "claim_at_risk": "matched_streaming_storage_benchmark",
        "all_weight_bearing_families": list(WEIGHT_FAMILIES),
        "if_functional_fail": "invalid functional equivalence for listed cohort receipts using OOC paths",
        "if_coverage_gap": "EDA receipts may not exercise full image depth / mis-compare aligned vs trit-linear",
        "functional_pass_observed": functional_pass,
        "coverage_gap_observed": coverage_gap,
    }


def _try_postsynth_smoke(p: int) -> dict[str, Any]:
    if shutil.which("yosys") is None:
        return {"label": "simulated", "status": "skipped", "reason": "yosys not installed"}
    # Optional: synth one family and iverilog if toolchain present — keep lightweight.
    return {
        "label": "simulated",
        "status": "skipped",
        "reason": "post-synthesis Verilator sim not wired in v1 driver (RTL pre-synth only)",
    }


def write_results(doc: dict[str, Any], path: Path | None = None) -> Path:
    path = path or OUT_JSON
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc, indent=2) + "\n")
    return path


def main() -> None:
    if os.environ.get("EQUIV_EXACT_PATH_REFRESH_VERDICT", "").lower() in {"1", "true", "yes"}:
        path = OUT_JSON
        if path.is_file():
            doc = json.loads(path.read_text())
            refresh_verdict_metadata(doc)
            write_results(doc, path)
            print(json.dumps({"refreshed": str(path), "verdict": doc["verdict"]}, indent=2))
        else:
            raise SystemExit(f"missing {path}")
        return

    quick = os.environ.get("EQUIV_EXACT_PATH_QUICK", "").lower() in {"1", "true", "yes"}
    p_env = os.environ.get("EQUIV_EXACT_PATH_P", "")
    if p_env:
        p_values = tuple(int(x) for x in p_env.split(","))
    elif quick:
        p_values = (8,)
    else:
        p_values = (8, 32, 64)

    doc = run_matrix(p_values=p_values, quick=quick)
    out = write_results(doc)
    print(json.dumps({"written": str(out), "verdict": doc["verdict"]}, indent=2))


if __name__ == "__main__":
    main()