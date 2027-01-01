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

from fpga.matched_v2.runner.loaded_memory import loaded_memory_sha256  # noqa: E402
from fpga.parse_xilinx_stat import load_cells  # noqa: E402

INTERVENTION_MANIFEST = (
    ROOT / "results/matched_v2/intervention_definition/intervention_manifest.json"
)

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
    return not detect_tag_resize(yosys_log)


def family_primitive_check(family: str, cells: dict[str, int]) -> dict[str, Any]:
    r36 = int(cells.get("RAMB36E1") or 0)
    r18 = int(cells.get("RAMB18E1") or 0)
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


def _manifest_variant(role: str) -> dict[str, Any]:
    if not INTERVENTION_MANIFEST.is_file():
        return {}
    doc = json.loads(INTERVENTION_MANIFEST.read_text())
    return dict(doc.get("variants", {}).get(role) or {})


def intervention_memory_gates(
    *,
    family: str,
    p: int,
    gen_dir: Path,
    cell_meta: dict[str, Any],
) -> tuple[dict[str, Any], list[str]]:
    """WP09: loaded ROM bytes must differ from control and match rearranged manifest."""
    issues: list[str] = []
    loaded = loaded_memory_sha256(family=family, gen_dir=gen_dir, p=p)
    if not loaded:
        issues.append("loaded_memory_sha256 missing (no ROM inputs on disk)")
        return {
            "loaded_memory_sha256": None,
            "control_loaded_memory_sha256": None,
            "treatment_ne_control_digest": False,
            "wp09_manifest_op_stream_ok": False,
            "wp09_manifest_word_digest_ok": False,
        }, issues

    original = _manifest_variant("original")
    rearranged = _manifest_variant("rearranged_synthetic")
    family_key = f"{family}_P{p}"
    control_ref = (original.get("loaded_memory_sha256") or {}).get(family_key)
    if not control_ref:
        from eval.matched_v2.intervention.wp09_emit import control_loaded_memory_sha256

        control_ref = control_loaded_memory_sha256(family=family, p=p)
    expect_stream = rearranged.get("scheduled_stream_sha256")
    expect_words = rearranged.get("packed_words_sha256")

    op_ok = cell_meta.get("op_stream_digest") == expect_stream
    word_ok = cell_meta.get("word_digest") == expect_words
    if not op_ok:
        issues.append(
            f"WP09 op_stream_digest mismatch (expected rearranged {expect_stream}, "
            f"got {cell_meta.get('op_stream_digest')})"
        )
    if not word_ok:
        issues.append(
            f"WP09 word_digest mismatch (expected rearranged {expect_words}, "
            f"got {cell_meta.get('word_digest')})"
        )

    ne_control = bool(control_ref and loaded != control_ref)
    if control_ref and loaded == control_ref:
        issues.append(
            f"treatment loaded_memory_sha256 equals control ({loaded}); ROM not intervened"
        )
    elif not control_ref:
        issues.append("intervention manifest missing control loaded_memory_sha256 reference")

    detail = {
        "loaded_memory_sha256": loaded,
        "control_loaded_memory_sha256": control_ref,
        "treatment_ne_control_digest": ne_control,
        "wp09_manifest_op_stream_ok": op_ok,
        "wp09_manifest_word_digest_ok": word_ok,
    }
    return detail, issues


def run_gates(
    *,
    attempt_dir: Path,
    family: str,
    p: int,
    gen_dir: Path,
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

    loaded = loaded_memory_sha256(family=family, gen_dir=gen_dir, p=p)
    intervention_detail: dict[str, Any] = {}
    if cell_meta.get("intervention_variant") or cell_meta.get("scheduled_codes_file"):
        intervention_detail, int_issues = intervention_memory_gates(
            family=family, p=p, gen_dir=gen_dir, cell_meta=cell_meta
        )
        issues.extend(int_issues)
        digest_ok = intervention_detail.get("treatment_ne_control_digest") is True and (
            intervention_detail.get("wp09_manifest_op_stream_ok")
            and intervention_detail.get("wp09_manifest_word_digest_ok")
        )
    else:
        digest_ok = True
        intervention_detail = {
            "loaded_memory_sha256": loaded,
            "treatment_ne_control_digest": None,
        }

    gates: dict[str, Any] = {
        "tag_resize_detected": tag_resize,
        "tag_resize_ok": not tag_resize and tag_ok,
        "tag_w_elaborated_16": tag_ok,
        "family_primitive_check": fpc,
        "loaded_memory_sha256": loaded,
        "treatment_ne_control_digest": digest_ok if intervention_detail else True,
        "passed": not issues,
        "issues": issues,
    }
    gates.update(intervention_detail)
    return gates, issues


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--attempt-dir", type=Path, required=True)
    ap.add_argument("--gen-dir", type=Path, required=True)
    ap.add_argument("--family", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--cell-meta", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--fail-fast", action="store_true")
    args = ap.parse_args()
    meta = json.loads(args.cell_meta.read_text())
    gates, issues = run_gates(
        attempt_dir=args.attempt_dir,
        family=args.family,
        p=args.p,
        gen_dir=args.gen_dir,
        cell_meta=meta,
    )
    args.out.write_text(json.dumps(gates, indent=2) + "\n")
    if issues and args.fail_fast:
        for line in issues:
            print(line, file=sys.stderr)
        return 1
    return 0 if not issues else 1


if __name__ == "__main__":
    raise SystemExit(main())