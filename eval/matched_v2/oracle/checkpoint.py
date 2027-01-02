"""Decode b{l}_{suffix} projections from safetensors into W[i,j] int8 trits."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

import numpy as np
from safetensors import safe_open

from eval.matched_v2.oracle.codec import trit_to_code

# output-input orientation: W[i,j], i = input row, j = output column


@dataclass(frozen=True)
class ProjectionMatrix:
    name: str
    layer: int
    suffix: str
    i_dim: int
    j_dim: int
    weights: np.ndarray  # (I, J) int8 in {-1,0,1}
    scale: float

    @property
    def n_trits(self) -> int:
        return int(self.weights.shape[0] * self.weights.shape[1])


def _decode_stored_tensor(stored: np.ndarray) -> tuple[np.ndarray, float]:
    x = np.asarray(stored, dtype=np.float64)
    if not np.all(np.isfinite(x)):
        raise ValueError("nonfinite projection values")
    u = float(np.max(np.abs(x)))
    if u <= 0:
        raise ValueError("projection scale must be positive")
    uniq = set(float(v) for v in np.unique(x))
    allowed = {0.0, u, -u}
    if not uniq.issubset(allowed):
        raise ValueError(f"not ternary: {sorted(uniq)[:8]}")
    out_in, j = stored.shape
    matrix = np.zeros((j, out_in), dtype=np.int8)
    for row in range(j):
        for col in range(out_in):
            v = float(stored[row, col])
            if v == 0.0:
                matrix[row, col] = 0
            elif v == u:
                matrix[row, col] = 1
            elif v == -u:
                matrix[row, col] = -1
            else:
                raise ValueError("ternary decode failure")
    return np.ascontiguousarray(matrix.T, dtype=np.int8), u


def load_projection(
    ckpt_dir: str | Path,
    *,
    layer: int,
    suffix: str,
    module_path: str,
    n_in: int,
    n_out: int,
) -> ProjectionMatrix:
    root = Path(ckpt_dir)
    key = f"model.layers.{layer}.{module_path}.weight"
    with safe_open(root / "model.safetensors", framework="np") as handle:
        stored = np.asarray(handle.get_tensor(key))
        matrix, scale = _decode_stored_tensor(stored)
    if matrix.shape != (n_in, n_out):
        raise ValueError(f"{key}: shape {matrix.shape} expected {(n_in, n_out)}")
    name = f"b{layer}_{suffix}"
    return ProjectionMatrix(
        name=name,
        layer=layer,
        suffix=suffix,
        i_dim=n_in,
        j_dim=n_out,
        weights=matrix,
        scale=scale,
    )


def load_t16_b0_q(ckpt_dir: str | Path) -> ProjectionMatrix:
    return load_projection(
        ckpt_dir, layer=0, suffix="q", module_path="self_attn.q_proj", n_in=128, n_out=128
    )


def load_pr16_b1_q(ckpt_dir: str | Path) -> ProjectionMatrix:
    return load_projection(
        ckpt_dir, layer=1, suffix="q", module_path="self_attn.q_proj", n_in=128, n_out=128
    )


def load_b2_q(ckpt_dir: str | Path) -> ProjectionMatrix:
    return load_projection(
        ckpt_dir, layer=2, suffix="q", module_path="self_attn.q_proj", n_in=128, n_out=128
    )


def load_wp01_projection(image: str, ckpt_dir: str | Path) -> ProjectionMatrix:
    """WP01 checkpoint slice for matched image id (t16 or pr16)."""
    key = image.strip().lower()
    if key == "t16":
        return load_t16_b0_q(ckpt_dir)
    if key == "pr16":
        return load_pr16_b1_q(ckpt_dir)
    raise ValueError(f"unknown WP01 image {image!r}")


def linear_code_stream(pw: ProjectionMatrix) -> list[int]:
    i_dim, j_dim = pw.weights.shape
    out: list[int] = []
    for i in range(i_dim):
        for j in range(j_dim):
            out.append(trit_to_code(int(pw.weights[i, j])))
    return out