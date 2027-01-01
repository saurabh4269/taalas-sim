"""Emit per-cell generated RTL, hex, and manifests into a private directory."""

from __future__ import annotations

import json
import math
from pathlib import Path

from fpga.matched_v2.generator.emit_ooc import (
    MATCHED_N_TRITS,
    emit_ooc_top_sv,
    synth_defines,
    verilator_defines,
)
from fpga.matched_v2.generator.families import ALL_FAMILIES, STYLE_LOGIC
from fpga.matched_v2.generator.images import load_image_codes
from fpga.matched_v2.generator.manifest import build_manifest
from fpga.matched_v2.generator.op_layout import (
    build_op_layout,
    digest_scheduled_op_stream_canonical,
    digest_words_canonical,
)

from fpga.p_storage.explicit_init import (
    emit_init_p_read_sv,
    emit_init_s_read_sv,
    emit_logic_inferred_sv,
    write_logic_bank_hex_files,
    expected_init_p_leaves,
    expected_init_s_leaves,
)
from fpga.p_storage.layout import digest_trits

ROOT = Path(__file__).resolve().parents[3]
RTL = ROOT / "fpga" / "matched_v2" / "rtl"
SHARED_RTL = ROOT / "fpga" / "rtl"


def store_word_bits(*, p: int, family: str) -> int:
    """WP02 on-disk readmemh width (0a5d430 emit_cell.py); must match bound synthesis cwd=gen_dir."""
    wword = 2 * p
    if family == "bram":
        return 9 if wword < 9 else wword
    if family == "lutram":
        return 32 if wword < 32 else wword
    return wword


def write_hex_words(
    words: list[int],
    p: int,
    path: Path,
    *,
    family: str,
    store_bits: int | None = None,
) -> None:
    width = store_bits if store_bits is not None else store_word_bits(p=p, family=family)
    payload_mask = (1 << (2 * p)) - 1
    hexw = max(1, (width + 3) // 4)
    path.parent.mkdir(parents=True, exist_ok=True)
    lines = [f"{w & payload_mask:0{hexw}X}" for w in words]
    path.write_text("@0\n" + "\n".join(lines) + "\n")


def emit_word_hex_svh(
    out_dir: Path,
    hex_path: Path | None = None,
    repo_root: Path | None = None,
    *,
    yosys_cwd_gen: bool = False,
) -> None:
    """Emit readmemh path for Yosys cwd = gen dir (literal) or checkout root (repo-relative)."""
    svh = out_dir / "word_hex.svh"
    if yosys_cwd_gen or hex_path is None or repo_root is None:
        svh.write_text('`define MATCHED_V2_WORD_HEX "weight_words.hex"\n')
    else:
        rel_hex = hex_path.resolve().relative_to(repo_root.resolve()).as_posix()
        svh.write_text(f'`define MATCHED_V2_WORD_HEX "{rel_hex}"\n')


def patch_logic_hex_paths(text: str, out_dir: Path, p: int, repo_root: Path) -> str:
    """Point readmemh paths at the private output directory (repo-relative)."""
    priv = out_dir.resolve().relative_to(repo_root.resolve()).as_posix()
    text = text.replace(f"fpga/gen/p_storage/weight_words_P{p}.hex", f"{priv}/weight_words_P{p}.hex")
    for bi in range(8):
        old = f"fpga/gen/p_storage/weight_words_P{p}_logic_bank{bi}.hex"
        new = f"{priv}/weight_words_P{p}_logic_bank{bi}.hex"
        text = text.replace(old, new)
    return text


def emit_one_cell(
    *,
    image: str,
    p: int,
    family: str,
    out_dir: Path,
    source_commit: str,
    repo_root: Path | None = None,
) -> dict:
    if family not in ALL_FAMILIES:
        raise SystemExit(f"unknown family {family!r}")
    if p not in (8, 16, 32, 64):
        raise SystemExit("matched_v2 WP02 supports P in 8,16,32,64")

    image_id, codes, i_ext, j_ext = load_image_codes(image)
    layout = build_op_layout(image_id, codes, i_extent=i_ext, j_extent=j_ext, p=p)
    if layout.n_trits != MATCHED_N_TRITS:
        raise SystemExit(f"expected N={MATCHED_N_TRITS}, got {layout.n_trits}")

    repo_root = (repo_root or ROOT).resolve()
    out_dir = out_dir.resolve()
    if not out_dir.is_relative_to(repo_root):
        raise SystemExit(f"out_dir must be inside repo_root {repo_root}, got {out_dir}")
    out_dir.mkdir(parents=True, exist_ok=True)

    op_stream = list(layout.op_stream)
    words = list(layout.words)
    hex_path = out_dir / f"weight_words_P{p}.hex"
    write_hex_words(words, p, hex_path, family=family)
    (out_dir / "weight_words.hex").write_text(hex_path.read_text())
    yosys_cwd_gen = family in ("bram", "lutram")
    emit_word_hex_svh(out_dir, hex_path, repo_root, yosys_cwd_gen=yosys_cwd_gen)

    meta = {
        "package": "WP02",
        "image": image_id,
        "p": p,
        "family": family,
        "n_trits": layout.n_trits,
        "depth_words": layout.depth_words,
        "addr_w": layout.addr_w,
        "layout": "S0_OP",
        "rowmajor_logical_digest": digest_trits(codes),
        "op_stream_digest": digest_scheduled_op_stream_canonical(op_stream),
        "word_digest": digest_words_canonical(words, p),
        "source_commit": source_commit,
        "private_out_dir": out_dir.relative_to(repo_root).as_posix(),
    }

    if family == STYLE_LOGIC:
        write_logic_bank_hex_files(words, p, out_dir)

    gen_init_p = emit_init_p_read_sv(op_stream, p, layout.n_trits, depth_label="N_TRITS")
    gen_init_s = emit_init_s_read_sv(op_stream, p, layout.n_trits, depth_label="N_TRITS")
    gen_logic = emit_logic_inferred_sv(op_stream, p, layout.n_trits, depth_label="N_TRITS")
    gen_logic = patch_logic_hex_paths(gen_logic, out_dir, p, repo_root)

    (out_dir / f"weight_init_p_P{p}.sv").write_text(gen_init_p)
    (out_dir / f"weight_init_s_P{p}.sv").write_text(gen_init_s)
    (out_dir / f"weight_logic_inferred_P{p}.sv").write_text(gen_logic)

    top_sv = emit_ooc_top_sv(
        family=family,
        p=p,
        depth_words=layout.depth_words,
        addr_w=layout.addr_w,
        n_trits=layout.n_trits,
    )
    (out_dir / f"top_{family}_P{p}.sv").write_text(top_sv)
    dyn_sv = emit_ooc_top_sv(
        family=family,
        p=p,
        depth_words=layout.depth_words,
        addr_w=layout.addr_w,
        n_trits=layout.n_trits,
        dynamic_rsp_ready=True,
    )
    (out_dir / f"top_{family}_P{p}_dynready.sv").write_text(dyn_sv)

    manifest = build_manifest(
        family=family,
        p=p,
        out_dir=out_dir,
        layout=layout,
        verilator_defs=verilator_defines(family),
        synth_defs=synth_defines(family),
        repo_root=repo_root,
    )
    manifest["generated"].append(str(out_dir / f"top_{family}_P{p}_dynready.sv"))
    manifest_path = out_dir / "synthesis_manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")

    meta["init_p_leaves"] = expected_init_p_leaves(p, layout.depth_words)
    meta["init_s_leaves"] = expected_init_s_leaves(p, layout.depth_words)
    meta["manifest"] = manifest_path.relative_to(repo_root).as_posix()
    meta["primitive_audit"] = {
        "bram": "RAMB18E1/RAMB36E1 via (* ram_style = block *) aligned packed ROM",
        "lutram": "distributed RAM via (* ram_style = distributed *) + optional combinational read",
        "init_p": "explicit LUT6_2 with per-lane INIT (WEIGHT_STORAGE_YOSYS_PRIM for synth)",
        "init_s": "explicit LUT6 per plane (2 leaves per lane per 64-word group)",
        "logic": "readmemh + (* rom_style = logic *) or case ROM (no coefficient LUT primitives)",
    }[family]
    (out_dir / "cell_meta.json").write_text(json.dumps(meta, indent=2) + "\n")
    return meta