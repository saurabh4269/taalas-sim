#!/usr/bin/env python3
"""Yosys OOC script with top matched_weight_unit_p (qualification post-synth netlist)."""

from __future__ import annotations

import json
import re
import subprocess
import sys
from pathlib import Path

from eval.matched_v2.qualification.wp03_synth import qual_tool_env

ROOT = Path(__file__).resolve().parents[3]

FAMILY_IX = {"lutram": 0, "bram": 1, "init_p": 2, "init_s": 3, "logic": 4}


def _chparam_block(meta: dict) -> str:
    fam = str(meta.get("family", "lutram")).lower()
    p = int(meta["p"])
    return (
        f"chparam -set P {p} matched_weight_unit_p\n"
        f"chparam -set N_TRITS {int(meta['n_trits'])} matched_weight_unit_p\n"
        f"chparam -set DEPTH_WORDS {int(meta['depth_words'])} matched_weight_unit_p\n"
        f"chparam -set ADDR_W {int(meta['addr_w'])} matched_weight_unit_p\n"
        f"chparam -set FAMILY {FAMILY_IX[fam]} matched_weight_unit_p\n"
        f"chparam -set TAG_W 16 matched_weight_unit_p\n"
    )


def write_unit_synth_ys(*, manifest: Path, out_ys: Path, worktree_sha: str) -> None:
    """Same closure as WP03 OOC, but top is matched_weight_unit_p (no OOC stim wrapper)."""
    man = json.loads(manifest.read_text())
    # Use pinned main-branch RTL from synthesis_manifest (WP02 @ 0a5d430), not WP03 worktree.
    gen = [p for p in man["generated"] if not Path(p).name.startswith("top_")]
    man["generated"] = gen
    man["ooc_top_module"] = "matched_weight_unit_p"
    patched = manifest.parent / "synthesis_manifest_unit_top.json"
    patched.write_text(json.dumps(man, indent=2) + "\n")
    synth_py = ROOT / "fpga/matched_v2/generator/write_synth_ys.py"
    subprocess.run(
        [
            sys.executable,
            str(synth_py),
            "--manifest",
            str(patched.resolve()),
            "--out",
            str(out_ys.resolve()),
            "--repo-root",
            str(ROOT),
        ],
        cwd=ROOT,
        env=qual_tool_env(),
        check=True,
    )
    meta_path = manifest.parent / "cell_meta.json"
    if meta_path.is_file():
        meta = json.loads(meta_path.read_text())
        text = out_ys.read_text()
        # cells_xtra pollutes the design namespace and breaks storage-module hierarchy (Yosys 0.72).
        text = re.sub(r"read_verilog -lib [^\n]*cells_xtra\.v\n", "", text)
        needle = "hierarchy -check -top matched_weight_unit_p\n"
        if needle in text:
            text = text.replace(needle, _chparam_block(meta) + needle, 1)
            out_ys.write_text(text)