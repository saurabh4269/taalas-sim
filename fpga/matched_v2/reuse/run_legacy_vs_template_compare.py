#!/usr/bin/env python3
"""Legacy EXT2 donor-FASM patch vs template independent encode at fixed image/P/seed."""

from __future__ import annotations

import argparse
import json
import sys
import tempfile
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.generator.emit_cell import emit_one_cell  # noqa: E402
from fpga.matched_v2.reuse.bound_wp02_routes import bound_t16_attempt_dir  # noqa: E402
from fpga.matched_v2.reuse.decode_words import (  # noqa: E402
    load_words_hex,
    trit_mismatch_words,
)
from fpga.matched_v2.reuse.fasm_coefficient import (  # noqa: E402
    coefficient_map_from_fasm,
    patch_parent_fasm_from_donor_coefficients,
)
from fpga.matched_v2.reuse.fasm_mechanism import noninit_placement_kv_equal  # noqa: E402
from fpga.matched_v2.reuse.fasm_physical_decode import (  # noqa: E402
    apply_patched_fasm_to_routed_doc,
    verify_physical_fasm_reuse,
)
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed  # noqa: E402
from fpga.matched_v2.reuse.verified_update_encode import (  # noqa: E402
    apply_encoded_literals_to_parent_fasm,
    encode_fasm_values_from_words,
)
from fpga.matched_v2.reuse.verified_update_template import (  # noqa: E402
    extract_template,
    extract_template_cells_only,
    save_template,
)
from fpga.matched_v2.reuse.wp03_runner import WP02_ACCEPTANCE_SHA, attempt_dir_for  # noqa: E402

COMMITTED = ROOT / "results" / "matched_v2" / "reuse" / "committed"
N_TRITS = 16384
TARGET_DEFAULT = "B2Q"


def _donor_run(family: str, *, image: str, p: int, seed: int) -> Path:
    candidates = [
        attempt_dir_for(
            ROOT / "results" / "matched_v2" / "reuse" / "eda_stream_targets" / family,
            image,
            family,
            f"ext2_target_{image.lower()}_s{seed}",
            p=p,
            seed=seed,
        ),
        ROOT
        / "results"
        / "matched_v2"
        / "reuse"
        / "verified_update_oracle_routes"
        / family
        / f"{image}_OP_{family}_P{p}__seed{seed}"
        / f"oracle_full_{image.lower()}_s{seed}",
    ]
    for path in candidates:
        if (path / "routed.fasm").is_file() and (path / "routed.json").is_file():
            return path
    return candidates[0]


def _logical_words(family: str, *, image: str, p: int, work: Path) -> list[int]:
    gen = work / "logical_oracle"
    emit_one_cell(
        image=image,
        p=p,
        family=family,
        out_dir=gen,
        source_commit=WP02_ACCEPTANCE_SHA,
        synth_profile="canonical",
    )
    meta = json.loads((gen / "cell_meta.json").read_text())
    depth = int(meta["depth_words"])
    return load_words_hex(gen / "weight_words.hex")[:depth]


def compare_one(
    *,
    family: str,
    image: str,
    p: int,
    seed: int,
    work: Path,
) -> dict[str, Any]:
    parent = bound_t16_attempt_dir(family, p=p, seed=seed)
    donor = _donor_run(family, image=image, p=p, seed=seed)
    row: dict[str, Any] = {
        "family": family,
        "image": image,
        "p": p,
        "seed": seed,
        "parent_run": str(parent),
        "donor_run": str(donor),
        "label": "measured_eda",
    }
    for name, path in (("parent", parent), ("donor", donor)):
        if not (path / "routed.json").is_file() or not (path / "routed.fasm").is_file():
            row["status"] = "missing_routes"
            row[f"{name}_missing"] = True
            return row

    words = _logical_words(family, image=image, p=p, work=work)
    depth = len(words)

    # --- Legacy (EXT2): donor coefficient FASM map onto T16 parent ---
    t0 = time.perf_counter()
    legacy_fasm = work / "legacy_patched.fasm"
    legacy_rep = patch_parent_fasm_from_donor_coefficients(
        parent / "routed.fasm",
        donor / "routed.fasm",
        legacy_fasm,
    )
    legacy_wall = round(time.perf_counter() - t0, 4)
    legacy_verify = verify_physical_fasm_reuse(
        parent_run=parent,
        donor_run=donor,
        patched_fasm=legacy_fasm,
        family=family,
        p=p,
        depth_words=depth,
        target_words=words,
    )

    # --- Template: logical encode + parent FASM patch (no donor routed.json in encode) ---
    tpl_path = work / "template.json"
    use_routed = False
    try:
        tpl = extract_template(parent, family=family)
    except ValueError:
        tpl = extract_template_cells_only(parent, family=family)
        use_routed = True
    save_template(tpl, tpl_path)

    parent_doc = json.loads((parent / "routed.json").read_text())
    t1 = time.perf_counter()
    template_fasm = work / "template_patched.fasm"
    if use_routed:
        from fpga.matched_v2.reuse.verified_update_routed import apply_words_to_routed_doc

        merged, _ = apply_words_to_routed_doc(
            parent_doc,
            family=family,
            words=words,
            p=p,
            n_trits=N_TRITS,
            template_entries=tpl["entries"],
        )
        template_fasm.write_text((parent / "routed.fasm").read_text())
        enc_wall = round(time.perf_counter() - t1, 4)
        patch_wall = 0.0
        with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
            tmp.write(json.dumps(merged))
            mp = Path(tmp.name)
        try:
            decoded = read_op_words_from_patched_routed(
                mp, family=family, p=p, depth_words=depth
            )
        finally:
            mp.unlink(missing_ok=True)
        tmpl_mm = trit_mismatch_words(
            (decoded.get("words") or [])[:depth], words, p=p, depth=depth
        )
        coeff_ok = tmpl_mm == 0
    else:
        pmap = coefficient_map_from_fasm(parent / "routed.fasm")
        enc0 = time.perf_counter()
        encoded = encode_fasm_values_from_words(
            family=family,
            words=words,
            p=p,
            n_trits=N_TRITS,
            template_entries=tpl["entries"],
            parent_fasm_map=pmap,
        )
        enc_wall = round(time.perf_counter() - enc0, 4)
        t2 = time.perf_counter()
        lines, writes = apply_encoded_literals_to_parent_fasm(
            (parent / "routed.fasm").read_text().splitlines(), encoded
        )
        template_fasm.write_text("\n".join(lines) + "\n")
        patch_wall = round(time.perf_counter() - t2, 4)
        lhs = {e["lhs"]: (e["mod"], e["cell"]) for e in tpl["entries"] if e.get("lhs")}
        merged, _ = apply_patched_fasm_to_routed_doc(
            parent_doc, patched_fasm=template_fasm, lhs_to_cell=lhs
        )
        with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
            tmp.write(json.dumps(merged))
            mp = Path(tmp.name)
        try:
            decoded = read_op_words_from_patched_routed(
                mp, family=family, p=p, depth_words=depth
            )
        finally:
            mp.unlink(missing_ok=True)
        tmpl_mm = trit_mismatch_words(
            (decoded.get("words") or [])[:depth], words, p=p, depth=depth
        )
        coeff_ok = tmpl_mm == 0 and writes > 0

    template_wall = round(enc_wall + patch_wall, 4)
    legacy_map = coefficient_map_from_fasm(legacy_fasm)
    template_map = coefficient_map_from_fasm(template_fasm)
    maps_match = legacy_map == template_map

    row["legacy_update"] = {
        "wall_s": legacy_wall,
        "patched_init_feature_writes": legacy_rep.get("patched_init_feature_writes"),
        "target_coefficient_readback_ok": legacy_rep.get("target_coefficient_readback_ok"),
        "trit_mismatch_16384": legacy_verify.get("trit_mismatch_16384_fasm_decode"),
        "physical_ok": legacy_verify.get("ok"),
        "method": "patch_parent_fasm_from_donor_coefficients(parent T16, donor full-route fasm)",
    }
    row["template_update"] = {
        "wall_s": template_wall,
        "encode_wall_s": enc_wall,
        "patch_fasm_wall_s": patch_wall,
        "trit_mismatch_16384": tmpl_mm,
        "coefficient_map_matches_legacy": maps_match,
        "method": "independent logical encode + template site map (no donor routed.json in encode)",
        "routed_json_encode": use_routed,
    }
    row["equivalent_verified_outputs"] = bool(
        maps_match
        and legacy_verify.get("ok")
        and coeff_ok
        and noninit_placement_kv_equal(parent / "routed.fasm", legacy_fasm)
        and noninit_placement_kv_equal(parent / "routed.fasm", template_fasm)
    )
    row["status"] = "ok" if row["equivalent_verified_outputs"] else "mismatch"
    return row


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--image", default=TARGET_DEFAULT)
    ap.add_argument("--families", default="lutram")
    ap.add_argument("--ps", default="8,64")
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--out", type=Path, default=COMMITTED / "legacy_vs_template_update.json")
    args = ap.parse_args()
    families = [x.strip() for x in args.families.split(",") if x.strip()]
    ps = [int(x) for x in args.ps.split(",") if x.strip()]
    rows = []
    for p in ps:
        for family in families:
            work = ROOT / "results/matched_v2/reuse/legacy_vs_template_work" / f"{family}_P{p}_s{args.seed}"
            work.mkdir(parents=True, exist_ok=True)
            rows.append(
                compare_one(family=family, image=args.image, p=p, seed=args.seed, work=work)
            )
    doc = {
        "schema": "matched_v2_legacy_vs_template_v1",
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "image": args.image,
        "template_parent": f"bound_wp02_0a5d430 @ {WP02_ACCEPTANCE_SHA}",
        "note": (
            "Same logical oracle words (emit_cell, no donor routed.json). "
            "Legacy uses donor B2Q routed.fasm coefficient map; template encodes from words + parent template."
        ),
        "rows": rows,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(args.out), "rows": len(rows)}, indent=2))
    ok = all(r.get("status") == "ok" for r in rows)
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())