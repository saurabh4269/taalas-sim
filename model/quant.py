"""Activation quant rules shared by QAT, export inference, and the integer reference."""

from __future__ import annotations

import numpy as np
import torch

from model.arch import ACT_MAX


def act_quant_np(x: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Per-token symmetric int8; matches ``model.reference.act_quant``."""
    x = np.asarray(x, dtype=np.float64)
    amax = np.max(np.abs(x), axis=-1, keepdims=True)
    amax = np.maximum(amax, 1e-5)
    scale = ACT_MAX / amax
    q = np.clip(np.rint(x * scale), -ACT_MAX, ACT_MAX).astype(np.int32)
    return q, scale


def act_quant_torch(x: torch.Tensor) -> tuple[torch.Tensor, torch.Tensor]:
    """Same rule as ``act_quant_np`` (numpy ``rint``) on the last dimension."""
    q_np, scale_np = act_quant_np(x.detach().double().cpu().numpy())
    q = torch.from_numpy(q_np).to(device=x.device, dtype=x.dtype)
    scale = torch.from_numpy(scale_np).to(device=x.device, dtype=x.dtype)
    return q, scale


def act_quant_ste(x: torch.Tensor) -> torch.Tensor:
    """Fake-quant activations for BitLinear (STE dequant back to float)."""
    q, scale = act_quant_torch(x)
    xq = q.to(x.dtype) / scale
    return x + (xq - x).detach()