"""Stage-wise export / QAT parity diagnostics (Codex round-2 section 5)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
import torch

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from model.arch import D_MODEL, HEAD_DIM, N_HEADS, N_LAYERS, INTERMEDIATE, ir_name
from model.checkpoint_hash import checkpoint_manifest
from model.export_infer import load_ternary_lm_exported
from model.reference import TinyModel, act_quant
from model.train import TernaryLM, load_ternary_lm_latent
from model.val_windows import load_manifest


def _top_two_margin(logits: np.ndarray) -> dict:
    row = np.asarray(logits, dtype=np.float64)
    order = np.argsort(-row)
    i0, i1 = int(order[0]), int(order[1])
    return {
        "top1": i0,
        "top2": i1,
        "margin": float(row[i0] - row[i1]),
        "top1_logit": float(row[i0]),
    }


def _qat_stages(model: TernaryLM, ids: list[int]) -> dict:
    """Record hidden states after each named stage for token index -1."""
    model.eval()
    tokens = torch.tensor([ids], dtype=torch.long)
    with torch.no_grad():
        x = model.embed(tokens)
        stages: dict[str, np.ndarray] = {"embed": x[0, -1].double().numpy()}
        b, t, _d = x.shape
        for block_index, block in enumerate(model.blocks):
            h = block.input_norm(x)
            q = block.q(h).view(b, t, N_HEADS, HEAD_DIM)
            k = block.k(h).view(b, t, N_HEADS, HEAD_DIM)
            v = block.v(h).view(b, t, N_HEADS, HEAD_DIM)
            stages[f"b{block_index}_after_q"] = q[0, -1].reshape(-1).double().numpy()
            scores = torch.einsum("bthd,bshd->bhts", q, k) / (HEAD_DIM ** 0.5)
            causal = torch.triu(torch.full((t, t), float("-inf")), diagonal=1)
            prob = torch.softmax(scores + causal[None, None], dim=-1)
            attn = torch.einsum("bhts,bshd->bthd", prob, v).reshape(b, t, D_MODEL)
            attn = block.attn_sub(attn)
            x = x + block.o(attn)
            stages[f"b{block_index}_after_attn"] = x[0, -1].double().numpy()
            h = block.post_norm(x)
            gate = block.gate(h)
            up = block.up(h)
            act = torch.square(torch.clamp(gate, min=0.0)) * up
            act = block.ffn_sub(act)
            x = x + block.down(act)
            stages[f"b{block_index}_after_ffn"] = x[0, -1].double().numpy()
        x = model.final_norm(x)
        logits = torch.nn.functional.linear(x, model.embed.weight)[0, -1]
        stages["logits"] = logits.double().numpy()
    return stages


def _ref_stages(ref: TinyModel, ids: list[int]) -> dict:
    ref.reset_cache()
    stages: dict[str, np.ndarray] = {}
    for i, tok in enumerate(ids):
        logits = ref.step(int(tok), i)
    x = ref.embed[np.asarray(ids, dtype=np.int64)]
    stages["embed"] = x[-1].copy()
    pos = np.arange(len(ids))
    from model.reference import apply_rope, causal_attention, rms_norm

    for block in range(N_LAYERS):
        h = rms_norm(x, ref.block_norms[block]["in"], ref.eps)
        q = ref.bitlinear(h, ir_name(block, "q")).reshape(len(ids), N_HEADS, HEAD_DIM)
        k = ref.bitlinear(h, ir_name(block, "k")).reshape(len(ids), N_HEADS, HEAD_DIM)
        v = ref.bitlinear(h, ir_name(block, "v")).reshape(len(ids), N_HEADS, HEAD_DIM)
        q, k = apply_rope(q, k, pos, ref.theta)
        attn = causal_attention(q, k, v).reshape(len(ids), D_MODEL)
        attn = rms_norm(attn, ref.block_norms[block]["attn_sub"], ref.eps)
        x = x + ref.bitlinear(attn, ir_name(block, "o"))
        stages[f"b{block}_after_attn"] = x[-1].copy()
        h = rms_norm(x, ref.block_norms[block]["post"], ref.eps)
        gate = ref.bitlinear(h, ir_name(block, "gate"))
        up = ref.bitlinear(h, ir_name(block, "up"))
        act = np.square(np.maximum(gate, 0.0)) * up
        act = rms_norm(act, ref.block_norms[block]["ffn_sub"], ref.eps)
        x = x + ref.bitlinear(act, ir_name(block, "down"))
        stages[f"b{block}_after_ffn"] = x[-1].copy()
    from model.reference import rms_norm

    x = rms_norm(x, ref.final_norm, ref.eps)
    stages["logits"] = (x @ ref.embed.T)[-1].copy()
    return stages


def first_divergent_stage(
    stages_a: dict[str, np.ndarray],
    stages_b: dict[str, np.ndarray],
    *,
    rtol: float = 1e-4,
    atol: float = 1e-5,
) -> dict:
    order = ["embed"] + [f"b{i}_after_attn" for i in range(N_LAYERS)] + [f"b{i}_after_ffn" for i in range(N_LAYERS)] + ["logits"]
    for key in order:
        if key not in stages_a or key not in stages_b:
            continue
        a = stages_a[key]
        b = stages_b[key]
        if not np.allclose(a, b, rtol=rtol, atol=atol):
            return {
                "stage": key,
                "max_abs": float(np.max(np.abs(a - b))),
                "argmax_match": bool(np.argmax(a) == np.argmax(b)) if key == "logits" else None,
            }
    return {"stage": None, "max_abs": 0.0}


def build_export_diagnostic(ckpt_dir: Path | None = None) -> dict:
    ckpt = Path(ckpt_dir or ROOT / "model" / "checkpoint")
    manifest = load_manifest()
    window = next(w for w in manifest["windows"] if w["length"] == 96)
    ids = window["token_ids"]
    ref = TinyModel.from_checkpoint(ckpt)

    latent = load_ternary_lm_latent(ckpt)
    exported = load_ternary_lm_exported(ckpt)

    with torch.no_grad():
        qat_logits = latent(torch.tensor([ids]))[0].numpy()
        exp_logits = exported(torch.tensor([ids]))[0].numpy()
    int_logits = ref.forward(ids)

    agree_qat = float(np.mean(np.argmax(qat_logits, -1) == np.argmax(int_logits, -1)))
    agree_exp = float(np.mean(np.argmax(exp_logits, -1) == np.argmax(int_logits, -1)))
    agree_live_export_meta = None
    tmeta = ckpt / "train_meta.json"
    if tmeta.is_file():
        agree_live_export_meta = json.loads(tmeta.read_text()).get("export_parity", {})

    divergent: list[dict] = []
    mismatch_idx = [i for i in range(len(ids)) if np.argmax(qat_logits[i]) != np.argmax(int_logits[i])]
    margins = [_top_two_margin(qat_logits[i]) for i in mismatch_idx[:12]]

    qat_last = _qat_stages(latent, ids)
    ref_last = _ref_stages(ref, ids)
    stage_hit = first_divergent_stage(qat_last, ref_last)

    reload_scale_ratios = []
    for block in latent.blocks:
        for mod in block.proj.values():
            w = mod.weight.detach()
            scale_new = w.abs().mean().clamp(min=1e-8)
            scale_exp = mod.export_weight().abs().mean().clamp(min=1e-8)
            reload_scale_ratios.append(float((scale_new / scale_exp).item()))

    return {
        "checkpoint": checkpoint_manifest(ckpt),
        "window": {k: v for k, v in window.items() if k != "token_ids"},
        "token_count": len(ids),
        "token_ids_sha256": __import__("hashlib").sha256(np.asarray(ids, dtype=np.int32).tobytes()).hexdigest(),
        "live_qat_vs_integer": {
            "argmax_agree": agree_qat,
            "max_abs_logit": float(np.max(np.abs(qat_logits - int_logits))),
            "mismatch_positions": mismatch_idx,
            "top_two_margins_at_mismatches": margins,
        },
        "exported_torch_vs_integer": {
            "argmax_agree": agree_exp,
            "max_abs_logit": float(np.max(np.abs(exp_logits - int_logits))),
        },
        "reload_scale_effective_over_exported": {
            "min": min(reload_scale_ratios),
            "max": max(reload_scale_ratios),
            "per_layer_mean": float(np.mean(reload_scale_ratios)),
        },
        "last_token_stage_divergence_qat_vs_ref": stage_hit,
        "saved_export_parity_meta": agree_live_export_meta,
    }


def main() -> None:
    out = ROOT / "results" / "export_diagnostic.json"
    report = build_export_diagnostic()
    out.write_text(json.dumps(report, indent=2) + "\n")
    print(f"wrote {out}")
    print(
        "qat/int",
        report["live_qat_vs_integer"]["argmax_agree"],
        "exported/int",
        report["exported_torch_vs_integer"]["argmax_agree"],
    )


if __name__ == "__main__":
    main()