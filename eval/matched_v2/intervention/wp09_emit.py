"""WP09 test/runner helpers: emit cells from frozen scheduled streams without patching WP02 emit_cell."""

from __future__ import annotations

import functools
import json
from pathlib import Path
from typing import Literal

ROOT = Path(__file__).resolve().parents[3]


def emit_init_s_p8_from_scheduled_stream(
    op_stream: list[int],
    out_dir: Path,
    *,
    source_commit: str = "wp09",
    intervention_variant: str | None = "rearranged_synthetic",
    scheduled_codes_file: str | None = None,
) -> dict:
    from fpga.matched_v2.generator.emit_cell import (
        emit_word_hex_svh,
        store_word_bits,
        synth_defines,
        verilator_defines,
        write_hex_words,
    )
    from fpga.matched_v2.generator.emit_ooc import MATCHED_N_TRITS, emit_ooc_top_sv
    from fpga.matched_v2.generator.manifest import build_manifest
    from fpga.matched_v2.generator.op_layout import (
        OpLayout,
        digest_scheduled_op_stream_canonical,
        digest_words_canonical,
        pack_words,
    )
    from fpga.matched_v2.runner.loaded_memory import loaded_memory_sha256
    from fpga.p_storage.explicit_init import emit_init_s_read_sv, expected_init_s_leaves

    p = 8
    family = "init_s"
    i_extent = j_extent = 128
    if len(op_stream) != MATCHED_N_TRITS:
        raise ValueError(f"expected {MATCHED_N_TRITS} scheduled coeffs, got {len(op_stream)}")
    words = pack_words(op_stream, p)
    layout = OpLayout(
        image_id="T16",
        p=p,
        i_extent=i_extent,
        j_extent=j_extent,
        rowmajor_codes=tuple(0 for _ in range(MATCHED_N_TRITS)),
        op_stream=tuple(int(c) & 3 for c in op_stream),
        words=tuple(words),
    )
    out_dir = out_dir.resolve()
    out_dir.mkdir(parents=True, exist_ok=True)
    hex_path = out_dir / f"weight_words_P{p}.hex"
    write_hex_words(list(words), p, hex_path, store_bits=store_word_bits(p=p, family=family))
    (out_dir / "weight_words.hex").write_text(hex_path.read_text())
    repo_root = ROOT.resolve()
    if not out_dir.is_relative_to(repo_root):
        raise SystemExit(f"out_dir must be inside repo_root {repo_root}, got {out_dir}")
    emit_word_hex_svh(out_dir, hex_path, repo_root)
    gen_init_s = emit_init_s_read_sv(list(op_stream), p, layout.n_trits, depth_label="N_TRITS")
    (out_dir / f"weight_init_s_P{p}.sv").write_text(gen_init_s)
    top_sv = emit_ooc_top_sv(
        family=family,
        p=p,
        depth_words=layout.depth_words,
        addr_w=layout.addr_w,
        n_trits=layout.n_trits,
    )
    (out_dir / f"top_{family}_P{p}.sv").write_text(top_sv)
    manifest = build_manifest(
        family=family,
        p=p,
        out_dir=out_dir,
        layout=layout,
        verilator_defs=verilator_defines(family),
        synth_defs=synth_defines(family),
        repo_root=repo_root,
    )
    (out_dir / "synthesis_manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    meta = {
        "package": "WP02",
        "image": "T16",
        "p": p,
        "family": family,
        "op_stream_digest": digest_scheduled_op_stream_canonical(op_stream),
        "word_digest": digest_words_canonical(words, p),
        "source_commit": source_commit,
        "loaded_memory_sha256": loaded_memory_sha256(family=family, gen_dir=out_dir, p=p),
    }
    if intervention_variant:
        meta["intervention_variant"] = intervention_variant
    if scheduled_codes_file:
        meta["scheduled_codes_file"] = scheduled_codes_file
    meta["init_s_leaves"] = expected_init_s_leaves(p, layout.depth_words)
    (out_dir / "cell_meta.json").write_text(json.dumps(meta, indent=2) + "\n")
    return meta


@functools.lru_cache(maxsize=8)
def control_loaded_memory_sha256(*, family: str, p: int) -> str | None:
    """WP04 control reference digest when manifest omits loaded_memory_sha256 (main #145)."""
    import tempfile

    from eval.matched_v2.intervention.manifest_io import (
        default_manifest_path,
        load_manifest,
        load_variant_scheduled_stream,
    )

    manifest_path = default_manifest_path(ROOT)
    if not manifest_path.is_file():
        return None
    manifest = load_manifest(manifest_path)
    stream = load_variant_scheduled_stream(ROOT, manifest, "original")
    if family != "init_s" or p != 8:
        return None
    gen_parent = (ROOT / ".matched_v2_gen" / "_control_ref").resolve()
    gen_parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=gen_parent) as td:
        meta = emit_init_s_p8_from_scheduled_stream(
            stream,
            Path(td),
            source_commit="control_ref",
            intervention_variant=None,
        )
        return meta.get("loaded_memory_sha256")