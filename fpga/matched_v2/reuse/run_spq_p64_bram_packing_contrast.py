#!/usr/bin/env python3
"""MI2_SPQ P64 BRAM: fixed-template patch vs full target recompile (inventory contrast)."""

from __future__ import annotations

import argparse
import json
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.bound_wp02_routes import bound_t16_attempt_dir  # noqa: E402
from fpga.matched_v2.reuse.decode_words import load_words_hex, trit_mismatch_words  # noqa: E402
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed  # noqa: E402
from fpga.matched_v2.reuse.bram_ram_inventory import ramb_inventory_for_run  # noqa: E402
from fpga.matched_v2.reuse.fasm_mechanism import noninit_placement_kv_equal  # noqa: E402
from fpga.matched_v2.reuse.run_verified_independent_update import run_case  # noqa: E402
from fpga.matched_v2.reuse.wp03_runner import WP02_ACCEPTANCE_SHA, run_wp03_single  # noqa: E402

COMMITTED = ROOT / "results/matched_v2/reuse/committed"
TARGET = "MI2_SPQ"
P = 64
SEED = 7
FAMILY = "bram"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--bootstrap-parent", action="store_true")
    ap.add_argument(
        "--out",
        type=Path,
        default=COMMITTED / "spq_p64_bram_fixed_template_vs_recompile.json",
    )
    args = ap.parse_args()

    work = ROOT / "results/matched_v2/reuse/verified_update_work" / TARGET / f"P{P}_s{SEED}" / FAMILY
    work.mkdir(parents=True, exist_ok=True)
    fixed = run_case(
        family=FAMILY,
        p=P,
        seed=SEED,
        bootstrap_parent=args.bootstrap_parent,
        run_rebuild_timing=False,
        work=work,
        target_image=TARGET,
    )

    parent = bound_t16_attempt_dir(FAMILY, p=P, seed=SEED)
    parent_fasm = parent / "routed.fasm"
    patched_fasm = Path(fixed["steps"]["physical_patch"]["patched_fasm"])
    parent_inv_detail = ramb_inventory_for_run(parent)
    parent_inv = parent_inv_detail.get("reported") or {}
    from fpga.matched_v2.reuse.bram_ram_inventory import ramb_inventory_from_fasm

    patched_inv = ramb_inventory_from_fasm(patched_fasm) if patched_fasm.is_file() else {}
    noninit_ok = (
        parent_fasm.is_file()
        and patched_fasm.is_file()
        and noninit_placement_kv_equal(parent_fasm, patched_fasm)
    )

    t0 = time.perf_counter()
    recompile = run_wp03_single(
        image_id=TARGET,
        family=FAMILY,
        out_root=ROOT / "results/matched_v2/reuse/verified_update_oracle_routes" / TARGET,
        attempt_id=f"full_recompile_{TARGET.lower()}_bram_P{P}_s{SEED}",
        candidate_label="MI2_SPQ P64 BRAM full recompile inventory contrast",
        p=P,
        seed=SEED,
        source_sha=WP02_ACCEPTANCE_SHA,
    )
    re_wall = round(time.perf_counter() - t0, 3)
    re_dir = Path(recompile.get("attempt_dir", ""))
    re_fasm = re_dir / "routed.fasm"
    re_inv_detail = ramb_inventory_for_run(re_dir)
    re_inv = re_inv_detail.get("reported") or {}

    re_decode_trits = None
    re_oracle_mm = None
    if (re_dir / "routed.json").is_file():
        gen_hex = re_dir / "gen" / "weight_words.hex"
        if gen_hex.is_file():
            depth = len(load_words_hex(gen_hex))
            decoded = read_op_words_from_patched_routed(
                re_dir / "routed.json", family=FAMILY, p=P, depth_words=depth
            )
            oracle_words = load_words_hex(gen_hex)[:depth]
            words = (decoded.get("words") or [])[:depth]
            re_oracle_mm = trit_mismatch_words(words, oracle_words, p=P, depth=depth)
            re_decode_trits = re_oracle_mm

    doc: dict[str, Any] = {
        "schema": "matched_v2_spq_p64_bram_packing_contrast_v1",
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "label": "measured_eda",
        "target_image": TARGET,
        "p": P,
        "seed": SEED,
        "family": FAMILY,
        "template_parent": f"bound_wp02_0a5d430 @ {WP02_ACCEPTANCE_SHA}",
        "fixed_template_update": fixed,
        "fixed_template_inventory": {
            "parent": parent_inv_detail,
            "patched_fasm_tile_parse": patched_inv,
            "noninit_placement_unchanged": noninit_ok,
            "noninit_note": (
                "INIT-only FASM literal patch; non-INIT placement KV set identical to parent"
                if noninit_ok
                else "unexpected non-INIT placement drift on fixed-template patch"
            ),
        },
        "full_target_recompile": {
            "wall_s": re_wall,
            "attempt_dir": str(re_dir),
            "ramb_inventory": re_inv_detail,
            "receipt": recompile,
            "decode_trit_mismatch_16384": re_decode_trits,
        },
        "contrast_note": (
            "Fixed-template patch keeps T16 parent packing (nextpnr: 2× RAMB36E1, 0× RAMB18E1); "
            "full MI2_SPQ recompile packs as 3× RAMB18E1 only (0× RAMB36E1 per nextpnr.log)."
        ),
        "overall_pass": bool(fixed.get("overall_pass")),
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(args.out), "parent": parent_inv, "recompile": re_inv}, indent=2))
    return 0 if doc["overall_pass"] else 1


if __name__ == "__main__":
    raise SystemExit(main())