#!/usr/bin/env python3
"""Campaign wall-time estimates from measured per-cell seconds (planning only)."""

from __future__ import annotations

import math
from typing import Any

from fpga.matched_v2.runner.cell import CellSpec


def estimate_wall_time(
    cells: list[CellSpec],
    *,
    seconds_per_cell: float,
    vm_count: int = 1,
) -> dict[str, Any]:
    n = len(cells)
    vm_count = max(1, int(vm_count))
    sequential_s = n * seconds_per_cell
    parallel_s = sequential_s / vm_count
    return {
        "cell_count": n,
        "seconds_per_cell_assumed": seconds_per_cell,
        "sequential_one_vm_wall_s": sequential_s,
        "sequential_one_vm_wall_h": round(sequential_s / 3600.0, 3),
        "vm_count": vm_count,
        "ideal_parallel_wall_s": parallel_s,
        "ideal_parallel_wall_h": round(parallel_s / 3600.0, 3),
        "cells_per_vm_even_split": math.ceil(n / vm_count) if n else 0,
    }