#!/usr/bin/env python3
"""Compare Vivado OOC post-route metrics to openXC7 receipts (E12 pilot); Spearman rank agreement."""

from __future__ import annotations

import argparse
import json
import math
import re
from pathlib import Path
from typing import Any, Sequence

ROOT = Path(__file__).resolve().parents[1]

STORAGE_TO_STYLE = {
    "INIT-P": "init_p",
    "INIT-S": "init_s",
    "LOGIC": "logic_inferred",
    "LUTRAM": "dist",
    "BRAM": "bram",
}

STORAGE_FAMILIES = tuple(STORAGE_TO_STYLE.keys())


def spearman_rho(xs: Sequence[float], ys: Sequence[float]) -> float | None:
    n = len(xs)
    if n < 2 or n != len(ys):
        return None

    def ranks(vals: Sequence[float]) -> list[float]:
        order = sorted(range(n), key=lambda i: vals[i])
        r = [0.0] * n
        i = 0
        while i < n:
            j = i
            while j + 1 < n and vals[order[j + 1]] == vals[order[i]]:
                j += 1
            avg = 0.5 * (i + j) + 1.0
            for k in range(i, j + 1):
                r[order[k]] = avg
            i = j + 1
        return r

    rx, ry = ranks(xs), ranks(ys)
    d2 = sum((a - b) ** 2 for a, b in zip(rx, ry))
    return 1.0 - (6.0 * d2) / (n * (n * n - 1))


def openxc7_receipt_path(storage: str, p: int, seed: int, attempt: str) -> Path:
    style = STORAGE_TO_STYLE[storage]
    return ROOT / "results" / f"p_storage_P{p}_{style}_s{seed}_{attempt}.json"


def load_openxc7_row(path: Path) -> dict[str, Any] | None:
    if not path.is_file():
        return None
    doc = json.loads(path.read_text())
    res = doc.get("resources") or {}
    cbt = res.get("cells_by_type") or res.get("yosys_synth_cells") or {}
    ramb36 = int(cbt.get("RAMB36E1", 0) or 0)
    ramb18 = int(cbt.get("RAMB18E1", 0) or 0)
    dist = sum(int(cbt.get(k, 0) or 0) for k in cbt if k.startswith("RAM") and "RAMB" not in k)
    return {
        "slice_lutx": res.get("slice_lutx"),
        "ff": res.get("slice_ffx") or res.get("ff"),
        "ramb36_equiv": ramb36 + (ramb18 + 1) // 2,
        "distributed_ram": dist,
        "primitives": {k: v for k, v in cbt.items() if v},
        "fmax_mhz": res.get("routed_fmax_mhz"),
        "fmax_label": res.get("routed_fmax_mhz_label", "nextpnr_timed"),
        "label": doc.get("label", "measured_eda"),
    }


def find_latest_vivado_run(vivado_runs_dir: Path, manifest_name: str) -> Path | None:
    if not vivado_runs_dir.is_dir():
        return None
    candidates = sorted(
        vivado_runs_dir.glob(f"{manifest_name}_*/reports"),
        key=lambda p: p.stat().st_mtime,
    )
    return candidates[-1] if candidates else None


def manifest_file_name(image: str, storage: str, p: int) -> str:
    slug = storage.lower().replace("-", "")
    return f"ooc_{image.lower()}_{slug}_P{p}.json"


def load_vivado_row(report_dir: Path) -> dict[str, Any] | None:
    util_p = report_dir / "util.rpt"
    timing_p = report_dir / "timing_summary.rpt"
    if not util_p.is_file() or not timing_p.is_file():
        return None
    from fpga.vivado.parse_reports import (  # noqa: WPS433
        parse_timing_fmax_mhz,
        parse_utilization,
        primitive_counts_from_util,
    )

    util = parse_utilization(util_p)
    timing = parse_timing_fmax_mhz(timing_p)
    prim = primitive_counts_from_util(util)
    return {
        "slice_lutx": util.slice_luts,
        "ff": util.slice_ff,
        "ramb36_equiv": util.ramb36 + (util.ramb18 + 1) // 2,
        "distributed_ram": util.distributed_ram_cells,
        "primitives": prim,
        "fmax_mhz": timing.get("postroute_fmax_mhz"),
        "fmax_label": timing.get("label", "vivado_timed"),
        "label": "measured_eda",
        "measurement_kind": "vivado_postroute_sta",
        "timing_met": timing.get("timing_met"),
    }


def compare_row(
    *,
    image: str,
    storage: str,
    p: int,
    openxc7: dict[str, Any] | None,
    vivado: dict[str, Any] | None,
) -> dict[str, Any]:
    def prim_match() -> str | None:
        if not openxc7 or not vivado:
            return "missing_data"
        ok_bram = True
        if storage == "BRAM":
            ok_bram = (openxc7.get("ramb36_equiv") or 0) > 0 and (vivado.get("ramb36_equiv") or 0) > 0
        if storage == "LUTRAM":
            ok_bram = (openxc7.get("distributed_ram") or 0) > 0 and (
                (vivado.get("distributed_ram") or 0) > 0 or (vivado.get("primitives") or {}).get("lut_as_memory")
            )
        if storage in ("INIT-P", "INIT-S", "LOGIC"):
            ok_bram = (openxc7.get("ramb36_equiv") or 0) == 0 and (vivado.get("ramb36_equiv") or 0) == 0
        return "match" if ok_bram else "primitive_mismatch"

    return {
        "image_id": image,
        "storage_realization": storage,
        "read_parallelism_p": p,
        "openxc7": openxc7,
        "vivado": vivado,
        "primitive_gate": prim_match(),
    }


def build_summary(
    *,
    images: Sequence[str],
    p_widths: Sequence[int],
    seed: int,
    attempt_by_image: dict[str, str],
    vivado_runs_dir: Path,
) -> dict[str, Any]:
    rows: list[dict[str, Any]] = []
    cohorts: list[dict[str, Any]] = []
    vivado_present = 0
    for image in images:
        attempt = attempt_by_image.get(image, f"{image.lower()}_clean_v1")
        for p in p_widths:
            lut_o, lut_v, f_o, f_v = [], [], [], []
            for storage in STORAGE_FAMILIES:
                o_path = openxc7_receipt_path(storage, p, seed, attempt)
                o_row = load_openxc7_row(o_path)
                mname = manifest_file_name(image, storage, p)
                v_dir = find_latest_vivado_run(vivado_runs_dir, mname)
                v_row = load_vivado_row(v_dir) if v_dir else None
                if v_row:
                    vivado_present += 1
                rows.append(
                    compare_row(image=image, storage=storage, p=p, openxc7=o_row, vivado=v_row)
                )
                if o_row and o_row.get("slice_lutx") is not None and v_row and v_row.get("slice_lutx") is not None:
                    lut_o.append(float(o_row["slice_lutx"]))
                    lut_v.append(float(v_row["slice_lutx"]))
                if o_row and o_row.get("fmax_mhz") and v_row and v_row.get("fmax_mhz"):
                    f_o.append(float(o_row["fmax_mhz"]))
                    f_v.append(float(v_row["fmax_mhz"]))
            cohorts.append(
                {
                    "cohort": f"{image}_P{p}",
                    "spearman_lut": spearman_rho(lut_o, lut_v),
                    "spearman_fmax": spearman_rho(f_o, f_v),
                    "n_families": len(STORAGE_FAMILIES),
                }
            )
    return {
        "schema_version": "vivado_e12_crosscheck_v1",
        "evidence_label": "measured_eda",
        "measurement_kind": "vivado_postroute_sta",
        "openxc7_timing_label": "nextpnr_timed",
        "vivado_timing_label": "vivado_timed",
        "implementation_seed": seed,
        "comparisons": rows,
        "spearman_cohorts": cohorts,
        "vivado_runs_found": vivado_present,
    }


def main() -> None:
    ap = argparse.ArgumentParser(description="E12 Vivado vs openXC7 cross-check table")
    ap.add_argument("--images", nargs="+", default=["T2", "T16"])
    ap.add_argument("--p-widths", nargs="+", type=int, default=[8, 32])
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--openxc7-attempt", default="t2_clean_v1")
    ap.add_argument("--openxc7-attempt-t16", default="t16_clean_v1")
    ap.add_argument("--vivado-report-root", type=Path, default=ROOT / "runs" / "vivado")
    ap.add_argument("--out", type=Path, default=ROOT / "results" / "vivado_e12_crosscheck_summary.json")
    args = ap.parse_args()
    attempt_by_image = {"T2": args.openxc7_attempt, "T16": args.openxc7_attempt_t16}
    summary = build_summary(
        images=args.images,
        p_widths=args.p_widths,
        seed=args.seed,
        attempt_by_image=attempt_by_image,
        vivado_runs_dir=args.vivado_report_root,
    )
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps({"out": str(args.out), "vivado_runs_found": summary["vivado_runs_found"]}, indent=2))


if __name__ == "__main__":
    main()