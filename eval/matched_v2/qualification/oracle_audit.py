"""WP01-only reference checks on a WP02-generated cell (derived + simulated inputs)."""

from __future__ import annotations

import json
import re
from dataclasses import dataclass
from pathlib import Path

from eval.matched_v2.oracle.checkpoint import load_wp01_projection
from eval.matched_v2.oracle.streams import pack_op_words

ROOT = Path(__file__).resolve().parents[3]


@dataclass
class CheckResult:
    name: str
    passed: bool
    label: str
    detail: str
    counterexample: dict | None = None


def _read_words_hex(path: Path, p: int) -> list[int]:
    width = 2 * p
    mask = (1 << width) - 1
    words: list[int] = []
    for ln in path.read_text().splitlines():
        ln = ln.strip()
        if not ln or ln.startswith("//") or ln.startswith("@"):
            continue
        words.append(int(ln, 16) & mask)
    return words


def _cell_image_id(cell_dir: Path) -> str:
    meta = json.loads((cell_dir / "cell_meta.json").read_text())
    return str(meta.get("image", "t16")).lower()


def verify_word_identity(*, cell_dir: Path, p: int, ckpt: Path | None = None) -> CheckResult:
    """Every packed word matches WP01 OP schedule (independent decode)."""
    label = "derived"
    ck = ckpt or ROOT / "model" / "checkpoint"
    pw = load_wp01_projection(_cell_image_id(cell_dir), ck)
    expected = pack_op_words(pw, p)
    hex_path = cell_dir / f"weight_words_P{p}.hex"
    if not hex_path.is_file():
        hex_path = cell_dir / "weight_words.hex"
    got = _read_words_hex(hex_path, p)
    if len(got) != len(expected):
        return CheckResult(
            "oracle_word_identity",
            False,
            label,
            f"depth mismatch got={len(got)} expected={len(expected)}",
            {"path": str(hex_path)},
        )
    for i, (g, e) in enumerate(zip(got, expected, strict=True)):
        if g != e:
            return CheckResult(
                "oracle_word_identity",
                False,
                label,
                f"word {i}: got 0x{g:x} expected 0x{e:x}",
                {"word_index": i, "got_hex": f"{g:x}", "expected_hex": f"{e:x}"},
            )
    return CheckResult("oracle_word_identity", True, label, f"all {len(got)} words match WP01 OP")


def _parse_init_p_hex(sv_text: str) -> list[int]:
    return [
        int(m.group(1), 16)
        for m in re.finditer(r"LUT6_2 #\(\.INIT\(64'h([0-9a-fA-F]{16})\)", sv_text)
    ]


def verify_init_p_leaves(*, cell_dir: Path, p: int) -> CheckResult:
    from fpga.matched_v2.generator.images import load_image_codes
    from fpga.matched_v2.generator.op_layout import build_op_layout
    from fpga.p_storage.explicit_init import init_p_leaf_init

    label = "derived"
    image_id, codes, i_ext, j_ext = load_image_codes(_cell_image_id(cell_dir))
    layout = build_op_layout(image_id, codes, i_extent=i_ext, j_extent=j_ext, p=p)
    coeffs = list(layout.op_stream)
    sv = (cell_dir / f"weight_init_p_P{p}.sv").read_text()
    inits = _parse_init_p_hex(sv)
    if not inits:
        inits = [int(m.group(1), 16) for m in re.finditer(r"LUT6_2 #\(\.INIT\(64'h([0-9a-fA-F]{16})\)", sv)]
    depth = layout.depth_words
    groups = (depth + 31) // 32
    n_trits = layout.n_trits
    expected = []
    for lane in range(p):
        for group in range(groups):
            expected.append(init_p_leaf_init(coeffs, p, n_trits, lane, group))
    if len(inits) != len(expected):
        return CheckResult(
            "init_p_leaf_audit",
            False,
            label,
            f"leaf count got={len(inits)} expected={len(expected)}",
        )
    for i, (g, e) in enumerate(zip(inits, expected, strict=True)):
        if g != e:
            return CheckResult(
                "init_p_leaf_audit",
                False,
                label,
                f"INIT leaf {i}: got 0x{g:016x} expected 0x{e:016x}",
                {"leaf_index": i},
            )
    distinct = len(set(inits))
    return CheckResult(
        "init_p_leaf_audit",
        True,
        label,
        f"{len(inits)} INIT-P leaves, {distinct} distinct payloads",
    )


def verify_manifest_closure(*, cell_dir: Path, family: str) -> CheckResult:
    from fpga.matched_v2.generator.emit_ooc import synth_defines

    label = "derived"
    man_path = cell_dir / "synthesis_manifest.json"
    man = json.loads(man_path.read_text())
    expected = synth_defines(family)
    raw = man.get("synthesis_defines", man.get("synthesis_defines", []))
    got = list(raw)
    if got and not str(got[0]).startswith("-D"):
        got = [f"-D{d}" for d in got]
    missing = [d for d in expected if d not in got]
    extra = [d for d in got if d not in expected]
    if missing or extra:
        return CheckResult(
            "synthesis_closure_defines",
            False,
            label,
            f"mismatch missing={missing} extra={extra}",
        )
    if not any("WEIGHT_STORAGE_YOSYS_OOC" in d for d in got):
        return CheckResult(
            "synthesis_closure_defines",
            False,
            label,
            "WEIGHT_STORAGE_YOSYS_OOC absent",
        )
    return CheckResult("synthesis_closure_defines", True, label, "synthesis_defines match emitter")


def audit_cell(*, cell_dir: Path, family: str, p: int) -> list[CheckResult]:
    out = [
        verify_word_identity(cell_dir=cell_dir, p=p),
        verify_manifest_closure(cell_dir=cell_dir, family=family),
    ]
    if family == "init_p":
        out.append(verify_init_p_leaves(cell_dir=cell_dir, p=p))
    return out