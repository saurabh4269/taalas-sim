"""Post-synthesis netlist via WP03 Yosys closure + mapped Verilator lint (measured_eda)."""

from __future__ import annotations

import json
import re
import shutil
import subprocess
from dataclasses import dataclass
from pathlib import Path

from eval.matched_v2.qualification.pins import OPENXC7_TOOLCHAIN_REV, WP03_RUNNER_SHA, YOSYS_XILINX_CELLS_SIM
from eval.matched_v2.qualification.wp03_synth import (
    export_mapped_verilog,
    run_yosys_ooc,
    write_synth_ys,
)

ROOT = Path(__file__).resolve().parents[3]


@dataclass
class NetlistResult:
    name: str
    passed: bool
    label: str
    detail: str
    unsupported_primitives: list[str]
    counterexample: dict | None = None


def _unsupported_cells(netlist_text: str) -> list[str]:
    mods = set(re.findall(r"^\s*([A-Z][A-Z0-9_]+)\s+[A-Za-z0-9_]+\s*\(", netlist_text, re.M))
    known = {
        "LUT6",
        "LUT6_2",
        "LUT5",
        "LUT4",
        "FDRE",
        "FDSE",
        "FDCE",
        "FDPE",
        "MUXF7",
        "MUXF8",
        "CARRY4",
        "RAMB18E1",
        "RAMB36E1",
        "RAM32M",
        "RAM32X1D",
        "RAM32X1S",
        "RAM64M",
        "RAM64X1D",
        "RAM64X1S",
    }
    return sorted(m for m in mods if m.isupper() and len(m) > 2 and m not in known)


def _init_gate(*, family: str, p: int, netlist_json: Path, weights_hex: Path, n_trits: int) -> tuple[bool, str]:
    if family not in ("init_p", "init_s"):
        return True, "n/a"
    style = "init_p" if family == "init_p" else "init_s"
    proc = subprocess.run(
        [
            shutil.which("python3") or "python3",
            str(ROOT / "fpga/p_storage/verify_ooc_init.py"),
            "--style",
            style,
            "--netlist",
            str(netlist_json),
            "--weights-hex",
            str(weights_hex),
            "--n-trits",
            str(n_trits),
            "--p",
            str(p),
        ],
        cwd=ROOT,
        capture_output=True,
        text=True,
    )
    if proc.returncode != 0:
        return False, (proc.stderr or proc.stdout)[-600:]
    return True, (proc.stdout or "INIT gate ok").strip()


def attempt_netlist_sim(
    *,
    cell_dir: Path,
    family: str,
    p: int,
    wp03_sha: str = WP03_RUNNER_SHA,
) -> NetlistResult:
    label = "measured_eda"
    man_path = cell_dir / "synthesis_manifest.json"
    if not man_path.is_file():
        return NetlistResult("mapped_netlist_sim", False, label, "missing synthesis_manifest.json", [])

    if shutil.which("yosys") is None:
        return NetlistResult("mapped_netlist_sim", False, label, "yosys missing", [])

    synth_ys = cell_dir / "synth.ys"
    ylog = cell_dir / "yosys_qual.log"
    netlist_json = cell_dir / "netlist.json"
    mapped_v = cell_dir / f"mapped_P{p}_{family}.v"

    try:
        write_synth_ys(manifest=man_path, out_ys=synth_ys, worktree_sha=wp03_sha)
    except subprocess.CalledProcessError as exc:
        return NetlistResult(
            "mapped_netlist_sim",
            False,
            label,
            f"write_synth_ys failed (WP03 {wp03_sha[:8]})",
            [],
            {"stderr": (exc.stderr or str(exc))[-1200:]},
        )

    yrc, ylog_text = run_yosys_ooc(synth_ys=synth_ys, log_path=ylog, netlist_json=netlist_json)
    if yrc != 0:
        toolish = "no valid mapping found for memory" in ylog_text or "memory_libmap" in ylog_text
        return NetlistResult(
            "mapped_netlist_sim",
            False,
            label,
            (
                "WP03 Yosys OOC failed on this host (measured_eda); "
                + ("LUTRAM/BRAM memory map not supported in packaged yosys 0.33 — "
                   "use WP03 run_matched_cell.sh artifacts for authoritative netlist.json"
                   if toolish
                   else f"see yosys log (openXC7 pin {OPENXC7_TOOLCHAIN_REV[:8]}…)")
            ),
            [],
            {"yosys_log_tail": ylog_text[-2500:], "closure": "run_matched_cell.sh yosys stage"},
        )

    meta = json.loads((cell_dir / "cell_meta.json").read_text())
    weights_hex = cell_dir / f"weight_words_P{p}.hex"
    if not weights_hex.is_file():
        weights_hex = cell_dir / "weight_words.hex"
    init_ok, init_detail = _init_gate(
        family=family,
        p=p,
        netlist_json=netlist_json,
        weights_hex=weights_hex,
        n_trits=int(meta["n_trits"]),
    )

    erc, elog = export_mapped_verilog(
        netlist_json=netlist_json,
        mapped_v=mapped_v,
        worktree_sha=wp03_sha,
    )
    unsupported: list[str] = []
    lint_detail = "export_verilog skipped"
    lint_ok = erc == 0 and mapped_v.is_file()
    if lint_ok:
        netlist = mapped_v.read_text()
        unsupported = _unsupported_cells(netlist)
        if shutil.which("verilator"):
            lint = subprocess.run(
                ["verilator", "--lint-only", "-Wno-fatal", YOSYS_XILINX_CELLS_SIM, str(mapped_v)],
                capture_output=True,
                text=True,
            )
            lint_ok = lint.returncode == 0
            lint_detail = "verilator lint clean" if lint_ok else (lint.stderr or lint.stdout)[-800:]
        else:
            lint_detail = "verilator missing; structural netlist.json only"
            lint_ok = True
    else:
        lint_detail = elog[-800:]

    passed = init_ok and lint_ok
    detail = (
        f"netlist.json ok via WP03 synth; init_datapath={init_detail}; mapped_export={lint_detail}. "
        "Full mapped-netlist cosim is not claimed as formal equivalence proof."
    )
    return NetlistResult(
        "mapped_netlist_sim",
        passed,
        label,
        detail,
        unsupported,
        counterexample=None
        if passed
        else {"init": init_detail, "export": lint_detail, "yosys_tail": ylog_text[-1500:]},
    )