"""Pinned upstream inputs for WP05 (read-only merges)."""

from __future__ import annotations

WP01_ORACLE_SHA = "d40d40bd263a1edebeeafb7a818b22b64e315f20"
WP02_RTL_SHA = "a2707890601b85bfd9ed3d2ec113faa1e48fdaf1"
WP03_RUNNER_SHA = "fda3e11eb86a0b6cc8ac6129f098693903f9b9a9"
WP05_BASE_SHA = "e0d34505ea9853bd16bb12bd456c32ce278e00d8"

HISTORICAL_EXACT_PATH_PR = 140
HISTORICAL_EXACT_PATH_BRANCH = "cursor/equivalence-exact-path-5dfd"

OPENXC7_TOOLCHAIN_REV = "68a64b2137d6229599ae149f43c8dfa43235cd26"
YOSYS_XILINX_CELLS_SIM = "/usr/share/yosys/xilinx/cells_sim.v"

FAMILIES = ("lutram", "bram", "init_p", "init_s", "logic")
WIDTHS = (8, 16, 32, 64)
PRIMARY_IMAGE = "t16"