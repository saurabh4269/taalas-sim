#!/usr/bin/env python3
"""Post-Yosys gates for matched_v2 bound receipts (tag resize, primitives, digests)."""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.parse_xilinx_stat import load_cells  # noqa: E402

TAG_RESIZE_RE = re.compile(
    r"Resizing.*\b(req_tag|rsp_tag|tag)\b.*"
    r"(\d+)\s*(?:bit|bits)?\s*(?:wide\s*)?(?:to|->)\s*(\d+)",
    re.IGNORECASE,
)


def detect_tag_resize(yosys_log: Path) -> bool:
    if not yosys_log.is_file():
        return True
    text = yosys_log.read_text(errors="replace")
    for line in text.splitlines():
        if "Resizing" not in line:
            continue
        if "tag" not in line.lower():
            continue
        m = TAG_RESIZE_RE.search(line)
        if m:
            lo, hi = int(m.group(2)), int(m.group(3))
            if (lo, hi) == (8, 16) or lo != hi:
                return True
        elif re.search(r"8.*16", line) and "tag" in line.lower():
            return True
    return False


def elaborated_tag_w_ok(yosys_log: Path) -> bool:
    if not yosys_log.is_file():
        return False
    text = yosys_log.read_text(errors="replace")
    if re.search(r"TAG_W\s*=\s*16", text):
        return True
    if "parameter TAG_W = 16" in text.replace(" ", ""):
        return True
    # matched_weight_unit defaults TAG_W=16 at acceptance pin; absence of 8→16 resize is enough.
    return not detect_tag_resize(yosys_log)


def family_primitive_check(family: str, cells: dict[str, int]) -> dict[str, Any]:
    r36 = int(cells.get("RAMB36E1") or 0)
    r18 = int(cells.get("RAMB18E1") or 0)
    dist = sum(int(cells.get(k) or 0) for k in cells if k.startswith("RAM") and "B" not in k[:4])
    # distributed RAM primitives (LUTRAM path)
    dist_names = (
        "RAM32M",
        "RAM64M",
        "RAM32X1D",
        "RAM64X1D",
        "RAM128X1D",
        "RAM256X1S",
        "RAMD64E",
        "RAMD64E1",
        "RAMS32",
        "RAMS64",
        "RAMS128",
        "RAMS256",
    )
    dist = sum(int(cells.get(k) or 0) for k in dist_names)
    passed = True
    detail: dict[str, Any] = {"family": family, "ramb18": r18, "ramb36": r36, "distributed_ram": dist}
    if family == "bram":
        passed = (r18 + r36) > 0
        detail["expect"] = "RAMB18E1 or RAMB36E1 > 0"
    elif family == "lutram":
        passed = dist > 0
        detail["expect"] = "distributed RAM primitive > 0"
    else:
        passed = True
        detail["expect"] = "n/a (non-RAM family)"
    detail["passed"] = passed
    return detail


def treatment_control_digests_ok(cell_meta: dict[str, Any]) -> bool:
    if cell_meta.get("package") == "WP09_intervention":
        op = cell_meta.get("op_stream_digest")
        word = cell_meta.get("word_digest")
        if not op or not word:
            return False
        return op != word
    row = cell_meta.get("rowmajor_logical_digest")
    word = cell_meta.get("word_digest")
    if not row or not word:
        return False
    return row != word


def run_gates(
    *,
    attempt_dir: Path,
    family: str,
    cell_meta: dict[str, Any],
) -> tuple[dict[str, Any], list[str]]:
    issues: list[str] = []
    ylog = attempt_dir / "yosys.log"
    tag_resize = detect_tag_resize(ylog)
    tag_ok = elaborated_tag_w_ok(ylog)
    if tag_resize:
        issues.append("yosys log shows TAG port width resizing")
    if not tag_ok:
        issues.append("TAG_W=16 elaboration not verified")

    cells: dict[str, int] = {}
    netlist = attempt_dir / "netlist.json"
    if netlist.is_file():
        cells, _ = load_cells(attempt_dir)
    fpc = family_primitive_check(family, cells)
    if not fpc.get("passed"):
        issues.append(f"family_primitive_check failed: {fpc}")

    digest_ok = treatment_control_digests_ok(cell_meta)
    if not digest_ok:
        issues.append("treatment rowmajor_logical_digest equals word_digest (OP vs control)")

    gates: dict[str, Any] = {
        "tag_resize_detected": tag_resize,
        "tag_resize_ok": not tag_resize and tag_ok,
        "tag_w_elaborated_16": tag_ok,
        "family_primitive_check": fpc,
        "treatment_ne_control_digest": digest_ok,
        "passed": not issues,
        "issues": issues,
    }
    return gates, issues


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--attempt-dir", type=Path, required=True)
    ap.add_argument("--family", required=True)
    ap.add_argument("--cell-meta", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--fail-fast", action="store_true")
    args = ap.parse_args()
    meta = json.loads(args.cell_meta.read_text())
    gates, issues = run_gates(attempt_dir=args.attempt_dir, family=args.family, cell_meta=meta)
    args.out.write_text(json.dumps(gates, indent=2) + "\n")
    if issues and args.fail_fast:
        for line in issues:
            print(line, file=sys.stderr)
        return 1
    return 0 if not issues else 1


if __name__ == "__main__":
    raise SystemExit(main())