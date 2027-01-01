#!/usr/bin/env python3
"""Emit WP09 rearranged-synthetic LOGIC gen under a bound worktree (.matched_v2_gen/)."""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.generator.manifest import build_manifest  # noqa: E402
from fpga.matched_v2.generator.emit_cell import (  # noqa: E402
    emit_word_hex_svh,
    patch_logic_hex_paths,
    synth_defines,
    verilator_defines,
    write_hex_words,
    write_logic_bank_hex_files,
)
from fpga.matched_v2.generator.emit_ooc import emit_ooc_top_sv  # noqa: E402
from fpga.matched_v2.generator.op_layout import (  # noqa: E402
    OpLayout,
    digest_scheduled_op_stream_canonical,
    digest_words_canonical,
    pack_words,
)
from fpga.matched_v2.runner.wp02_pin import WP02_ACCEPTANCE_SHA  # noqa: E402
from fpga.p_storage.explicit_init import emit_logic_inferred_sv  # noqa: E402

DEFAULT_CODES = ROOT / "results/matched_v2/intervention_definition/t16_p8_op_rearranged_synthetic.codes"
CONTROL_OP_DIGEST = "8350bedf0f50f3bad6d510f2b97bc74ca1d84d5c2c860c36c9b73c26fa8558b9"


def load_op_stream(path: Path) -> list[int]:
    return [int(b) & 3 for b in path.read_bytes()]


def _rehome_manifest_paths(man: dict, checkout_root: Path) -> None:
    """Rewrite coordinator-absolute manifest paths to the bound worktree checkout."""
    checkout_root = checkout_root.resolve()
    repo = ROOT.resolve()

    def fix(path: str) -> str:
        p = Path(path).resolve()
        if p.is_relative_to(checkout_root):
            return p.relative_to(checkout_root).as_posix()
        if p.is_relative_to(repo):
            return (checkout_root / p.relative_to(repo)).resolve().as_posix()
        return path

    for key in ("rtl", "generated", "include_dirs"):
        man[key] = [fix(p) for p in man.get(key) or []]


def emit_intervention_gen(
    gen_dir: Path, op_stream: list[int], *, checkout_root: Path
) -> dict[str, str]:
    p = 8
    family = "logic"
    words = pack_words(op_stream, p)
    op_d = digest_scheduled_op_stream_canonical(op_stream)
    if op_d == CONTROL_OP_DIGEST:
        raise SystemExit(
            f"intervention op_stream_digest matches control T16 P8 ({CONTROL_OP_DIGEST}); "
            "refusing to treat as rearranged_synthetic"
        )
    layout = OpLayout(
        image_id="T16",
        p=p,
        i_extent=128,
        j_extent=128,
        rowmajor_codes=tuple(0 for _ in range(16384)),
        op_stream=tuple(op_stream),
        words=tuple(words),
    )
    gen_dir.mkdir(parents=True, exist_ok=True)
    hex_path = gen_dir / f"weight_words_P{p}.hex"
    write_hex_words(list(words), p, hex_path)
    emit_word_hex_svh(gen_dir, hex_path)
    write_logic_bank_hex_files(list(words), p, gen_dir)
    gen_logic = emit_logic_inferred_sv(list(op_stream), p, layout.n_trits, depth_label="N_TRITS")
    gen_logic = patch_logic_hex_paths(gen_logic, gen_dir, p)
    (gen_dir / f"weight_logic_inferred_P{p}.sv").write_text(gen_logic)
    top_sv = emit_ooc_top_sv(
        family=family,
        p=p,
        depth_words=layout.depth_words,
        addr_w=layout.addr_w,
        n_trits=layout.n_trits,
    )
    (gen_dir / f"top_{family}_P{p}.sv").write_text(top_sv)
    manifest = build_manifest(
        family=family,
        p=p,
        out_dir=gen_dir,
        layout=layout,
        verilator_defs=verilator_defines(family),
        synth_defs=synth_defines(family),
    )
    _rehome_manifest_paths(manifest, checkout_root)
    (gen_dir / "synthesis_manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    meta = {
        "package": "WP09_intervention",
        "image": "T16",
        "intervention": "histogram_preserving_lane_sort_within_64_word_blocks",
        "variant": "rearranged_synthetic",
        "p": p,
        "family": family,
        "n_trits": layout.n_trits,
        "layout": "S0_OP",
        "rowmajor_logical_digest": "858d7fd5bbef96270e688bb53be153532d349f553fc7bb5b826a4118522cc2b8",
        "op_stream_digest": op_d,
        "word_digest": digest_words_canonical(words, p),
        "source_commit": WP02_ACCEPTANCE_SHA,
        "private_out_dir": str(gen_dir.resolve()),
    }
    (gen_dir / "cell_meta.json").write_text(json.dumps(meta, indent=2) + "\n")
    return {"op_stream_digest": op_d, "word_digest": meta["word_digest"]}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--gen-dir", type=Path, required=True)
    ap.add_argument("--checkout-root", type=Path, required=True)
    ap.add_argument("--codes", type=Path, default=DEFAULT_CODES)
    args = ap.parse_args()
    if not args.codes.is_file():
        print(f"missing intervention codes {args.codes}", file=sys.stderr)
        return 2
    digests = emit_intervention_gen(
        args.gen_dir.resolve(),
        load_op_stream(args.codes),
        checkout_root=args.checkout_root.resolve(),
    )
    print(json.dumps(digests))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())