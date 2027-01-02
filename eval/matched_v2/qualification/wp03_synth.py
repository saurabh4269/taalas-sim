"""WP03-aligned OOC Yosys synthesis (measured_eda), vendored from WP03 fda3e11."""

from __future__ import annotations

import json
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
QUAL = Path(__file__).resolve().parent

_NIX_YOSYS = Path("/home/ubuntu/taalas-ws/yosys-nix/bin/yosys")


def qual_tool_env() -> dict[str, str]:
    """Prefer Nix Yosys 0.72+ for MEMORY_LIBMAP (Debian 0.33 lacks dist mapping)."""
    env = dict(os.environ)
    prep = str(ROOT)
    env["PYTHONPATH"] = prep + os.pathsep + env.get("PYTHONPATH", "")
    if _NIX_YOSYS.is_file():
        ys_root = _NIX_YOSYS.parent.parent
        env["PATH"] = f"{_NIX_YOSYS.parent}:{env.get('PATH', '')}"
        env["YOSYS_DATDIR"] = str(ys_root / "share" / "yosys")
        env["YOSYS_XILINX_CELLS"] = str(ys_root / "share" / "yosys" / "xilinx" / "cells_sim.v")
        xtra = ys_root / "share" / "yosys" / "xilinx" / "cells_xtra.v"
        if xtra.is_file():
            env["YOSYS_XILINX_CELLS_XTRA"] = str(xtra)
    return env


def ensure_wp03_worktree(sha: str) -> Path:
    """Detached worktree at pinned WP03 (includes WP02 hex-path fix for synthesis)."""
    wt = ROOT / "runs" / "matched_v2" / "wp03_worktree"
    if (wt / "fpga/matched_v2/generator/write_synth_ys.py").is_file():
        return wt
    wt.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        ["git", "-C", str(ROOT), "worktree", "add", "--detach", str(wt), sha],
        check=True,
        capture_output=True,
        text=True,
    )
    return wt


def _wp03_env(worktree: Path) -> dict[str, str]:
    env = dict(os.environ)
    prep = str(worktree)
    env["PYTHONPATH"] = prep + os.pathsep + env.get("PYTHONPATH", "")
    return env


def patch_absolute_word_hex(out_dir: Path, p: int) -> None:
    """Mirror WP03 emit_cell L47–50 / matched_weight_storage readmemh closure."""
    hex_path = (out_dir / f"weight_words_P{p}.hex").resolve()
    (out_dir / "word_hex.svh").write_text(
        f'`define MATCHED_V2_WORD_HEX "{hex_path.as_posix()}"\n'
    )


def manifest_wp03_rtl_paths(man: dict, worktree: Path) -> dict:
    """Point matched_v2 RTL at WP03 worktree (absolute `include word_hex.svh`)."""
    out = dict(man)
    rtl: list[str] = []
    for entry in man["rtl"]:
        p = Path(entry)
        if p.name in {"matched_weight_storage.sv", "matched_weight_unit.sv"}:
            rtl.append(str((worktree / "fpga/matched_v2/rtl" / p.name).resolve()))
        else:
            rtl.append(str(p))
    out["rtl"] = rtl
    gen = [p for p in man["generated"] if Path(p).suffix.lower() in {".sv", ".v"}]
    out["generated"] = gen
    return out


def emit_cell_wp03_closure(
    *,
    worktree_sha: str,
    wp02_sha: str,
    image: str,
    p: int,
    family: str,
    out_dir: Path,
) -> Path:
    """Generate cell using WP03 emit_cell (absolute MATCHED_V2_WORD_HEX)."""
    wt = ensure_wp03_worktree(worktree_sha)
    out_dir = out_dir.resolve()
    out_dir.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        [
            sys.executable,
            "-m",
            "fpga.matched_v2.generator.generate",
            "--image",
            image,
            "--p",
            str(p),
            "--family",
            family,
            "--out-dir",
            str(out_dir),
            "--source-commit",
            wp02_sha,
        ],
        cwd=ROOT,
        env=_wp03_env(wt),
        check=True,
    )
    patch_absolute_word_hex(out_dir, p)
    return out_dir


def write_synth_ys(*, manifest: Path, out_ys: Path, worktree_sha: str) -> None:
    wt = ensure_wp03_worktree(worktree_sha)
    man = json.loads(manifest.read_text())
    man = manifest_wp03_rtl_paths(man, wt)
    patched = manifest.parent / "synthesis_manifest_wp03.json"
    patched.write_text(json.dumps(man, indent=2) + "\n")
    synth_py = wt / "fpga/matched_v2/generator/write_synth_ys.py"
    subprocess.run(
        [
            sys.executable,
            str(synth_py),
            "--manifest",
            str(patched.resolve()),
            "--out",
            str(out_ys.resolve()),
        ],
        cwd=wt,
        env=_wp03_env(wt),
        check=True,
    )


def run_yosys_ooc(*, synth_ys: Path, log_path: Path, netlist_json: Path) -> tuple[int, str]:
    if not synth_ys.is_file():
        return 2, f"missing {synth_ys}"
    synth_ys = synth_ys.resolve()
    out_dir = synth_ys.parent
    log_path = log_path.resolve()
    netlist_json = netlist_json.resolve()
    yosys_bin = "yosys"
    if _NIX_YOSYS.is_file():
        yosys_bin = str(_NIX_YOSYS)
    proc = subprocess.run(
        [yosys_bin, "-l", str(log_path), "-s", str(synth_ys)],
        cwd=out_dir,
        env=qual_tool_env(),
        capture_output=True,
        text=True,
    )
    log = (proc.stderr or "") + (proc.stdout or "")
    if proc.returncode != 0:
        return proc.returncode, log
    if not netlist_json.is_file():
        return 1, log + f"\nmissing {netlist_json}"
    return 0, log


def export_mapped_verilog(*, netlist_json: Path, mapped_v: Path, worktree_sha: str) -> tuple[int, str]:
    """Second-pass write_verilog from structural JSON for Verilator cosim."""
    ensure_wp03_worktree(worktree_sha)
    from eval.matched_v2.qualification.xilinx_sim_libs import resolve_xilinx_cells

    cells_sim, cells_xtra = resolve_xilinx_cells()
    lib = f"read_verilog -lib {cells_sim.resolve()}\n"
    if cells_xtra is not None:
        lib += f"read_verilog -lib {cells_xtra.resolve()}\n"
    script = f"""{lib}
read_json {netlist_json.resolve()}
write_verilog {mapped_v.resolve()}
"""
    ys = mapped_v.parent / "export_mapped.ys"
    ys.write_text(script)
    yosys_bin = str(_NIX_YOSYS) if _NIX_YOSYS.is_file() else "yosys"
    proc = subprocess.run(
        [yosys_bin, "-q", str(ys)],
        cwd=mapped_v.parent,
        env=qual_tool_env(),
        capture_output=True,
        text=True,
    )
    return proc.returncode, (proc.stderr or "") + (proc.stdout or "")


def synth_manifest_summary(manifest: Path) -> dict:
    return json.loads(manifest.read_text())