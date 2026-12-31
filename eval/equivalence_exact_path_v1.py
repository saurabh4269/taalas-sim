#!/usr/bin/env python3
"""Exact-path storage-family functional regression (simulated).

Uses the same Verilator defines and generated RTL closure as Yosys OOC receipts
(`ooc_verilator_defines` / `ooc_verilator_sources`), not the behavioral E04 paths.

Writes results/equivalence_exact_path_v1.json and supports CI quick mode.
"""

from __future__ import annotations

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
from fpga.p_storage.memory import T16_IMAGE_ID, T16_N, iter_legal_bases  # noqa: E402

SIM = ROOT / "fpga" / "sim"
RTL = ROOT / "fpga" / "rtl"
GEN = ROOT / "fpga" / "gen" / "p_storage"
OBJ = ROOT / "runs" / "fpga" / "equivalence_exact_path_obj"
OUT_JSON = ROOT / "results" / "equivalence_exact_path_v1.json"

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
        f"-GSEED=7",
        f"-GRUN_EXHAUSTIVE={1 if exhaustive else 0}",
        f"-GRUN_B2B=1",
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

    return {
        "family": style,
        "p": p,
        "style_index": style_ix,
        "defines": [d for d in defs if d.startswith("-D") or d.startswith("-G")],
        "source_closure_hashes": "see receipt ooc_verilator_sources",
        "simulated": True,
        "exhaustive_enabled": exhaustive,
        "n_b2b": n_b2b,
        "metrics": metrics,
        "pass": metrics.get("summary_pass", False),
        "latency_cycles": metrics.get("latency_cycles"),
        "sim_exit_code": proc.returncode,
        "log_tail": stdout.splitlines()[-12:],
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
    ]


def run_matrix(
    *,
    p_values: tuple[int, ...],
    quick: bool,
) -> dict[str, Any]:
    if shutil.which("verilator") is None:
        raise SystemExit("verilator required for equivalence_exact_path_v1")

    _emit_t16(p_values)
    n_b2b = 256 if quick else 4096
    rows: list[dict[str, Any]] = []
    latencies: dict[str, int | None] = {}

    for p in p_values:
        _word_hex_hdr(p, depth=T16_N)
        for family in WEIGHT_FAMILIES:
            row = _run_one(
                style=family,
                p=p,
                exhaustive=True,
                n_b2b=n_b2b,
            )
            rows.append(row)
            latencies[f"{family}_P{p}"] = row.get("latency_cycles")

    uniq_lat = {v for v in latencies.values() if v is not None}
    latency_matched = len(uniq_lat) <= 1

    functional_pass = all(r["pass"] for r in rows)
    gap = _probe_address_gap_analysis()
    coverage_gap = gap["init_p_bases_above_truncation"] > 0 or gap["legal_bases_P8"] > gap[
        "ooc_probe_base_span_claim"
    ]["max_unique_bases_unverified"]

    # Matched benchmark needs identical access semantics, full image coverage, and matched latency.
    structural_mismatch = True  # aligned RAM OOC vs trit-linear INIT/LOGIC wrappers (documented)
    verdict_matched = (
        functional_pass
        and latency_matched
        and not coverage_gap
        and not structural_mismatch
    )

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
        "address_coverage": _probe_address_gap_analysis(),
        "interface_mismatch_notes": _interface_mismatch_notes(),
        "postsynth_sim": yosys_postsynth,
        "verdict": {
            "functionally_matched_storage_families": verdict_matched,
            "structural_ooc_path_mismatch": structural_mismatch,
            "latency_matched": latency_matched,
            "address_coverage_gap": coverage_gap,
            "rationale": (
                "NO: OOC BRAM/LUTRAM use aligned word readers while INIT/LOGIC use "
                "two-word trit-linear wrappers; INIT-P truncates addresses; the OOC "
                "probe cannot sweep full T16 depth. Sim results below are per-family "
                "exact-path correctness, not proof of a matched benchmark."
            ),
            "partial_functional_pass": functional_pass,
        },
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