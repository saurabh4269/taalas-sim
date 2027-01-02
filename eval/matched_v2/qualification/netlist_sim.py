"""Post-synthesis mapped-netlist Verilator cosim (simulated post-synthesis)."""

from __future__ import annotations

import json
import re
import shutil
import subprocess
from dataclasses import dataclass
from pathlib import Path

from eval.matched_v2.qualification.post_synth_netlist_cosim import (
    POST_SYNTH_LABEL,
    run_post_synth_suite,
)
from eval.matched_v2.qualification.pins import OPENXC7_TOOLCHAIN_REV, WP03_RUNNER_SHA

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
    full: bool = True,
) -> NetlistResult:
    label = POST_SYNTH_LABEL
    if not (cell_dir / "synthesis_manifest.json").is_file():
        return NetlistResult("mapped_netlist_sim", False, label, "missing synthesis_manifest.json", [])

    if shutil.which("verilator") is None:
        return NetlistResult("mapped_netlist_sim", False, label, "verilator missing", [])

    try:
        suite = run_post_synth_suite(
            cell_dir=cell_dir,
            family=family,
            p=p,
            full=full,
            negative=True,
            wp03_sha=wp03_sha,
        )
    except Exception as exc:  # noqa: BLE001
        return NetlistResult(
            "mapped_netlist_sim",
            False,
            label,
            str(exc)[-800:],
            [],
            {"exception": str(exc)},
        )

    man_path = cell_dir / "synthesis_manifest.json"
    netlist_json = cell_dir / "netlist.json"
    meta = json.loads((cell_dir / "cell_meta.json").read_text())
    weights_hex = cell_dir / f"weight_words_P{p}.hex"
    if not weights_hex.is_file():
        weights_hex = cell_dir / "weight_words.hex"
    init_detail = "n/a"
    if netlist_json.is_file() and family in ("init_p", "init_s"):
        init_ok, init_detail = _init_gate(
            family=family,
            p=p,
            netlist_json=netlist_json,
            weights_hex=weights_hex,
            n_trits=int(meta["n_trits"]),
        )
        if not init_ok:
            suite.passed = False
            suite.counterexample = suite.counterexample or {}
            suite.counterexample["init_gate"] = init_detail

    unsupported: list[str] = []
    mapped = cell_dir / "synth.v"
    if mapped.is_file():
        unsupported = _unsupported_cells(mapped.read_text())

    detail = (
        f"{suite.detail}; openXC7 pin {OPENXC7_TOOLCHAIN_REV[:8]}…; "
        f"bram_models={suite.bram_sim_model if family == 'bram' else 'n/a'}"
    )
    return NetlistResult(
        "mapped_netlist_sim",
        suite.passed,
        label,
        detail,
        unsupported,
        counterexample=suite.counterexample,
    )