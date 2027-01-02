#!/usr/bin/env python3
"""Reconstruct a post-route structural netlist from patched prjxray FASM (measured_eda)."""

from __future__ import annotations

import copy
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Any

from fpga.matched_v2.generator.emit_cell import emit_one_cell
from fpga.matched_v2.reuse.bound_wp02_routes import bound_t16_attempt_dir
from fpga.matched_v2.reuse.decode_words import load_words_hex, trit_mismatch_words
from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm
from fpga.matched_v2.reuse.fasm_mechanism import noninit_placement_kv_equal
from fpga.matched_v2.reuse.fasm_physical_decode import (
    _parse_fasm_literal,
    apply_patched_fasm_to_routed_doc,
)
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed
from fpga.matched_v2.reuse.verified_update_encode import (
    apply_encoded_literals_to_parent_fasm,
    encode_fasm_values_from_words,
)
from fpga.matched_v2.reuse.verified_update_template import (
    extract_template,
    extract_template_cells_only,
    save_template,
)
from fpga.matched_v2.reuse.wp03_runner import WP02_ACCEPTANCE_SHA, run_wp03_single

N_TRITS = 16384
TARGET_IMAGE = "B2Q"


def find_swap_lhs_pair_with_decode_impact(
    *,
    family: str,
    p: int,
    encoded: dict[str, str],
    lhs_to_cell: dict[str, tuple[str, str]],
    template_entries: list[dict[str, Any]],
    parent_doc: dict[str, Any],
    patched_fasm: Path,
    target_words: list[int],
    max_trials: int = 48,
    init_p_cal6: Any = None,
    init_p_cal5: Any = None,
) -> tuple[str, str, int, int, int] | None:
    """Choose swapped pair with distinct INIT where mis-apply moves 16384 decode."""
    candidates: list[tuple[str, str, int, int]] = []
    found = find_distinct_swap_lhs_pair(
        encoded, lhs_to_cell, template_entries=template_entries
    )
    if found:
        candidates.append(found)
    keys = sorted(k for k in lhs_to_cell if k in encoded)
    for i, a in enumerate(keys):
        va = _parse_fasm_literal(encoded[a])
        for b in keys[i + 1 :]:
            if lhs_to_cell[a] == lhs_to_cell[b] or va == _parse_fasm_literal(encoded[b]):
                continue
            candidates.append((a, b, va, _parse_fasm_literal(encoded[b])))
    seen: set[tuple[str, str]] = set()
    trials = 0
    for a, b, va, vb in candidates:
        key = tuple(sorted((a, b)))
        if key in seen:
            continue
        seen.add(key)
        trials += 1
        if trials > max_trials:
            break
        lmap = dict(lhs_to_cell)
        ca, cb = lmap[a], lmap[b]
        lmap[a], lmap[b] = lmap[b], lmap[a]
        merged, _ = _merge_patched_fasm(
            family=family,
            parent_doc=copy.deepcopy(parent_doc),
            patched_fasm=patched_fasm,
            lhs_to_cell=lmap,
            entries=template_entries,
            init_p_cal6=init_p_cal6,
            init_p_cal5=init_p_cal5,
        )
        tmp = patched_fasm.parent / f"_swap_probe_{trials}.json"
        tmp.write_text(json.dumps(merged))
        decoded = read_op_words_from_patched_routed(
            tmp, family=family, p=p, depth_words=len(target_words)
        )
        words = decoded.get("words") or []
        dec_err = decoded.get("error") or decoded.get("decode_error")
        if not words:
            mm = None
        else:
            mm = trit_mismatch_words(
                words[: len(target_words)], target_words, p=p, depth=len(target_words)
            )
        if mm is None or (isinstance(mm, int) and mm > 0):
            return a, b, va, vb, mm if isinstance(mm, int) else -1
    return None


def find_distinct_swap_lhs_pair(
    encoded: dict[str, str],
    lhs_to_cell: dict[str, tuple[str, str]],
    *,
    template_entries: list[dict[str, Any]] | None = None,
) -> tuple[str, str, int, int] | None:
    """Pick two LHS keys whose encoded INIT literals differ (negative-control swap)."""
    slot_by_lhs = {
        e["lhs"]: e.get("slot") or {}
        for e in (template_entries or [])
        if e.get("lhs")
    }
    keys = sorted(k for k in lhs_to_cell if k in encoded)
    for i, a in enumerate(keys):
        va = _parse_fasm_literal(encoded[a])
        ca = lhs_to_cell[a]
        sa = slot_by_lhs.get(a, {})
        for b in keys[i + 1 :]:
            if lhs_to_cell[b] == ca:
                continue
            sb = slot_by_lhs.get(b, {})
            if sa.get("family") == "lutram" and sb.get("family") == "lutram":
                if sa.get("mem_idx") == sb.get("mem_idx"):
                    continue
            vb = _parse_fasm_literal(encoded[b])
            if va != vb:
                return a, b, va, vb
    return None


def try_fasm2bels_pip_or_venv(work: Path) -> dict[str, Any]:
    """Attempt fasm2bels without conda (pip into isolated venv)."""
    venv = work / "fasm2bels_venv"
    py = venv / "bin" / "python"
    if not py.is_file():
        proc = subprocess.run(
            [sys.executable, "-m", "venv", str(venv)],
            capture_output=True,
            text=True,
        )
        if proc.returncode != 0:
            return {
                "label": "derived",
                "status": "venv_failed",
                "error": (proc.stderr or proc.stdout or "")[-2000:],
            }
    for pkg in ("fasm2bels", "rapidwright", "f4pga-xc-fasm2bels"):
        proc = subprocess.run(
            [str(py), "-m", "pip", "install", pkg],
            capture_output=True,
            text=True,
            timeout=180,
        )
        if proc.returncode == 0:
            script = venv / "bin" / "fasm2bels"
            module_py = venv / "bin" / "python"
            if script.is_file():
                return {
                    "label": "derived",
                    "status": "installed",
                    "method": f"pip:{pkg}",
                    "binary": str(script),
                    "invoke": str(script),
                }
            probe = subprocess.run(
                [str(module_py), "-mfasm2bels", "--help"],
                capture_output=True,
                text=True,
                timeout=60,
            )
            if probe.returncode == 0:
                return {
                    "label": "derived",
                    "status": "installed",
                    "method": f"pip:{pkg}",
                    "invoke": f"{module_py} -mfasm2bels",
                    "binary": str(module_py),
                }
    return {
        "label": "derived",
        "status": "pip_unavailable",
        "error": "no pip package provided fasm2bels entry point",
    }


def install_fasm2bels_probe(root: Path | None = None) -> dict[str, Any]:
    """Try pip/venv then source conda build; capture failure for receipts (derived)."""
    log_lines: list[str] = []
    pip_try = try_fasm2bels_pip_or_venv(root or Path("/tmp/fasm2bels_pip"))
    if pip_try.get("status") == "installed":
        return pip_try
    log_lines.append(json.dumps(pip_try))
    if os.environ.get("FASM2BELS_ALLOW_CONDA", "") not in ("1", "true", "yes"):
        return {
            "label": "derived",
            "status": "skipped_conda",
            "pip_attempt": pip_try,
            "error": (
                "conda make env skipped (FASM2BELS_ALLOW_CONDA not set); "
                "pip/venv did not yield fasm2bels"
            ),
        }
    src = root or Path("/tmp/f4pga-xc-fasm2bels")
    if not (src / "README.md").is_file():
        try:
            subprocess.run(
                [
                    "git",
                    "clone",
                    "--depth",
                    "1",
                    "https://github.com/chipsalliance/f4pga-xc-fasm2bels.git",
                    str(src),
                ],
                check=True,
                capture_output=True,
                text=True,
            )
        except subprocess.CalledProcessError as exc:
            return {
                "label": "derived",
                "status": "clone_failed",
                "error": (exc.stderr or exc.stdout or str(exc))[-2000:],
            }
    conda_bin = src / "env" / "conda" / "bin" / "conda"
    if not conda_bin.is_file():
        mini = shutil.which("micromamba") or shutil.which("mamba")
        if mini:
            conda_bin = Path(mini)
    if conda_bin.is_file():
        for channel in (
            "https://repo.anaconda.com/pkgs/main",
            "https://repo.anaconda.com/pkgs/r",
        ):
            subprocess.run(
                [
                    str(conda_bin),
                    "tos",
                    "accept",
                    "--override-channels",
                    "--channel",
                    channel,
                ],
                capture_output=True,
                text=True,
                timeout=120,
            )
    try:
        proc = subprocess.run(
            ["make", "env"],
            cwd=str(src),
            capture_output=True,
            text=True,
            timeout=1800,
        )
        log_lines.append(proc.stdout or "")
        log_lines.append(proc.stderr or "")
        if proc.returncode != 0:
            return {
                "label": "derived",
                "status": "install_failed",
                "step": "make env",
                "error": "\n".join(log_lines)[-4000:],
            }
    except subprocess.TimeoutExpired as exc:
        return {"label": "derived", "status": "timeout", "step": "make env", "error": str(exc)}
    py = src / "env" / "conda" / "envs" / "f4pga_xc_fasm2bels" / "bin" / "python"
    if py.is_file():
        script = src / "env" / "conda" / "envs" / "f4pga_xc_fasm2bels" / "bin" / "fasm2bels"
        if script.is_file():
            return {
                "label": "derived",
                "status": "installed",
                "binary": str(script),
                "invoke": str(script),
            }
        return {
            "label": "derived",
            "status": "installed",
            "python": str(py),
            "invoke": f"{py} -m fasm2bels",
        }
    return {
        "label": "derived",
        "status": "install_failed",
        "step": "make env",
        "error": "\n".join(log_lines)[-4000:],
    }


def attempt_fasm2bels_netlist(
    *,
    patched_fasm: Path,
    part: str = "xc7a200tsbg484-1",
    work: Path,
) -> dict[str, Any]:
    """Try fasm2bels → structural Verilog for patched fabric (measured_eda / derived)."""
    import os

    work.mkdir(parents=True, exist_ok=True)
    probe = probe_fasm2bels()
    out: dict[str, Any] = {
        "label": "derived",
        "probe": probe,
        "part": part,
        "patched_fasm": str(patched_fasm),
    }
    install_probe = install_fasm2bels_probe()
    out["install_probe"] = install_probe
    f2b = probe.get("binary")
    invoke = install_probe.get("invoke")
    if not f2b and install_probe.get("status") == "installed" and invoke:
        f2b = invoke.split()[0]
    if not f2b:
        out["status"] = "unavailable"
        out["error"] = install_probe.get("error") or probe.get(
            "reason", "fasm2bels not on PATH"
        )
        return out
    verilog_out = work / "patched_fasm2bels.v"
    tcl_out = work / "patched_fasm2bels.tcl"
    log = work / "fasm2bels.log"
    env = os.environ.copy()
    db_root = env.get("PRJXRAY_DB_ROOT") or env.get("XRAY_DB_DIR")
    if not db_root:
        out["status"] = "unavailable"
        out["error"] = (
            "PRJXRAY_DB_ROOT or XRAY_DB_DIR required for fasm2bels; "
            "refusing silent fallback without --db_root"
        )
        return out
    entry = invoke.split() if invoke else [f2b]
    if len(entry) >= 2 and entry[1] == "-m" and len(entry) >= 3:
        base_cmd = entry[:3]
    elif entry[0].endswith("fasm2bels"):
        base_cmd = [entry[0]]
    else:
        base_cmd = [entry[0], "-m", "fasm2bels"]
    cmd = [
        *base_cmd,
        "--connection_database",
        str(work / "conn.db"),
        "--db_root",
        db_root,
        "--part",
        part,
        "--fasm_file",
        str(patched_fasm),
        str(verilog_out),
        str(tcl_out),
    ]
    try:
        proc = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            timeout=600,
            env=env,
            cwd=str(work),
        )
        log.write_text((proc.stdout or "") + "\n--- stderr ---\n" + (proc.stderr or ""))
        out["exit_code"] = proc.returncode
        out["log"] = str(log)
        if proc.returncode == 0 and verilog_out.is_file():
            out["status"] = "ok"
            out["verilog"] = str(verilog_out)
            out["verilog_bytes"] = verilog_out.stat().st_size
        else:
            out["status"] = "failed"
            tail = (proc.stderr or proc.stdout or "")[-4000:]
            out["error"] = tail or f"exit {proc.returncode}"
    except subprocess.TimeoutExpired as exc:
        out["status"] = "timeout"
        out["error"] = str(exc)
    except OSError as exc:
        out["status"] = "spawn_failed"
        out["error"] = str(exc)
    return out


def probe_fasm2bels() -> dict[str, Any]:
    """Report whether RapidWright fasm2bels is available (optional netlist path)."""
    for name in ("fasm2bels", "rapidwright"):
        path = shutil.which(name)
        if path:
            return {"available": True, "binary": path, "label": "derived"}
    return {
        "available": False,
        "label": "derived",
        "reason": (
            "fasm2bels/RapidWright not on PATH; use nextpnr routed.json INIT merge "
            "(apply_patched_fasm_to_routed_doc) as the simulatable structural netlist"
        ),
    }


def ensure_parent_route(
    family: str,
    *,
    p: int,
    seed: int,
    bootstrap: bool,
    root: Path,
) -> Path:
    adir = bound_t16_attempt_dir(family, p=p, seed=seed)
    if (adir / "routed.json").is_file():
        return adir
    if not bootstrap:
        raise FileNotFoundError(f"missing parent route artifacts under {adir}")
    run_wp03_single(
        image_id="T16",
        family=family,
        out_root=root / "results/matched_v2/reuse/bound_wp02_0a5d430" / family,
        attempt_id=f"bound_wp02_t16_{family}_s{seed}",
        candidate_label=f"patched-impl sim parent @ {WP02_ACCEPTANCE_SHA[:12]}",
        p=p,
        seed=seed,
        source_sha=WP02_ACCEPTANCE_SHA,
    )
    if not (adir / "routed.json").is_file():
        raise FileNotFoundError(f"bootstrap failed: {adir}")
    return adir


def logical_oracle_words(
    *,
    family: str,
    p: int,
    work: Path,
    root: Path,
) -> tuple[list[int], Path]:
    gen = work / "logical_oracle" / TARGET_IMAGE
    emit_one_cell(
        image=TARGET_IMAGE,
        p=p,
        family=family,
        out_dir=gen,
        source_commit=WP02_ACCEPTANCE_SHA,
        synth_profile="canonical",
    )
    words = load_words_hex(gen / "weight_words.hex")
    meta = json.loads((gen / "cell_meta.json").read_text())
    depth = int(meta["depth_words"])
    return words[:depth], gen


def _resolve_template_and_calib(
    parent_run: Path, *, family: str
) -> tuple[dict[str, Any], Any, Any, dict[str, Any] | None]:
    init_p_cal6 = init_p_cal5 = None
    cal_rep: dict[str, Any] | None = None
    if family == "init_p":
        try:
            tpl = extract_template(parent_run, family=family)
        except ValueError:
            from fpga.matched_v2.reuse.init_p_prjxray_calib import (
                calibrate_from_parent,
                extract_init_p_template_bel,
            )

            tpl = extract_init_p_template_bel(parent_run)
            init_p_cal6, init_p_cal5, cal_rep = calibrate_from_parent(parent_run)
            pin_ok = bool((cal_rep.get("pin_perm") or {}).get("pass"))
            if not (
                tpl.get("n_lhs_mapped", 0) > 0
                and init_p_cal6
                and init_p_cal5
                and pin_ok
            ):
                raise RuntimeError(
                    f"INIT-P pin_perm calibration failed on {parent_run}: {cal_rep}"
                )
        return tpl, init_p_cal6, init_p_cal5, cal_rep
    try:
        tpl = extract_template(parent_run, family=family)
    except ValueError as exc:
        if family == "init_s":
            from fpga.matched_v2.reuse.lut_fasm_decode import (  # noqa: WPS433
                calibrate_lut_init_lhs,
                merge_calibration_lhs_into_template,
            )

            tpl = extract_template_cells_only(parent_run, family=family)
            init_s_cal = calibrate_lut_init_lhs(
                parent_run, tpl["entries"], storage_style="init_s"
            )
            merge_calibration_lhs_into_template(tpl["entries"], init_s_cal)
            tpl["lhs_map_method"] = "lut_pin_perm_calibration(init_s)"
            tpl["note"] = f"fallback from init-literal map failure: {exc}"
            return tpl, init_p_cal6, init_p_cal5, cal_rep
        raise
    return tpl, init_p_cal6, init_p_cal5, cal_rep


def _encode_target_words(
    *,
    family: str,
    target_words: list[int],
    p: int,
    entries: list[dict[str, Any]],
    parent_map: dict[str, str],
    init_p_cal6: Any,
    init_p_cal5: Any,
) -> dict[str, str]:
    if family == "init_p" and init_p_cal6 and init_p_cal5:
        from fpga.matched_v2.reuse.run_init_p_boundary import _encode_init_p_calibrated

        return _encode_init_p_calibrated(
            words=target_words,
            p=p,
            template_entries=entries,
            parent_fasm_map=parent_map,
            calib_lut6=init_p_cal6,
            calib_lut5=init_p_cal5,
        )
    return encode_fasm_values_from_words(
        family=family,
        words=target_words,
        p=p,
        n_trits=N_TRITS,
        template_entries=entries,
        parent_fasm_map=parent_map,
    )


def _merge_patched_fasm(
    *,
    family: str,
    parent_doc: dict[str, Any],
    patched_fasm: Path,
    lhs_to_cell: dict[str, tuple[str, str]],
    entries: list[dict[str, Any]],
    init_p_cal6: Any,
    init_p_cal5: Any,
) -> tuple[dict[str, Any], int]:
    if family == "init_p" and init_p_cal6 and init_p_cal5:
        from fpga.matched_v2.reuse.init_p_prjxray_calib import apply_calibrated_fasm_to_routed_init_p

        return apply_calibrated_fasm_to_routed_init_p(
            parent_doc,
            patched_fasm=patched_fasm,
            lhs_to_cell=lhs_to_cell,
            template_entries=entries,
            calib_lut6=init_p_cal6,
            calib_lut5=init_p_cal5,
        )
    return apply_patched_fasm_to_routed_doc(
        parent_doc,
        patched_fasm=patched_fasm,
        lhs_to_cell=lhs_to_cell,
    )


def independent_b2q_patch(
    *,
    family: str,
    p: int,
    seed: int,
    parent_run: Path,
    target_words: list[int],
    work: Path,
    swap_apply_cell_targets_for_first_two_lhs: bool = False,
    swap_lhs_pair: tuple[str, str] | None = None,
) -> dict[str, Any]:
    """Encode B2Q logical words → patched FASM → merged routed.json (no donor route)."""
    work.mkdir(parents=True, exist_ok=True)
    tpl_path = work / f"template_{family}_P{p}_s{seed}.json"
    tpl, init_p_cal6, init_p_cal5, init_p_cal_rep = _resolve_template_and_calib(
        parent_run, family=family
    )
    save_template(tpl, tpl_path)
    entries = list(tpl["entries"])

    parent_map = coefficient_map_from_fasm(parent_run / "routed.fasm")
    init_s_cal: dict[str, Any] | None = None
    bram_cal: dict[str, Any] | None = None
    if family == "bram":
        from fpga.matched_v2.reuse.bram_fasm_decode import (  # noqa: WPS433
            calibrate_bram_yosys_perms,
            encode_bram_fasm_from_calibration,
        )

        bram_cal = calibrate_bram_yosys_perms(parent_run, entries)
        encoded = encode_bram_fasm_from_calibration(
            words=target_words,
            p=p,
            calibration=bram_cal,
            parent_fasm_map=parent_map,
            template_entries=entries,
        )
    elif family == "init_s":
        from fpga.matched_v2.reuse.lut_fasm_decode import (  # noqa: WPS433
            calibrate_lut_init_lhs,
            encode_init_s_fasm_from_calibration,
            merge_calibration_lhs_into_template,
        )

        init_s_cal = calibrate_lut_init_lhs(parent_run, entries, storage_style="init_s")
        merge_calibration_lhs_into_template(entries, init_s_cal)
        encoded = encode_init_s_fasm_from_calibration(
            words=target_words,
            p=p,
            n_trits=N_TRITS,
            calibration=init_s_cal,
            parent_fasm_map=parent_map,
        )
    else:
        encoded = _encode_target_words(
            family=family,
            target_words=target_words,
            p=p,
            entries=entries,
            parent_map=parent_map,
            init_p_cal6=init_p_cal6,
            init_p_cal5=init_p_cal5,
        )
    patched_fasm = work / f"patched_{family}_P{p}_s{seed}.fasm"
    patched_lines, writes = apply_encoded_literals_to_parent_fasm(
        (parent_run / "routed.fasm").read_text().splitlines(),
        encoded,
    )
    patched_fasm.write_text("\n".join(patched_lines) + "\n")

    lhs_to_cell = {e["lhs"]: (e["mod"], e["cell"]) for e in entries if e.get("lhs")}
    swap_meta: dict[str, Any] = {"applied": False}
    pair_to_swap = swap_lhs_pair
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    if swap_apply_cell_targets_for_first_two_lhs and pair_to_swap is None:
        impact = find_swap_lhs_pair_with_decode_impact(
            family=family,
            p=p,
            encoded=encoded,
            lhs_to_cell=lhs_to_cell,
            template_entries=entries,
            parent_doc=parent_doc,
            patched_fasm=patched_fasm,
            target_words=target_words,
            init_p_cal6=init_p_cal6,
            init_p_cal5=init_p_cal5,
        )
        if impact:
            pair_to_swap = (impact[0], impact[1])
            swap_meta["auto_selected"] = True
            swap_meta["encoded_literals"] = {impact[0]: impact[2], impact[1]: impact[3]}
            swap_meta["probe_decode_trit_mismatch_16384"] = impact[4]
    if pair_to_swap is not None:
        a, b = pair_to_swap
        if a not in lhs_to_cell or b not in lhs_to_cell:
            raise ValueError(f"swap_lhs_pair keys not in template: {pair_to_swap}")
        va = _parse_fasm_literal(encoded[a])
        vb = _parse_fasm_literal(encoded[b])
        if va == vb:
            raise ValueError(
                f"swap_lhs_pair encodes identical INIT ({a}={va}, {b}={vb}); not a valid control"
            )
        if lhs_to_cell[a] == lhs_to_cell[b]:
            raise ValueError(f"swap_lhs_pair maps to same cell: {lhs_to_cell[a]}")
        cell_a, cell_b = lhs_to_cell[a], lhs_to_cell[b]
        lhs_to_cell[a], lhs_to_cell[b] = lhs_to_cell[b], lhs_to_cell[a]
        swap_meta.update(
            {
                "applied": True,
                "lhs_a": a,
                "lhs_b": b,
                "cell_a": cell_a,
                "cell_b": cell_b,
                "encoded_a": va,
                "encoded_b": vb,
            }
        )
    merged, n_applied = _merge_patched_fasm(
        family=family,
        parent_doc=parent_doc,
        patched_fasm=patched_fasm,
        lhs_to_cell=lhs_to_cell,
        entries=entries,
        init_p_cal6=init_p_cal6,
        init_p_cal5=init_p_cal5,
    )
    merged_path = work / f"patched_routed_{family}_P{p}_s{seed}.json"
    merged_path.write_text(json.dumps(merged))

    if family == "init_s" and init_s_cal:
        from fpga.matched_v2.reuse.lut_fasm_decode import (  # noqa: WPS433
            read_op_words_init_s_from_fasm,
        )

        words = read_op_words_init_s_from_fasm(
            patched_fasm,
            init_s_cal,
            p=p,
            depth_words=len(target_words),
        )
        decode_error = None
        decode_rejected = False
    elif family == "bram" and bram_cal:
        from fpga.matched_v2.reuse.bram_fasm_decode import (  # noqa: WPS433
            read_op_words_bram_from_fasm,
        )

        words = read_op_words_bram_from_fasm(
            patched_fasm,
            calibration=bram_cal,
            parent_doc=parent_doc,
            template_entries=entries,
            depth_words=len(target_words),
            p=p,
        )
        decode_error = None
        decode_rejected = False
    else:
        decoded = read_op_words_from_patched_routed(
            merged_path, family=family, p=p, depth_words=len(target_words)
        )
        words = decoded.get("words") or []
        decode_error = decoded.get("error") or decoded.get("decode_error")
        decode_rejected = not bool(words)
    if decode_rejected:
        trit_mm: int | None = None
    else:
        trit_mm = trit_mismatch_words(
            words[: len(target_words)], target_words, p=p, depth=len(target_words)
        )

    return {
        "label": "measured_eda",
        "method": (
            "prjxray patched.fasm coefficient literals applied to parent nextpnr routed.json "
            "(structural netlist + placed INIT parameters); independent of donor B2Q P&R"
        ),
        "fasm2bels_probe": probe_fasm2bels(),
        "patched_fasm": str(patched_fasm),
        "patched_routed_json": str(merged_path),
        "nonzero_fasm_writes": writes,
        "init_fields_applied": n_applied,
        "noninit_symdiff": 0
        if noninit_placement_kv_equal(parent_run / "routed.fasm", patched_fasm)
        else 1,
        "decode_rejected": decode_rejected,
        "decode_error": decode_error,
        "decode_trit_mismatch_16384": trit_mm,
        "decode_ok": (not decode_rejected) and trit_mm == 0,
        "patched_storage_word_digest_words": len(words[: len(target_words)]),
        "template_path": str(tpl_path),
        "apply_cell_target_swap": swap_apply_cell_targets_for_first_two_lhs or swap_meta.get(
            "applied"
        ),
        "swap_apply_meta": swap_meta,
        "init_p_pin_perm_calibration": init_p_cal_rep,
    }


def init_p_swapped_literals_negative(
    *,
    p: int,
    parent_run: Path,
    target_words: list[int],
    work: Path,
    entries: list[dict[str, Any]],
    init_p_cal6: Any,
    init_p_cal5: Any,
) -> dict[str, Any]:
    """Swap two distinct encoded FASM literals (INIT-P pin_perm path)."""
    work.mkdir(parents=True, exist_ok=True)
    parent_map = coefficient_map_from_fasm(parent_run / "routed.fasm")
    encoded = _encode_target_words(
        family="init_p",
        target_words=target_words,
        p=p,
        entries=entries,
        parent_map=parent_map,
        init_p_cal6=init_p_cal6,
        init_p_cal5=init_p_cal5,
    )
    lhs_list = sorted(k for k in encoded)
    pair_distinct = False
    a = b = lhs_list[0] if lhs_list else ""
    for i, lhs_a in enumerate(lhs_list):
        va = encoded[lhs_a]
        for lhs_b in lhs_list[i + 1 :]:
            vb = encoded[lhs_b]
            if va and vb and va != vb:
                a, b = lhs_a, lhs_b
                pair_distinct = True
                break
        if pair_distinct:
            break
    if not pair_distinct and len(lhs_list) >= 2:
        a, b = lhs_list[0], lhs_list[1]
    enc_sw = dict(encoded)
    enc_sw[a], enc_sw[b] = encoded.get(b, ""), encoded.get(a, "")
    parent_lines = (parent_run / "routed.fasm").read_text().splitlines()
    patched_lines, writes = apply_encoded_literals_to_parent_fasm(parent_lines, enc_sw)
    patched_fasm = work / f"patched_swap_literals_{p}.fasm"
    patched_fasm.write_text("\n".join(patched_lines) + "\n")
    lhs_to_cell = {e["lhs"]: (e["mod"], e["cell"]) for e in entries if e.get("lhs")}
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    merged, _ = _merge_patched_fasm(
        family="init_p",
        parent_doc=parent_doc,
        patched_fasm=patched_fasm,
        lhs_to_cell=lhs_to_cell,
        entries=entries,
        init_p_cal6=init_p_cal6,
        init_p_cal5=init_p_cal5,
    )
    merged_path = work / f"patched_routed_swap_literals_{p}.json"
    merged_path.write_text(json.dumps(merged))
    decoded = read_op_words_from_patched_routed(
        merged_path, family="init_p", p=p, depth_words=len(target_words)
    )
    words = decoded.get("words") or []
    decode_error = decoded.get("error") or decoded.get("decode_error")
    decode_rejected = not bool(words)
    if decode_rejected:
        trit_mm = None
    else:
        trit_mm = trit_mismatch_words(
            words[: len(target_words)], target_words, p=p, depth=len(target_words)
        )
    return {
        "label": "measured_eda",
        "method": "swap two distinct prjxray FASM literal values before calibrated merge",
        "decode_ok": (not decode_rejected) and trit_mm == 0,
        "decode_rejected": decode_rejected,
        "decode_error": decode_error,
        "decode_trit_mismatch_16384": trit_mm,
        "lhs_pair": [a, b],
        "pair_init_distinct": pair_distinct,
        "encoded_literals": {
            "a": _parse_fasm_literal(encoded[a]) if a in encoded else None,
            "b": _parse_fasm_literal(encoded[b]) if b in encoded else None,
        },
        "nonzero_fasm_writes": writes,
        "patched_routed_json": str(merged_path),
        "pass": (trit_mm is not None and trit_mm > 0) or decode_rejected,
    }


def parent_template_words(
    *,
    family: str,
    p: int,
    parent_run: Path,
    depth_words: int,
) -> list[int]:
    """Unpatched T16 coefficient image from parent route (negative control oracle)."""
    rep = read_op_words_from_patched_routed(
        parent_run / "routed.json",
        family=family,
        p=p,
        depth_words=depth_words,
    )
    words = rep.get("words") or []
    if not rep.get("ok") or len(words) < depth_words:
        raise RuntimeError(f"parent decode failed: {rep.get('reason')}")
    return words[:depth_words]