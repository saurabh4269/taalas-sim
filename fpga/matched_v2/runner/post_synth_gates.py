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

from fpga.matched_v2.generator.loaded_memory import fingerprint_loaded_memory  # noqa: E402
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


def _is_intervention(cell_meta: dict[str, Any]) -> bool:
    return bool(cell_meta.get("intervention_variant") or cell_meta.get("scheduled_codes_file"))


def loaded_memory_gates(
    *,
    gen_dir: Path,
    control_gen_dir: Path | None,
    family: str,
    p: int,
    cell_meta: dict[str, Any],
) -> tuple[dict[str, Any], list[str]]:
    """Compare synthesis-loaded ROM bytes (not word_hex.svh metadata) to regenerated control."""
    issues: list[str] = []
    treat_fp = fingerprint_loaded_memory(gen_dir=gen_dir, family=family, p=p)
    loaded = treat_fp["loaded_memory_sha256"]
    meta_loaded = cell_meta.get("loaded_memory_sha256")
    if meta_loaded and meta_loaded != loaded:
        issues.append("cell_meta.loaded_memory_sha256 does not match gen_dir fingerprint")

    control_loaded: str | None = None
    if control_gen_dir is not None:
        control_fp = fingerprint_loaded_memory(gen_dir=control_gen_dir, family=family, p=p)
        control_loaded = control_fp["loaded_memory_sha256"]

    rearranged = _manifest_variant("rearranged_synthetic")
    expect_stream = rearranged.get("scheduled_stream_sha256")
    expect_words = rearranged.get("packed_words_sha256")

    ne_control = True
    op_ok: bool | None = None
    word_ok: bool | None = None
    if _is_intervention(cell_meta):
        if control_loaded is None:
            issues.append("intervention run missing control_gen_dir for loaded-memory compare")
            ne_control = False
        elif loaded == control_loaded:
            issues.append(
                "treatment loaded_memory_sha256 equals matched control (original ROM still loaded)"
            )
            ne_control = False
        word = cell_meta.get("word_digest")
        op = cell_meta.get("op_stream_digest")
        if expect_words and word != expect_words:
            issues.append(
                f"word_digest != WP04 rearranged packed_words_sha256 (got {word!r})"
            )
            word_ok = False
        else:
            word_ok = word == expect_words if expect_words else None
        if expect_stream and op != expect_stream:
            issues.append(f"op_stream_digest != WP04 rearranged stream (got {op!r})")
            op_ok = False
        else:
            op_ok = op == expect_stream if expect_stream else None
        if word and op and word == op:
            issues.append("word_digest equals op_stream_digest (metadata-only gate would lie)")
    else:
        row = cell_meta.get("rowmajor_logical_digest")
        word = cell_meta.get("word_digest")
        if not row or not word:
            issues.append("missing rowmajor_logical_digest or word_digest")
            ne_control = False
        elif row == word:
            issues.append("rowmajor_logical_digest equals word_digest")
            ne_control = False

    digest_pass = ne_control
    if _is_intervention(cell_meta):
        digest_pass = ne_control and (op_ok is not False) and (word_ok is not False)

    detail = {
        "loaded_memory_sha256": loaded,
        "control_loaded_memory_sha256": control_loaded,
        "loaded_memory_parts": treat_fp.get("loaded_memory_parts"),
        "treatment_ne_control_loaded_memory": ne_control,
        "treatment_ne_control_digest": digest_pass,
        "wp04_rearranged_word_digest_ok": word_ok,
        "wp04_rearranged_stream_digest_ok": op_ok,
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
    control_gen_dir: Path | None = None,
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

    mem_gates, mem_issues = loaded_memory_gates(
        gen_dir=gen_dir,
        control_gen_dir=control_gen_dir,
        family=family,
        p=p,
        cell_meta=cell_meta,
    )
    issues.extend(mem_issues)

    gates: dict[str, Any] = {
        "tag_resize_detected": tag_resize,
        "tag_resize_ok": not tag_resize and tag_ok,
        "tag_w_elaborated_16": tag_ok,
        "family_primitive_check": fpc,
        **mem_gates,
        "passed": not issues,
        "issues": issues,
    }
    return gates, issues


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--attempt-dir", type=Path, required=True)
    ap.add_argument("--gen-dir", type=Path, required=True)
    ap.add_argument("--control-gen-dir", type=Path, default=None)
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
        control_gen_dir=args.control_gen_dir,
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