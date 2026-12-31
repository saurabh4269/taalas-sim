"""CPU fingerprint helpers for T32 freeze replay CI matrix."""

from __future__ import annotations

import os
import platform
from pathlib import Path
from typing import Any


def _read_cpu_flags() -> list[str]:
    try:
        text = Path("/proc/cpuinfo").read_text()
    except OSError:
        return []
    flags: set[str] = set()
    for line in text.splitlines():
        low = line.lower()
        if low.startswith("flags") or low.startswith("features"):
            _, _, rhs = line.partition(":")
            flags.update(rhs.split())
    return sorted(flags)


def _cpu_model_name() -> str:
    try:
        for line in Path("/proc/cpuinfo").read_text().splitlines():
            if line.lower().startswith("model name"):
                return line.partition(":")[2].strip()
    except OSError:
        pass
    return platform.processor() or "unknown"


def cpu_fingerprint() -> dict[str, Any]:
    flags = _read_cpu_flags()
    fp: dict[str, Any] = {
        "platform": platform.platform(),
        "machine": platform.machine(),
        "processor": _cpu_model_name(),
        "python": platform.python_version(),
        "numpy": None,
        "flags_avx512": any(f.startswith("avx512") for f in flags),
        "flags_avx2": "avx2" in flags,
        "flag_count": len(flags),
        "flags_sample": flags[:24],
        "env_npy_disable_cpu_features": os.environ.get("NPY_DISABLE_CPU_FEATURES"),
        "env_openblas_coretype": os.environ.get("OPENBLAS_CORETYPE"),
    }
    try:
        import numpy as np

        fp["numpy"] = np.__version__
    except Exception as exc:  # noqa: BLE001
        fp["numpy_error"] = str(exc)
    return fp
