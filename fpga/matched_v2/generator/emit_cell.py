"""Emit per-cell generated RTL, hex, and manifests into a private directory."""

from __future__ import annotations

import json
import os
import shutil
from pathlib import Path
from typing import Any

from fpga.matched_v2.generator.emit_ooc import (
    MATCHED_N_TRITS,
    emit_ooc_top_sv,
    synth_defines,
    verilator_defines,
)
from fpga.matched_v2.generator.families import ALL_FAMILIES, STYLE_LOGIC
from fpga.matched_v2.generator.images import load_image_codes, load_scheduled_codes_file
from fpga.matched_v2.generator.loaded_memory import fingerprint_loaded_memory
from fpga.matched_v2.generator.manifest import build_manifest
from fpga.matched_v2.generator.op_layout import (
    build_op_layout,
    build_op_layout_from_op_stream,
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


def _coordinator_root() -> Path:
    return Path(os.environ.get("COORDINATOR_ROOT", ROOT)).resolve()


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
    hex_name: str = "weight_words.hex",
    hex_path: Path | None = None,
    repo_root: Path | None = None,
    *,
    yosys_cwd_gen: bool = False,
    packed_words_sha256: str | None = None,
    scheduled_stream_sha256: str | None = None,
) -> None:
    """Emit readmemh path for Yosys cwd = gen dir (literal) or checkout root (repo-relative)."""
    svh = out_dir / "word_hex.svh"
    if yosys_cwd_gen:
        macro = "weight_words.hex"
    elif hex_path is not None and repo_root is not None:
        macro = hex_path.resolve().relative_to(repo_root.resolve()).as_posix()
    else:
        macro = hex_name
    lines = [f'`define MATCHED_V2_WORD_HEX "{macro}"']
    if scheduled_stream_sha256:
        lines.append(f"// scheduled_stream_sha256 {scheduled_stream_sha256}")
    if packed_words_sha256:
        lines.append(f"// packed_words_sha256 {packed_words_sha256}")
    svh.write_text("\n".join(lines) + "\n")


def patch_logic_hex_paths(text: str, out_dir: Path, p: int) -> str:
    """Point readmemh paths at the private output directory."""
    priv = out_dir.as_posix()
    text = text.replace(f"fpga/gen/p_storage/weight_words_P{p}.hex", f"{priv}/weight_words_P{p}.hex")
    for bi in range(8):
        old = f"fpga/gen/p_storage/weight_words_P{p}_logic_bank{bi}.hex"
        new = f"{priv}/weight_words_P{p}_logic_bank{bi}.hex"
        text = text.replace(old, new)
    return text


def _packed_hex_sidecar_path(manifest: dict[str, Any], variant: str, repo_root: Path) -> Path:
    arts = manifest["variants"][variant]["artifacts"]
    key = next(k for k in arts if k.endswith("_packed.hex"))
    return repo_root / arts[key]


def _load_intervention_layout(
    *,
    repo_root: Path,
    image_id: str,
    i_ext: int,
    j_ext: int,
    p: int,
    intervention_variant: str,
) -> tuple[Any, dict[str, Any], Any]:
    from eval.matched_v2.intervention.manifest_io import (
        default_manifest_path,
        load_manifest,
        load_variant_scheduled_stream,
    )

    manifest = load_manifest(default_manifest_path(repo_root))
    if intervention_variant not in manifest.get("variants", {}):
        raise SystemExit(f"unknown intervention_variant {intervention_variant!r}")
    rec = manifest["variants"][intervention_variant]
    stream = load_variant_scheduled_stream(repo_root, manifest, intervention_variant)  # type: ignore[arg-type]
    layout = build_op_layout_from_op_stream(
        image_id, stream, i_extent=i_ext, j_extent=j_ext, p=p
    )
    return layout, rec, manifest


def emit_one_cell(
    *,
    image: str,
    p: int,
    family: str,
    out_dir: Path,
    source_commit: str,
    scheduled_codes_file: Path | None = None,
    intervention_variant: str | None = None,
    image_codes_file: Path | None = None,
    synth_profile: str = "canonical",
) -> dict:
    if family not in ALL_FAMILIES:
        raise SystemExit(f"unknown family {family!r}")
    if p not in (8, 16, 32, 64):
        raise SystemExit("matched_v2 WP02 supports P in 8,16,32,64")
    if synth_profile not in ("canonical", "opaque"):
        raise SystemExit(f"unknown synth_profile {synth_profile!r}")

    repo_root = _coordinator_root()
    image_id, codes, i_ext, j_ext = load_image_codes(image, codes_file=image_codes_file)
    intervention_rec: dict[str, Any] | None = None
    manifest_doc: dict[str, Any] | None = None

    if intervention_variant:
        layout, intervention_rec, manifest_doc = _load_intervention_layout(
            repo_root=repo_root,
            image_id=image_id,
            i_ext=i_ext,
            j_ext=j_ext,
            p=p,
            intervention_variant=intervention_variant,
        )
        scheduled_codes_file = None
    elif scheduled_codes_file is not None:
        op_stream = load_scheduled_codes_file(scheduled_codes_file)
        layout = build_op_layout_from_op_stream(
            image_id, op_stream, i_extent=i_ext, j_extent=j_ext, p=p
        )
    else:
        layout = build_op_layout(image_id, codes, i_extent=i_ext, j_extent=j_ext, p=p)
    if layout.n_trits != MATCHED_N_TRITS:
        raise SystemExit(f"expected N={MATCHED_N_TRITS}, got {layout.n_trits}")

    out_dir = out_dir.resolve()
    out_dir.mkdir(parents=True, exist_ok=True)

    op_stream = list(layout.op_stream)
    words = list(layout.words)
    stream_dig = digest_scheduled_op_stream_canonical(op_stream)
    word_dig = digest_words_canonical(words, p)

    hex_path = out_dir / f"weight_words_P{p}.hex"
    if intervention_variant and intervention_rec:
        expect_stream = intervention_rec["scheduled_stream_sha256"]
        expect_words = intervention_rec["packed_words_sha256"]
        if stream_dig != expect_stream:
            raise SystemExit(
                f"intervention op_stream_digest {stream_dig} != manifest {expect_stream}"
            )
        if word_dig != expect_words:
            raise SystemExit(
                f"intervention word_digest {word_dig} != manifest packed_words {expect_words}"
            )
        sidecar = _packed_hex_sidecar_path(manifest_doc, intervention_variant, repo_root)
        if not sidecar.is_file():
            raise SystemExit(f"missing WP04 packed hex sidecar {sidecar}")
        shutil.copy2(sidecar, hex_path)
    else:
        write_hex_words(words, p, hex_path, family=family)

    (out_dir / "weight_words.hex").write_text(hex_path.read_text())
    yosys_cwd_gen = family in ("bram", "lutram")
    emit_word_hex_svh(
        out_dir,
        "weight_words.hex",
        hex_path,
        repo_root,
        yosys_cwd_gen=yosys_cwd_gen,
        packed_words_sha256=word_dig if intervention_variant else None,
        scheduled_stream_sha256=stream_dig if intervention_variant else None,
    )

    meta = {
        "package": "WP02",
        "image": image_id,
        "p": p,
        "family": family,
        "n_trits": layout.n_trits,
        "depth_words": layout.depth_words,
        "addr_w": layout.addr_w,
        "layout": "S0_OP",
        "rowmajor_logical_digest": None if (scheduled_codes_file or intervention_variant) else digest_trits(codes),
        "op_stream_digest": stream_dig,
        "word_digest": word_dig,
        "source_commit": source_commit,
        "synth_profile": synth_profile,
        "private_out_dir": str(out_dir),
    }
    if intervention_variant:
        from eval.matched_v2.intervention.manifest_io import default_manifest_path, scheduled_codes_path

        meta["intervention_variant"] = intervention_variant
        meta["scheduled_codes_file"] = str(
            scheduled_codes_path(repo_root, manifest_doc, intervention_variant).resolve()  # type: ignore[arg-type]
        )
        meta["wp04_packed_hex_sidecar"] = str(
            _packed_hex_sidecar_path(manifest_doc, intervention_variant, repo_root)
        )
    elif scheduled_codes_file is not None:
        meta["scheduled_codes_file"] = str(scheduled_codes_file.resolve())

    if family == STYLE_LOGIC:
        write_logic_bank_hex_files(words, p, out_dir)

    gen_init_p = emit_init_p_read_sv(op_stream, p, layout.n_trits, depth_label="N_TRITS")
    gen_init_s = emit_init_s_read_sv(op_stream, p, layout.n_trits, depth_label="N_TRITS")
    gen_logic = emit_logic_inferred_sv(op_stream, p, layout.n_trits, depth_label="N_TRITS")
    gen_logic = patch_logic_hex_paths(gen_logic, out_dir, p)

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
        synth_defs=synth_defines(family, synth_profile=synth_profile),
        synth_profile=synth_profile,
    )
    manifest["generated"].append(str(out_dir / f"top_{family}_P{p}_dynready.sv"))
    manifest_path = out_dir / "synthesis_manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")

    meta["init_p_leaves"] = expected_init_p_leaves(p, layout.depth_words)
    meta["init_s_leaves"] = expected_init_s_leaves(p, layout.depth_words)
    loaded = fingerprint_loaded_memory(gen_dir=out_dir, family=family, p=p)
    meta["loaded_memory_sha256"] = loaded["loaded_memory_sha256"]
    meta["loaded_memory_parts"] = loaded["loaded_memory_parts"]
    if image_codes_file is not None:
        meta["image_codes_file"] = str(image_codes_file.resolve())
    meta["manifest"] = str(manifest_path)
    meta["primitive_audit"] = {
        "bram": "RAMB18E1/RAMB36E1 via (* ram_style = block *) aligned packed ROM",
        "lutram": "distributed RAM via (* ram_style = distributed *) + optional combinational read",
        "init_p": "explicit LUT6_2 with per-lane INIT (WEIGHT_STORAGE_YOSYS_PRIM for synth)",
        "init_s": "explicit LUT6 per plane (2 leaves per lane per 64-word group)",
        "logic": "readmemh + (* rom_style = logic *) or case ROM (no coefficient LUT primitives)",
    }[family]
    (out_dir / "cell_meta.json").write_text(json.dumps(meta, indent=2) + "\n")
    return meta