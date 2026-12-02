"""Emit mask programs for block 0 of microsoft/bitnet-b1.58-2B-4T.

The full checkpoint is about 1.2 GB and the int8 IR of every layer is
about 2.4 GB. This script streams the seven projections of block 0,
decodes the packed ternary bytes, and emits one design bundle. It does
not claim a bit-exact int16 matrix-vector product: the down projection's
fan-in is 6912, and ``6912 * 127`` does not fit in the 16-bit accumulator
``cirom_grid_ctrl`` uses. The masks are the weight program. A full-fan-in
int8 multiply on that RTL would wrap.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from model.arch import ACC_W, ACT_W, FANIN_LIMIT, MACRO_COLS, MACRO_ROWS

REPO = "microsoft/bitnet-b1.58-2B-4T"
OUT = ROOT / "runs" / "bitnet" / "block0"
RESULT = ROOT / "results" / "compile_bitnet_block0.json"
PIN = "b9e364327afff441051560daf61434af6e3d95b2"


def _decode_stored(raw: np.ndarray) -> tuple[np.ndarray, float, str]:
    from ankhdjet.frontend.hf import decode_group_ternary, decode_ternary

    decoded = decode_ternary(raw)
    if decoded is not None:
        matrix, scale = decoded
        return matrix, float(scale), "decode_ternary"
    grouped = decode_group_ternary(raw)
    if grouped is not None:
        matrix, _scales, group = grouped
        return matrix, 1.0, f"group_ternary_G{group}"
    raise RuntimeError(
        f"block-0 tensor is not ternary (dtype {raw.dtype}, shape {raw.shape})"
    )


def main() -> None:
    import torch
    from huggingface_hub import snapshot_download
    from safetensors import safe_open

    from ankhdjet.backend.bundle import emit_design_bundle
    from ankhdjet.frontend.hf import block_projections, parse_hf_config
    from ankhdjet.frontend.ir import Layer, LayerType, ModelIR, QuantScheme, WeightTensor

    snap = Path(snapshot_download(REPO, allow_patterns=["*.safetensors", "config.json"]))
    cfg = json.loads((snap / "config.json").read_text())
    arch = parse_hf_config(cfg, name="bitnet_b158_2b_block0")
    rows = block_projections(arch, 0)
    files = sorted(snap.glob("*.safetensors"))
    if len(files) != 1:
        raise SystemExit(f"expected one safetensors shard, found {files}")

    layers: list[Layer] = []
    scales: dict[str, float] = {}
    overflows: list[dict] = []
    with safe_open(files[0], framework="pt") as handle:
        keys = set(handle.keys())
        for lname, path, n_in, n_out in rows:
            weight_key = f"{path}.weight"
            if weight_key not in keys:
                raise SystemExit(f"missing {weight_key}")
            tensor = handle.get_tensor(weight_key)
            if tensor.dtype == torch.uint8:
                raw = tensor.cpu().numpy()
            else:
                raw = tensor.detach().to(dtype=torch.float32).cpu().numpy()
            stored, embedded, how = _decode_stored(raw)
            weight = np.ascontiguousarray(stored.T, dtype=np.int8)
            if weight.shape != (n_in, n_out):
                raise SystemExit(
                    f"{lname}: decoded {stored.shape} -> {weight.shape}, "
                    f"config expects {(n_in, n_out)}, raw {raw.shape} {raw.dtype}"
                )
            sibling = 1.0
            scale_key = f"{path}.weight_scale"
            if scale_key in keys:
                scale_tensor = handle.get_tensor(scale_key).flatten()
                sibling = float(scale_tensor[0].detach().to(dtype=torch.float32).item())
            multiplier = embedded / sibling
            scales[lname] = multiplier
            if n_in > FANIN_LIMIT:
                overflows.append({
                    "layer": lname,
                    "fan_in": n_in,
                    "max_column_magnitude": n_in * 127,
                    "int16_limit": 32767,
                    "note": (
                        "A single full-fan-in int8 pass does not fit ACC_W=16. "
                        "The mask program is still emitted. Subcolumn groups of "
                        "64 rows (64*127=8128) fit; this bundle's grid controller "
                        "adds the whole activation in one cycle, so it is not a "
                        "bit-exact int16 multiply for this layer."
                    ),
                })
            layers.append(Layer(
                name=lname,
                layer_type=LayerType.LINEAR,
                weights={"weight": WeightTensor(
                    name="weight", data=weight, scheme=QuantScheme.TERNARY,
                )},
                input_dim=n_in,
                output_dim=n_out,
            ))
            print(f"  {lname}: {weight.shape} via {how}, scale {multiplier:.6g}", flush=True)
            del tensor, raw, stored, weight

    model = ModelIR(name="bitnet_b158_2b_block0", layers=layers)
    if OUT.exists():
        import shutil
        shutil.rmtree(OUT)
    res = emit_design_bundle(
        model, OUT,
        macro_rows=MACRO_ROWS, macro_cols=MACRO_COLS,
        act_w=ACT_W, acc_w=ACC_W,
        emit_rtl=True, skip_layers=(),
        jobs=2, pdk="sky130", harden=False,
    )
    totals = res["masks"]["totals"]
    report = {
        "kind": "representative block, measured emission",
        "repo": REPO,
        "snapshot": snap.name,
        "ankhdjet_pin": PIN,
        "block": 0,
        "act_w": ACT_W,
        "acc_w": ACC_W,
        "macro_rows": MACRO_ROWS,
        "macro_cols": MACRO_COLS,
        "totals": totals,
        "scales": scales,
        "int16_overflow_layers": overflows,
        "bit_exact_int16_mvm": False,
        "why_not_bit_exact": (
            "cirom_grid_ctrl accumulates one unsigned activation per row into "
            f"a signed {ACC_W}-bit register. Fan-in above {FANIN_LIMIT} can "
            "wrap that register for int8 magnitudes. The emitted RTL is the "
            "mask view, not a claim that the 2B down-projection matches int16."
        ),
        "bundle": str(OUT.relative_to(ROOT)),
    }
    RESULT.parent.mkdir(parents=True, exist_ok=True)
    RESULT.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({"totals": totals, "overflow_layers": [o["layer"] for o in overflows]}, indent=2))
    print(f"wrote {RESULT}")


if __name__ == "__main__":
    main()
