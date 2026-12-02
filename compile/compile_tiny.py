"""Compile the tiny checkpoint into an 8-bit Ankhdjet design bundle.

The ``ankhdjet compile`` CLI hardcodes 4-bit activations and only accepts
a Hugging Face repo id. This script calls ``emit_design_bundle`` directly
with ``act_w=8`` and ``acc_w=16``, and points the loader at
``model/checkpoint``.
"""

from __future__ import annotations

import hashlib
import json
import sys
import warnings
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from compile.hf_local import patch_local_repo
from model.arch import ACC_W, ACT_W, MACRO_COLS, MACRO_ROWS, ternary_weight_count

CKPT = ROOT / "model" / "checkpoint"
OUT = ROOT / "runs" / "tiny" / "bundle"
RESULT = ROOT / "results" / "compile_tiny.json"
PIN = "b9e364327afff441051560daf61434af6e3d95b2"


def main() -> None:
    if not (CKPT / "model.safetensors").is_file():
        raise SystemExit(f"missing {CKPT}; run model/train.py first")

    patch_local_repo(CKPT)
    from importlib.metadata import version as pkg_version

    from ankhdjet.backend.bundle import emit_design_bundle
    from ankhdjet.frontend.hf import load_weights

    with warnings.catch_warnings(record=True) as caught:
        warnings.simplefilter("always")
        model, _arch, scales = load_weights("local/tiny-ternary", progress=False)
    notes = [str(w.message) for w in caught]
    print(f"loaded {model.total_ternary_weights():,} ternary values "
          f"(includes the tied lm_head placeholder)")

    if OUT.exists():
        # A previous bundle's memh paths are part of the RTL. Replace it.
        import shutil
        shutil.rmtree(OUT)

    res = emit_design_bundle(
        model,
        OUT,
        macro_rows=MACRO_ROWS,
        macro_cols=MACRO_COLS,
        act_w=ACT_W,
        acc_w=ACC_W,
        emit_rtl=True,
        skip_layers=("lm_head",),
        jobs=2,
        pdk="sky130",
        harden=False,
    )
    masks = res["masks"]
    bundle = res["bundle"]
    totals = masks["totals"]
    expected = ternary_weight_count()
    if totals["weights"] != expected:
        raise SystemExit(f"mask weights {totals['weights']} != {expected}")
    if totals["padded"] != 0:
        raise SystemExit(f"tiling padded {totals['padded']} positions; 64x32 should divide evenly")
    if totals["macros"] != 320:
        raise SystemExit(f"expected 320 macros, got {totals['macros']}")
    if bundle["act_w"] != 8 or bundle["acc_w"] != 16:
        raise SystemExit(f"bundle activation width {bundle['act_w']}, accumulator {bundle['acc_w']}")

    chunk = OUT / "b0_down" / "r0_c0.wmat"
    digest = hashlib.sha256(chunk.read_bytes()).hexdigest()
    report = {
        "ankhdjet_version": pkg_version("ankhdjet"),
        "ankhdjet_pin": PIN,
        "checkpoint": str(CKPT.relative_to(ROOT)),
        "bundle": str(OUT.relative_to(ROOT)),
        "act_w": bundle["act_w"],
        "acc_w": bundle["acc_w"],
        "macro_rows": MACRO_ROWS,
        "macro_cols": MACRO_COLS,
        "totals": totals,
        "layers": [
            {"name": row["layer"], "n": row["n"], "m": row["m"],
             "grid_r": row["grid_r"], "grid_c": row["grid_c"]}
            for row in bundle["layers"]
        ],
        "off_fabric": masks.get("off_fabric", []),
        "loader_warnings": notes,
        "scale_count": len(scales),
        "representative_wmat": {
            "path": str(chunk.relative_to(ROOT)),
            "sha256": digest,
            "note": "first 64x32 chunk of block 0 down_proj; the tile mask program",
        },
    }
    RESULT.parent.mkdir(parents=True, exist_ok=True)
    RESULT.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({k: report[k] for k in ("totals", "act_w", "acc_w")}, indent=2))
    print(f"wrote {RESULT}")


if __name__ == "__main__":
    main()
