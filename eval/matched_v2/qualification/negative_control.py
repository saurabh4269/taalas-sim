"""DUT-level storage corruption for post-synth negative controls."""

from __future__ import annotations

import json
import re
import shutil
from pathlib import Path


def _read_words_hex(path: Path, p: int) -> list[int]:
    wword = 2 * p
    mask = (1 << wword) - 1
    words: list[int] = []
    for ln in path.read_text().splitlines():
        ln = ln.strip()
        if not ln or ln.startswith("//") or ln.startswith("@"):
            continue
        words.append(int(ln, 16) & mask)
    return words


def _write_words_hex(path: Path, words: list[int], *, p: int) -> None:
    wword = 2 * p
    mask = (1 << wword) - 1
    width = max(8, (wword + 3) // 4)
    path.write_text("\n".join(f"{w & mask:0{width}x}" for w in words) + "\n")


def corrupt_cell_storage(*, src: Path, dst: Path, family: str, p: int) -> dict:
    """Copy cell dir and flip one coefficient trit (must change MAC behavior)."""
    if dst.exists():
        shutil.rmtree(dst)
    shutil.copytree(src, dst)
    meta = json.loads((dst / "cell_meta.json").read_text())
    detail: dict = {"family": family, "p": p, "corruption": "unknown"}

    hex_path = dst / f"weight_words_P{p}.hex"
    if not hex_path.is_file():
        hex_path = dst / "weight_words.hex"
    words = _read_words_hex(hex_path, p)
    if not words:
        raise ValueError("empty weight hex")
    # Flip trit in lane 0 of word 17 (legal word index).
    wi = min(17, len(words) - 1)
    old = words[wi]
    words[wi] ^= 0x3  # toggle low trit code
    if words[wi] == old:
        words[wi] ^= 0xc  # next lane
    _write_words_hex(hex_path, words, p=p)
    detail["corruption"] = "word_hex_flip"
    detail["word_index"] = wi
    detail["before_hex"] = f"{old:x}"
    detail["after_hex"] = f"{words[wi]:x}"

    if family == "init_p":
        sv = dst / f"weight_init_p_P{p}.sv"
        if sv.is_file():
            text = sv.read_text()
            m = re.search(r"LUT6_2 #\(\.INIT\(64'h([0-9a-fA-F]{16})\)", text)
            if m:
                val = int(m.group(1), 16) ^ (1 << 4)
                new_init = f"64'h{val:016x}"
                text = text.replace(m.group(0), f"LUT6_2 #(.INIT({new_init})", 1)
                sv.write_text(text)
                detail["corruption"] = "init_p_first_lut6_flip"
    elif family == "init_s":
        sv = dst / f"weight_init_s_P{p}.sv"
        if sv.is_file():
            text = sv.read_text()
            m = re.search(r"LUT6_2 #\(\.INIT\(64'h([0-9a-fA-F]{16})\)", text)
            if m:
                val = int(m.group(1), 16) ^ (1 << 8)
                new_init = f"64'h{val:016x}"
                text = text.replace(m.group(0), f"LUT6_2 #(.INIT({new_init})", 1)
                sv.write_text(text)
                detail["corruption"] = "init_s_first_lut6_flip"
    elif family == "logic":
        sv = dst / f"weight_logic_inferred_P{p}.sv"
        if sv.is_file():
            text = sv.read_text()
            if "readmemh" in text:
                # logic ROM uses checkpoint hex via include; word_hex already flipped
                detail["corruption"] = "logic_word_hex_flip"

    wh = dst / "word_hex.svh"
    if wh.is_file() and family in ("bram", "lutram"):
        hp = hex_path.resolve()
        wh.write_text(f'`define MATCHED_V2_WORD_HEX "{hp.as_posix()}"\n')

    (dst / "negative_control_meta.json").write_text(json.dumps(detail, indent=2) + "\n")
    return detail


def corrupt_mapped_netlist(
    *,
    golden_synth: Path,
    out_synth: Path,
    lut_instance_index: int = 48,
    prefer_ramb: bool = False,
) -> dict:
    instance_index = lut_instance_index
    """Flip one INIT coefficient in the mapped netlist (golden oracle vs corrupt DUT)."""
    text = golden_synth.read_text()
    detail: dict = {"corruption": "synth_init_flip", "target": "unknown"}

    if prefer_ramb:
        ramb = re.search(r"(\.INIT_00\(256'bx?)([0-9a-fA-FxX]+)(\))", text)
        if ramb:
            chars = list(ramb.group(2))
            flipped = False
            for i, ch in enumerate(chars):
                if ch in ("0", "1"):
                    chars[i] = "1" if ch == "0" else "0"
                    flipped = True
                    break
            if flipped:
                new_init = "".join(chars)
                repl = f"{ramb.group(1)}{new_init}{ramb.group(3)}"
                text = text[: ramb.start()] + repl + text[ramb.end() :]
                detail.update(
                    {
                        "corruption": "synth_ramb_init00_flip",
                        "init_before_prefix": ramb.group(2)[:32],
                        "init_after_prefix": new_init[:32],
                    }
                )
                out_synth.parent.mkdir(parents=True, exist_ok=True)
                out_synth.write_text(text)
                return detail

    lut_pat = re.compile(r"((?:LUT6_2|LUT6)\s+#\(\s*\.INIT\(64'h)([0-9a-fA-F]{16})(\))")
    lut_matches = list(lut_pat.finditer(text))
    lut = lut_matches[lut_instance_index] if len(lut_matches) > lut_instance_index else None
    if lut is not None:
        before = lut.group(2)
        val = int(before, 16) ^ (1 << 5)
        repl = f"{lut.group(1)}{val:016x}{lut.group(3)}"
        text = text[: lut.start()] + repl + text[lut.end() :]
        detail.update(
            {
                "corruption": "synth_lut_init_flip",
                "lut_instance_index": lut_instance_index,
                "init_before": before,
                "init_after": f"{val:016x}",
            }
        )
    else:
        ramb = re.search(r"(\.INIT_00\(256'bx?)([0-9a-fA-FxX]+)(\))", text)
        if not ramb:
            dist_pat = re.compile(r"(\.INIT\()(32'd|64'h)([0-9a-fA-F]+)(\))")
            dist_matches = list(dist_pat.finditer(text))
            dist = (
                dist_matches[instance_index]
                if len(dist_matches) > instance_index
                else None
            )
            if dist is None:
                raise ValueError(f"no corruptible INIT in {golden_synth}")
            before = dist.group(3)
            if dist.group(2) == "32'd":
                val = int(before, 10) ^ 1
                repl = f"{dist.group(1)}{dist.group(2)}{val}{dist.group(4)}"
            else:
                val = int(before, 16) ^ (1 << 8)
                repl = f"{dist.group(1)}{dist.group(2)}{val:x}{dist.group(4)}"
            text = text[: dist.start()] + repl + text[dist.end() :]
            detail.update(
                {
                    "corruption": "synth_dist_init_flip",
                    "dist_instance_index": instance_index,
                    "init_before": before,
                    "init_after": str(val),
                }
            )
            out_synth.parent.mkdir(parents=True, exist_ok=True)
            out_synth.write_text(text)
            return detail
        chars = list(ramb.group(2))
        flipped = False
        for i, ch in enumerate(chars):
            if ch in ("0", "1"):
                chars[i] = "1" if ch == "0" else "0"
                flipped = True
                break
        if not flipped:
            raise ValueError(f"no binary INIT digit to flip in {golden_synth}")
        new_init = "".join(chars)
        repl = f"{ramb.group(1)}{new_init}{ramb.group(3)}"
        text = text[: ramb.start()] + repl + text[ramb.end() :]
        detail.update(
            {
                "corruption": "synth_ramb_init00_flip",
                "init_before_prefix": ramb.group(2)[:32],
                "init_after_prefix": new_init[:32],
            }
        )

    out_synth.parent.mkdir(parents=True, exist_ok=True)
    out_synth.write_text(text)
    return detail