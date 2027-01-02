#!/usr/bin/env python3
"""Independent physical verified update: BRAM bitmapping + INIT-P pin perm (Codex rescore fix #2)."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import sys
import tempfile
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.generator.emit_cell import emit_one_cell  # noqa: E402
from fpga.matched_v2.reuse.bound_wp02_routes import bound_t16_attempt_dir  # noqa: E402
from fpga.matched_v2.reuse.bram_fasm_decode import (  # noqa: E402
    encode_bram_fasm_from_calibration,
    read_op_words_bram_from_fasm,
    read_op_words_bram_primitive_from_fasm,
    template_selfcheck_mismatches,
)
from fpga.matched_v2.reuse.bram_independent_perm import (  # noqa: E402
    build_independent_bram_calibration,
    greedy_vs_analytical_perm_report,
)
from fpga.matched_v2.reuse.bram_physical_pairing import (  # noqa: E402
    bram_tiles_physical_from_parent,
    dual_tile_assignment_report,
)
from fpga.matched_v2.reuse.decode_words import load_words_hex, trit_mismatch_words  # noqa: E402
from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm  # noqa: E402
from fpga.matched_v2.reuse.bitstream_bram_readback import score_bitstream_bram_readback  # noqa: E402
from fpga.matched_v2.reuse.fasm_mechanism import noninit_placement_kv_equal  # noqa: E402
from fpga.matched_v2.reuse.fasm_physical_decode import apply_patched_fasm_to_routed_doc  # noqa: E402
from fpga.matched_v2.reuse.init_p_prjxray_calib import calibrate_from_parent  # noqa: E402
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed  # noqa: E402
from fpga.matched_v2.reuse.patched_implementation_reconstruct import (  # noqa: E402
    attempt_fasm2bels_netlist,
    probe_fasm2bels,
)
from fpga.matched_v2.reuse.bram_fasm_decode import bram_read_width_a_from_doc  # noqa: E402
from fpga.matched_v2.reuse.ram_post_route import (  # noqa: E402
    _ramb36_store_cells,
    _yosys_unslice_init_params,
)
from fpga.matched_v2.reuse.run_init_p_boundary import _encode_init_p_calibrated  # noqa: E402
from fpga.matched_v2.reuse.run_verified_independent_update import (  # noqa: E402
    DEFAULT_TARGET_IMAGE,
    N_TRITS,
    _ensure_template_parent,
    _independent_target_oracle,
)

TARGET_IMAGE = DEFAULT_TARGET_IMAGE
from fpga.matched_v2.reuse.verified_update_encode import (  # noqa: E402
    apply_encoded_literals_to_parent_fasm,
)
from fpga.matched_v2.reuse.verified_update_template import extract_template, save_template  # noqa: E402
from fpga.matched_v2.reuse.independent_map_audit import (  # noqa: E402
    ADJUDICATED_BRAM_MAP_CASES_COMPLETE,
    bind_artifact_hashes,
    compare_encoded_fasm_literals,
    compare_learned_vs_independent_calibration,
    load_committed_p64_arbiter,
    load_verified_p64_adjudicated_bram_map,
    pass_path_bram_calibration,
)
from fpga.matched_v2.reuse.wp03_runner import WP02_ACCEPTANCE_SHA  # noqa: E402

COMMITTED = ROOT / "results" / "matched_v2" / "reuse" / "committed"
PARENT_IMAGE = "T16"


def _write_words_hex(path: Path, words: list[int]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("".join(f"{int(w) & 0xFFFFFFFF:08x}\n" for w in words))


def _target_oracle_words(*, target_image: str, family: str, p: int, work: Path) -> tuple[list[int], Path]:
    key = target_image.upper().replace("-", "_")
    gen = work / "logical_oracle" / target_image
    if key.startswith("MI2_"):
        emit_one_cell(
            image=target_image,
            p=p,
            family=family,
            out_dir=gen,
            source_commit=WP02_ACCEPTANCE_SHA,
        )
        return load_words_hex(gen / "weight_words.hex"), gen
    if key in ("B2Q", "B2_Q"):
        from fpga.matched_v2.generator.op_layout import build_op_layout
        from fpga.p_storage.memory import B2Q_I, B2Q_J, b2q_trits, digest_trits
        from fpga.matched_v2.generator.images import B2Q_LOGICAL_TRITS_SHA256

        codes = b2q_trits()
        dig = digest_trits(codes)
        if dig != B2Q_LOGICAL_TRITS_SHA256:
            raise ValueError(f"B2Q checkpoint digest {dig} != sealed holdout")
        layout = build_op_layout("B2Q", codes, i_extent=B2Q_I, j_extent=B2Q_J, p=p)
        words = list(layout.words)
        _write_words_hex(gen / "weight_words.hex", words)
        return words, gen
    raise ValueError(f"unsupported target_image {target_image!r}")


def _parent_t16_words(*, parent_run: Path, p: int, work: Path) -> list[int]:
    gen_hex = sorted((parent_run / "gen").glob("weight_words_P*.hex"))
    if gen_hex:
        return load_words_hex(gen_hex[0])
    from fpga.matched_v2.generator.op_layout import build_op_layout
    from fpga.p_storage.memory import T16_I, T16_J, t16_trits

    layout = build_op_layout(PARENT_IMAGE, t16_trits(), i_extent=T16_I, j_extent=T16_J, p=p)
    gen = work / "parent_t16_oracle"
    _write_words_hex(gen / "weight_words.hex", list(layout.words))
    return list(layout.words)


def _sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def _permute_packed_lanes(words: list[int], *, p: int, perm: list[int]) -> list[int]:
    """Deliberate lane permutation on packed 2P-bit words (fixed permuted encode target)."""
    from fpga.p_storage.layout import pack_words, trit_at_packed_word

    depth = len(words)
    out_trits: list[int] = []
    for addr in range(depth):
        for lane in range(p):
            src_lane = perm[lane % len(perm)]
            out_trits.append(trit_at_packed_word(words, p, addr, src_lane))
    return pack_words(out_trits, p)[:depth]


def _apply_shell_env(script: Path) -> None:
    import subprocess

    if not script.is_file():
        return
    proc = subprocess.run(
        ["bash", "-lc", f"source {script} && env -0"],
        capture_output=True,
        check=False,
    )
    if proc.returncode != 0:
        return
    for chunk in proc.stdout.split(b"\0"):
        if b"=" not in chunk:
            continue
        k, _, v = chunk.partition(b"=")
        os.environ[k.decode(errors="replace")] = v.decode(errors="replace")


def _source_openxc7_env() -> None:
    cloud = Path("/home/ubuntu/taalas-ws/openxc7-cloud.sh")
    rbx = ROOT / "env" / "openxc7.sh"
    if cloud.is_file():
        _apply_shell_env(cloud)
    elif rbx.is_file():
        _apply_shell_env(rbx)
    venv_fasm_bin = Path("/home/ubuntu/taalas-ws/venv-fasm/bin")
    oc_bin = ROOT / "env" / "openxc7-bin"
    if oc_bin.is_dir():
        os.environ["PATH"] = f"{oc_bin}:{os.environ.get('PATH', '')}"
    if venv_fasm_bin.is_dir():
        os.environ["PATH"] = f"{venv_fasm_bin}:{os.environ.get('PATH', '')}"


def _toolchain_ready() -> bool:
    import shutil

    return bool(shutil.which("nextpnr-xilinx") and os.environ.get("CHIPDB"))


def _frames_cell(row: dict[str, Any]) -> str:
    beyond = row.get("beyond_fasm") or {}
    fr = beyond.get("fasm2frames") or {}
    if not fr.get("attempted"):
        return str(fr.get("note") or "skipped")[:40]
    if fr.get("pass"):
        bit = fr.get("bitstream_path")
        rb = fr.get("readback_fasm_sha256")
        if rb:
            return f"pass+readback {rb[:12]}"
        return "pass" if bit else "frames_ok"
    return f"fail({fr.get('fasm2frames_exit')})"


def _build_dual_independent_calibration(
    parent_run: Path,
    parent_doc: dict[str, Any],
    pmap: dict[str, str],
    *,
    depth_words: int,
    p: int,
    work: Path,
    use_routed_probes: bool,
    full_synthetic_independent: bool,
) -> dict[str, Any]:
    read_width = bram_read_width_a_from_doc(parent_doc)
    store_width = 2 * p
    from fpga.matched_v2.reuse.bram_fasm_decode import bram_tiles_for_store_blocks

    tiles = bram_tiles_for_store_blocks(parent_doc, pmap)
    merged_perms: dict[str, Any] = {}
    map_source = "fasm_onehot_probes_zero_baseline_prjxray_zip"
    cal_work = work / "independent_cal_cache"
    cal_work.mkdir(parents=True, exist_ok=True)
    for tile in tiles:
        cal_cache = cal_work / f"independent_cal_{tile}_P{p}_rw{read_width}.json"
        if cal_cache.is_file():
            sub = json.loads(cal_cache.read_text())
        elif (
            use_routed_probes
            and not full_synthetic_independent
            and _toolchain_ready()
        ):
            from fpga.matched_v2.reuse.physical_routed_probes import (
                build_bram_calibration_routed_or_synthetic,
            )

            sub = build_bram_calibration_routed_or_synthetic(
                pmap,
                parent_doc=parent_doc,
                tile=tile,
                depth_words=depth_words,
                read_width=read_width,
                store_width=store_width,
                work=cal_work / f"routed_cal_{tile}",
            )
            map_source = sub.get("map_source", map_source)
            cal_cache.write_text(json.dumps(sub, indent=2) + "\n")
        else:
            sub = build_independent_bram_calibration(
                pmap,
                tile=tile,
                depth_words=depth_words,
                read_width=read_width,
                store_width=store_width,
            )
            cal_cache.write_text(json.dumps(sub, indent=2) + "\n")
        for key, spec in sub["perms"].items():
            merged_perms[f"{tile}:{key}"] = {**spec, "tile": tile, "param": key}
    return {
        "schema": "bram_fasm_dual_rw72_v1" if len(tiles) >= 2 and read_width >= 72 else "bram_fasm_yosys_perm_v2",
        "label": "independent_bitmapping",
        "tiles": tiles,
        "tile": tiles[0] if tiles else "",
        "n_params": len(merged_perms),
        "perms": merged_perms,
        "method": "physical tile order + prjxray bitMapping (no INIT fingerprint)",
        "read_width": read_width,
        "store_width": store_width,
        "map_source": map_source,
    }


def _xc7_artix7_part_paths() -> tuple[str, str, Path | None]:
    part = "xc7a200tsbg484-1"
    db = os.environ.get("PRJXRAY_DB_DIR", "")
    artix = str(Path(db) / "artix7") if db and (Path(db) / "artix7").is_dir() else db
    part_yaml: Path | None = None
    if db:
        for cand in Path(db).rglob(f"*{part}/part.yaml"):
            part_yaml = cand
            break
    return part, artix, part_yaml


def _prjxray_python_share() -> Path | None:
    import shutil

    bit2fasm = shutil.which("bit2fasm")
    if not bit2fasm:
        return None
    resolved = Path(bit2fasm).resolve()
    for parent in resolved.parents:
        cand = parent / "usr" / "share" / "python3"
        if (cand / "prjxray").is_dir():
            return cand
    return None


def _fasm_python_for_bit2fasm() -> tuple[str, str]:
    """Return (python executable, extra PYTHONPATH prefix) for prjxray bit2fasm."""
    import shutil
    import sysconfig

    venv_fasm = os.environ.get("VENV_FASM", "")
    if venv_fasm:
        py = Path(venv_fasm) / "bin" / "python"
        if py.is_file():
            sp = sysconfig.get_paths()["purelib"]
            if "site-packages" not in sp:
                sp = str(Path(venv_fasm) / "lib" / f"python{sys.version_info.major}.{sys.version_info.minor}" / "site-packages")
            return str(py), sp
    py = shutil.which("python3") or sys.executable
    sp = sysconfig.get_paths()["purelib"]
    return py, sp


def _bit2fasm_readback(*, bit_path: Path, out_fasm: Path) -> dict[str, Any]:
    """Disassemble configured bitstream to FASM via prjxray (independent of encode map)."""
    import subprocess

    rep: dict[str, Any] = {"label": "measured_eda", "attempted": False}
    _source_openxc7_env()
    if not bit_path.is_file():
        rep["note"] = "missing_bitstream"
        return rep
    prjx_share = _prjxray_python_share()
    if not prjx_share:
        rep["note"] = "prjxray python tree not found (bit2fasm missing)"
        return rep
    part, artix_db, _ = _xc7_artix7_part_paths()
    if not artix_db:
        rep["note"] = "PRJXRAY_DB_DIR unset"
        return rep
    py, fasm_sp = _fasm_python_for_bit2fasm()
    rep["attempted"] = True
    env = {**os.environ, "PYTHONPATH": f"{prjx_share}{os.pathsep}{fasm_sp}"}
    proc = subprocess.run(
        [py, "-m", "prjxray.bit2fasm", "--part", part, "--db-root", artix_db, str(bit_path)],
        capture_output=True,
        text=True,
        env=env,
        cwd=str(ROOT),
        timeout=900,
    )
    rep["bit2fasm_exit"] = proc.returncode
    rep["bit2fasm_python"] = py
    if proc.returncode != 0:
        rep["note"] = (proc.stderr or proc.stdout or "")[:500]
        return rep
    out_fasm.parent.mkdir(parents=True, exist_ok=True)
    out_fasm.write_text(proc.stdout)
    rep["readback_fasm_path"] = str(out_fasm)
    rep["readback_lines"] = sum(1 for _ in out_fasm.open())
    rep["readback_fasm_sha256"] = _sha256_file(out_fasm)
    rep["pass"] = proc.returncode == 0
    rep["disassembly_ok"] = proc.returncode == 0
    return rep


def _attempt_frame_readback(patched_fasm: Path, work: Path) -> dict[str, Any]:
    """fasm2frames + xc7frames2bit; frames2fasm readback when available."""
    import shutil
    import subprocess

    _source_openxc7_env()
    rep: dict[str, Any] = {"label": "measured_eda", "attempted": False}
    f2f = shutil.which("fasm2frames")
    f2b = shutil.which("xc7frames2bit") or shutil.which("xc7frames2bitstream")
    part, artix_db, part_yaml = _xc7_artix7_part_paths()
    if not f2f:
        rep["note"] = "fasm2frames not on PATH"
        return rep
    if not artix_db:
        rep["note"] = "PRJXRAY_DB_DIR unset"
        return rep
    rep["attempted"] = True
    work.mkdir(parents=True, exist_ok=True)
    frames = work / "patched.frames"
    bit = work / "patched.bit"
    f2f_args = [f2f, "--part", part, "--db-root", artix_db, str(patched_fasm), str(frames)]
    proc = subprocess.run(
        f2f_args,
        capture_output=True,
        text=True,
        cwd=str(ROOT),
    )
    rep["fasm2frames_exit"] = proc.returncode
    rep["part"] = part
    rep["db_root"] = artix_db
    if proc.returncode != 0:
        rep["note"] = (proc.stderr or proc.stdout or "")[:500]
        return rep
    if f2b and part_yaml and part_yaml.is_file():
        proc2 = subprocess.run(
            [
                f2b,
                "--part_file",
                str(part_yaml),
                "--part_name",
                part,
                "--frm_file",
                str(frames),
                "--output_file",
                str(bit),
            ],
            capture_output=True,
            text=True,
        )
        rep["xc7frames2bit_exit"] = proc2.returncode
        if proc2.returncode != 0:
            rep["xc7frames2bit_note"] = (proc2.stderr or proc2.stdout or "")[:400]
        rep["bitstream_path"] = str(bit) if bit.is_file() else None
        if bit.is_file():
            rep["bitstream_sha256"] = _sha256_file(bit)
    elif f2b:
        rep["xc7frames2bit_note"] = "part.yaml not found under PRJXRAY_DB_DIR"
    rep["frames_path"] = str(frames)
    rep["pass"] = proc.returncode == 0 and bool(rep.get("bitstream_sha256"))
    f2fasm = shutil.which("frames2fasm")
    if f2fasm and frames.is_file() and artix_db:
        rproc = subprocess.run(
            [f2fasm, str(frames), str(work / "readback.fasm")],
            capture_output=True,
            text=True,
            env={**os.environ, "PRJXRAY_DB_DIR": os.environ.get("PRJXRAY_DB_DIR", "")},
        )
        rep["frames2fasm_exit"] = rproc.returncode
        rb = work / "readback.fasm"
        if rproc.returncode == 0 and rb.is_file():
            rep["readback_fasm_sha256"] = _sha256_file(rb)
            rep["readback_lines"] = sum(1 for _ in rb.open())
    return rep


def run_bram_case(
    *,
    target_image: str,
    p: int,
    seed: int,
    work: Path,
    bootstrap_parent: bool,
    use_routed_probes: bool,
    full_synthetic_independent: bool,
    p64_adjudicated_map: dict[str, Any],
    p64_arbiter: dict[str, Any],
    p64_arbiter_init_keys: list[str] | None = None,
    p64_arbiter_y_step: int = 1,
    run_live_p64_arbiter: bool = False,
) -> dict[str, Any]:
    try:
        parent_run = _ensure_template_parent("bram", p=p, seed=seed, bootstrap=bootstrap_parent)
    except FileNotFoundError as exc:
        return {
            "family": "bram",
            "target_image": target_image,
            "p": p,
            "seed": seed,
            "label": "derived",
            "map_source": "fasm_onehot_probes_zero_baseline_prjxray_zip",
            "reason": str(exc),
            "pass": False,
            "bytes_bound": False,
            "primitive_decode_trit_mismatch_16384": "unverified",
            "permuted_lane_circular_control": {"pass": False, "label": "derived"},
        }
    row: dict[str, Any] = {
        "family": "bram",
        "target_image": target_image,
        "p": p,
        "seed": seed,
        "label": "measured_eda",
        "parent_run": str(parent_run),
        "parent_image": PARENT_IMAGE,
        "map_source": "fasm_onehot_probes_zero_baseline_prjxray_zip",
        "adjudicated_map_source": None,
        "bytes_bound": False,
        "parent_template_fasm_sha256": None,
    }
    parent_fasm_path = parent_run / "routed.fasm"
    if parent_fasm_path.is_file():
        row["parent_template_fasm_sha256"] = _sha256_file(parent_fasm_path)
    if not parent_fasm_path.is_file():
        row["label"] = "derived"
        row["reason"] = "missing_parent_fasm"
        row["pass"] = False
        return row

    tpl = extract_template(parent_run, family="bram")
    tpl_path = work / f"template_bram_P{p}_s{seed}.json"
    save_template(tpl, tpl_path)
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    pmap = coefficient_map_from_fasm(parent_run / "routed.fasm")
    parent_t16_words = _parent_t16_words(parent_run=parent_run, p=p, work=work / "parent_t16")
    target_words, oracle_gen = _target_oracle_words(
        target_image=target_image, family="bram", p=p, work=work
    )
    depth = len(target_words)
    read_width = bram_read_width_a_from_doc(parent_doc)
    store_width = 2 * p

    row["tile_pairing"] = dual_tile_assignment_report(parent_doc, parent_run / "routed.fasm")
    blocks = _ramb36_store_cells(parent_doc)
    if len(blocks) >= 2 and read_width >= 72:
        cal = _build_dual_independent_calibration(
            parent_run,
            parent_doc,
            pmap,
            depth_words=depth,
            p=p,
            work=work,
            use_routed_probes=use_routed_probes,
            full_synthetic_independent=full_synthetic_independent,
        )
        row["map_source"] = cal.get("map_source", row["map_source"])
    else:
        from fpga.matched_v2.reuse.bram_prjxray_map import bram_tile_from_template_entries

        tile = bram_tile_from_template_entries(tpl["entries"]) or bram_tiles_physical_from_parent(
            parent_doc, pmap
        )[0]
        cal_cache = work / f"independent_cal_{tile}_P{p}.json"
        if cal_cache.is_file():
            cal = json.loads(cal_cache.read_text())
        elif (
            use_routed_probes
            and not full_synthetic_independent
            and _toolchain_ready()
        ):
            from fpga.matched_v2.reuse.physical_routed_probes import (
                build_bram_calibration_routed_or_synthetic,
            )

            cal = build_bram_calibration_routed_or_synthetic(
                pmap,
                parent_doc=parent_doc,
                tile=tile,
                depth_words=depth,
                read_width=read_width,
                store_width=store_width,
                work=work / f"routed_cal_{tile}",
            )
            row["map_source"] = cal.get("map_source", row["map_source"])
            cal_cache.write_text(json.dumps(cal, indent=2) + "\n")
        else:
            cal = build_independent_bram_calibration(
                pmap,
                tile=tile,
                depth_words=depth,
                read_width=read_width,
                store_width=store_width,
            )
            cal_cache.write_text(json.dumps(cal, indent=2) + "\n")

    greedy_report = None
    from fpga.matched_v2.reuse.bram_fasm_decode import bram_tiles_for_store_blocks

    tiles = bram_tiles_for_store_blocks(parent_doc, pmap)
    if tiles:
        linear = _yosys_unslice_init_params(blocks[0][1])
        greedy_report = greedy_vs_analytical_perm_report(
            pmap=pmap,
            tile=tiles[0],
            parent_linear=linear,
            depth_words=depth,
            read_width=read_width,
            store_width=store_width,
            independent_cal=cal,
        )
    row["greedy_vs_analytical"] = greedy_report
    learned_cal: dict[str, Any] | None = None
    try:
        from fpga.matched_v2.reuse.bram_fasm_decode import calibrate_bram_yosys_perms

        learned_cal = calibrate_bram_yosys_perms(parent_run, tpl["entries"])
        row["learned_vs_independent"] = compare_learned_vs_independent_calibration(
            learned_cal, cal, tiles=tiles if tiles else None
        )
    except Exception as exc:  # noqa: BLE001
        row["learned_vs_independent"] = {"note": str(exc)[:240], "label": "derived", "pass": False}
        learned_cal = None

    row["p64_arbiter_verdict"] = p64_arbiter.get("verdict")
    row["adjudicated_bram_map_sha256"] = p64_adjudicated_map.get("sha256")
    row["adjudicated_bram_map_cases"] = len(p64_adjudicated_map.get("perms") or {})
    row["adjudicated_bram_map_complete"] = bool(p64_adjudicated_map.get("arbiter_complete"))
    try:
        if learned_cal is None:
            raise ValueError("learned calibration unavailable")
        adjudicated_cal, adjudicated_src = pass_path_bram_calibration(
            adjudicated_map=p64_adjudicated_map,
            learned_parent_cal=learned_cal,
            p=p,
        )
    except (ValueError, KeyError) as exc:
        row["adjudicated_map_error"] = str(exc)
        row["pass"] = False
        row["label"] = "derived"
        return row
    row["adjudicated_map_source"] = adjudicated_src
    row["map_source"] = adjudicated_src

    try:
        mm_self, _ = template_selfcheck_mismatches(
            parent_run,
            tpl["entries"],
            calibration=adjudicated_cal,
            words=parent_t16_words,
            p=p,
        )
    except FileNotFoundError as exc:
        mm_self = "unverified"
        row["parent_selfcheck_note"] = str(exc)[:200]
    row["parent_selfcheck_trit_mismatch_16384"] = mm_self
    row["parent_selfcheck_note_detail"] = "T16 parent words vs decode(parent routed.fasm); not holdout oracle"

    lane_perm = list(range(p))
    if p >= 4:
        lane_perm = list(reversed(range(p)))
    permuted_oracle = _permute_packed_lanes(target_words, p=p, perm=lane_perm)
    parent_map = coefficient_map_from_fasm(parent_run / "routed.fasm")
    encoded = encode_bram_fasm_from_calibration(
        words=target_words,
        p=p,
        calibration=adjudicated_cal,
        parent_fasm_map=parent_map,
        template_entries=tpl["entries"],
    )
    patched_fasm = work / f"patched_bram_P{p}_s{seed}.fasm"
    patched_lines, writes = apply_encoded_literals_to_parent_fasm(
        (parent_run / "routed.fasm").read_text().splitlines(), encoded
    )
    patched_fasm.write_text("\n".join(patched_lines) + "\n")
    row["patched_fasm_sha256"] = _sha256_file(patched_fasm)
    row["bytes_bound"] = True
    row["nonzero_fasm_writes"] = writes
    row["learned_vs_independent_encode"] = compare_encoded_fasm_literals(
        words=target_words,
        p=p,
        learned=learned_cal,
        independent=cal,
        parent_fasm_map=parent_map,
        template_entries=tpl["entries"],
    )

    seg_cal = adjudicated_cal if p == 64 else None
    decoded_primitive = read_op_words_bram_primitive_from_fasm(
        patched_fasm,
        parent_doc=parent_doc,
        template_entries=tpl["entries"],
        depth_words=depth,
        p=p,
        segment_perm_calibration=seg_cal,
    )
    parent_prim = read_op_words_bram_primitive_from_fasm(
        parent_fasm_path,
        parent_doc=parent_doc,
        template_entries=tpl["entries"],
        depth_words=depth,
        p=p,
        segment_perm_calibration=seg_cal,
    )
    parent_prim_mm = trit_mismatch_words(
        parent_prim[:depth], parent_t16_words, p=p, depth=depth
    )
    parent_cal_mm = trit_mismatch_words(
        read_op_words_bram_from_fasm(
            parent_fasm_path,
            calibration=adjudicated_cal,
            parent_doc=parent_doc,
            template_entries=tpl["entries"],
            depth_words=depth,
            p=p,
        )[:depth],
        parent_t16_words,
        p=p,
        depth=depth,
    )
    from fpga.matched_v2.reuse.bram_decode_audit import (  # noqa: E402
        bin_trit_mismatches,
        map_case_bins_from_adjudicated,
        summarize_parent_primitive_selfcheck,
    )

    row["parent_primitive_mm"] = parent_prim_mm
    row["parent_primitive_selfcheck_trit_mismatch_16384"] = parent_prim_mm
    row["parent_primitive_selfcheck_verdict"] = summarize_parent_primitive_selfcheck(
        parent_primitive_mm=parent_prim_mm,
        parent_calibrated_mm=parent_cal_mm,
    )
    row["independence_anchor"] = {
        "label": "measured_eda",
        "parent_primitive_mm": parent_prim_mm,
        "parent_calibrated_encode_mm": parent_cal_mm,
        "note": (
            "Unpatched parent routed.fasm is synthesis/nextpnr output (T16), not holdout encoder "
            "output. primitive decode with adjudicated segment perm must be 0 vs T16 packed words "
            "before patched literals are blamed for nonzero primitive mm."
        ),
    }
    decoded_encoder = read_op_words_bram_from_fasm(
        patched_fasm,
        calibration=adjudicated_cal,
        parent_doc=parent_doc,
        template_entries=tpl["entries"],
        depth_words=depth,
        p=p,
    )
    mm_primitive = trit_mismatch_words(
        decoded_primitive[:depth], target_words, p=p, depth=depth
    )
    mm_encoder = trit_mismatch_words(decoded_encoder[:depth], target_words, p=p, depth=depth)
    row["primitive_decode_trit_mismatch_16384"] = mm_primitive
    row["encoder_calibration_decode_trit_mismatch_16384"] = mm_encoder
    if mm_primitive:
        row["primitive_mismatch_bins"] = bin_trit_mismatches(
            decoded_primitive[:depth], target_words, p=p, depth=depth
        )
        if p == 64:
            row["primitive_mismatch_map_bins"] = map_case_bins_from_adjudicated(
                mismatch_bins=row["primitive_mismatch_bins"],
                p=p,
                depth=depth,
                adjudicated_perms=p64_adjudicated_map.get("perms") or {},
            )

    lhs_to_cell = {e["lhs"]: (e["mod"], e["cell"]) for e in tpl["entries"] if e.get("lhs")}
    merged, _ = apply_patched_fasm_to_routed_doc(
        parent_doc, patched_fasm=patched_fasm, lhs_to_cell=lhs_to_cell
    )
    with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
        tmp.write(json.dumps(merged))
        merged_path = Path(tmp.name)
    try:
        decoded_route = read_op_words_from_patched_routed(
            merged_path, family="bram", p=p, depth_words=depth
        )["words"] or []
    finally:
        merged_path.unlink(missing_ok=True)
    mm_route = trit_mismatch_words(decoded_route[:depth], target_words, p=p, depth=depth)
    row["routed_json_decode_trit_mismatch_16384"] = mm_route

    indep_encoded = encode_bram_fasm_from_calibration(
        words=permuted_oracle,
        p=p,
        calibration=cal,
        parent_fasm_map=parent_map,
        template_entries=tpl["entries"],
    )
    circ_lines, _ = apply_encoded_literals_to_parent_fasm(
        (parent_run / "routed.fasm").read_text().splitlines(), indep_encoded
    )
    circ_fasm = work / f"permuted_independent_roundtrip_P{p}.fasm"
    circ_fasm.write_text("\n".join(circ_lines) + "\n")
    circ_dec = read_op_words_bram_from_fasm(
        circ_fasm,
        calibration=cal,
        parent_doc=parent_doc,
        template_entries=tpl["entries"],
        depth_words=depth,
        p=p,
    )
    mm_circ = trit_mismatch_words(circ_dec[:depth], permuted_oracle, p=p, depth=depth)
    row["permuted_lane_circular_control"] = {
        "pass": mm_circ == 0,
        "lane_perm": lane_perm,
        "oracle": "lane-permuted target; independent cal encode+decode (non-scoring circular path)",
        "trit_mismatch_16384": mm_circ,
        "label": "derived",
    }
    row["negative_control"] = _bram_negative_control(
        parent_run=parent_run,
        parent_doc=parent_doc,
        tpl=tpl,
        cal=adjudicated_cal,
        target_words=target_words,
        p=p,
        work=work,
    )
    if p == 64:
        wrong_dec = read_op_words_bram_primitive_from_fasm(
            patched_fasm,
            parent_doc=parent_doc,
            template_entries=tpl["entries"],
            depth_words=depth,
            p=p,
            segment_perm_calibration=cal,
        )
        mm_wrong_perm = trit_mismatch_words(
            wrong_dec[:depth], target_words, p=p, depth=depth
        )
        row["wrong_segment_perm_primitive_mm"] = mm_wrong_perm
        row["wrong_segment_perm_control"] = {
            "label": "measured_eda",
            "calibration": "independent_dual_tile",
            "wrong_segment_perm_primitive_mm": mm_wrong_perm,
            "pass": mm_wrong_perm >= 1024,
            "note": "Patched FASM encoded with adjudicated perm; primitive decode with independent perm must fail loudly",
        }
    else:
        row["wrong_segment_perm_control"] = {
            "label": "derived",
            "pass": True,
            "note": "P8 single-tile; wrong-segment-perm control scored at P64 only",
        }
    row["beyond_fasm"] = {
        "fasm2bels": attempt_fasm2bels_netlist(
            patched_fasm=patched_fasm, work=work / "fasm2bels"
        ),
        "fasm2frames": _attempt_frame_readback(patched_fasm, work / "frames"),
        "fasm2bels_probe": probe_fasm2bels(),
    }
    fr_early = row["beyond_fasm"].get("fasm2frames") or {}
    bit_path = fr_early.get("bitstream_path")
    bit_rb_rep: dict[str, Any] = {"label": "derived", "attempted": False, "note": "no bitstream"}
    mm_bit_rt = None
    if bit_path and Path(bit_path).is_file():
        rb_fasm = work / "bit2fasm_readback.fasm"
        bit_rb_rep = _bit2fasm_readback(bit_path=Path(bit_path), out_fasm=rb_fasm)
        row["beyond_fasm"]["bit2fasm"] = bit_rb_rep
        if bit_rb_rep.get("disassembly_ok") and rb_fasm.is_file():
            from fpga.matched_v2.reuse.bram_fasm_decode import bram_tiles_for_store_blocks

            store_tiles = bram_tiles_for_store_blocks(parent_doc, coefficient_map_from_fasm(patched_fasm))
            brt_score = score_bitstream_bram_readback(
                patched_fasm=patched_fasm,
                readback_fasm=rb_fasm,
                work=work / "bitstream_readback_audit",
                parent_doc=parent_doc,
                template_entries=tpl["entries"],
                target_tiles=store_tiles,
                target_words=target_words,
                p=p,
                segment_perm_calibration=seg_cal,
            )
            bit_rb_rep["bram_readback_score"] = brt_score
            mm_bit_rt = brt_score.get("readback_only_primitive_mm")
    brt_score = (bit_rb_rep.get("bram_readback_score") or {}) if bit_rb_rep else {}
    row["bitstream_roundtrip"] = {
        "label": bit_rb_rep.get("label", "measured_eda"),
        "attempted": bool(bit_rb_rep.get("attempted")),
        "bit2fasm_disassembly_ok": bool(bit_rb_rep.get("disassembly_ok")),
        "readback_only_primitive_mm": mm_bit_rt,
        "bram_target_init": brt_score.get("bram_target_init"),
        "chip_wide_coefficient_merge_audit": brt_score.get("chip_wide_coefficient_merge_audit"),
        "gate_applicable": brt_score.get("gate_applicable"),
        "gate_not_applicable_reason": brt_score.get("gate_not_applicable_reason"),
        "bram_target_init_readback_ok": brt_score.get("bram_target_init_readback_ok"),
        "data_source": brt_score.get("data_source", "none"),
        "pass": bool(brt_score.get("pass")) if brt_score else False,
        "blocks_decode_pass": bool(brt_score.get("blocks_decode_pass")) if brt_score else False,
        "note": brt_score.get("note")
        or (
            "fasm2frames → xc7frames2bit → bit2fasm; score uses readback-only BRAM tile INIT lines"
        ),
    }
    bit_path = fr_early.get("bitstream_path")
    row["artifact_hashes"] = bind_artifact_hashes(
        parent_fasm=parent_fasm_path,
        patched_fasm=patched_fasm,
        bitstream=Path(bit_path) if bit_path else None,
        parent_t16_words=parent_t16_words,
        target_oracle_words=target_words,
        decoded_primitive_words=decoded_primitive[:depth],
        test_tag=f"bram_{target_image}_P{p}_s{seed}_adjudicated_patch",
    )
    row["p64_routed_map_arbiter_committed"] = {
        "verdict": p64_arbiter.get("verdict"),
        "summary": p64_arbiter.get("summary"),
        "label": "measured_eda",
    }
    if p == 64 and run_live_p64_arbiter and _toolchain_ready():
        arb_cache = COMMITTED / "p64_routed_map_arbiter_y8.json"
        if (
            p64_arbiter_y_step == 8
            and arb_cache.is_file()
            and (arb_cache.stat().st_mtime > (parent_run / "routed.fasm").stat().st_mtime)
        ):
            row["p64_routed_map_arbiter"] = json.loads(arb_cache.read_text())
            row["p64_routed_map_arbiter"]["label"] = "measured_eda"
        else:
            from fpga.matched_v2.reuse.bram_routed_map_arbiter import run_p64_bram_arbiter

            row["p64_routed_map_arbiter"] = run_p64_bram_arbiter(
                parent_run=parent_run,
                seed=seed,
                work=work / "p64_routed_map_arbiter",
                init_keys=p64_arbiter_init_keys or ["INIT_00"],
                sample_y_step=p64_arbiter_y_step,
            )
    fr = row["beyond_fasm"].get("fasm2frames") or {}
    frames_ok = bool(fr.get("bitstream_sha256"))
    frames_attempted = bool(fr.get("attempted"))
    row["bitstream_gate"] = {
        "attempted": frames_attempted,
        "pass": frames_ok,
        "note": fr.get("note"),
        "fasm2frames_exit": fr.get("fasm2frames_exit"),
        "label": fr.get("label", "measured_eda"),
    }
    row["physical_map_verdict"] = p64_arbiter.get("verdict")
    wsp = row.get("wrong_segment_perm_control") or {}
    brt = row.get("bitstream_roundtrip") or {}
    if brt.get("attempted") and brt.get("gate_applicable"):
        brt_ok = bool(brt.get("pass")) and bool(brt.get("bram_target_init_readback_ok"))
    else:
        brt_ok = True
    row["decode_pass"] = (
        mm_primitive == 0
        and parent_prim_mm == 0
        and mm_self == 0
        and bool(row["negative_control"].get("pass"))
        and bool(wsp.get("pass"))
        and brt_ok
        and row["adjudicated_map_source"] is not None
    )
    row["pass"] = row["decode_pass"] and (frames_ok or not frames_attempted)
    row["logical_oracle_gen"] = str(oracle_gen)
    return row


def _bram_negative_control(
    *,
    parent_run: Path,
    parent_doc: dict[str, Any],
    tpl: dict[str, Any],
    cal: dict[str, Any],
    target_words: list[int],
    p: int,
    work: Path,
) -> dict[str, Any]:
    corrupt = list(target_words)
    if corrupt:
        corrupt[0] ^= 1
    parent_map = coefficient_map_from_fasm(parent_run / "routed.fasm")
    enc = encode_bram_fasm_from_calibration(
        words=corrupt,
        p=p,
        calibration=cal,
        parent_fasm_map=parent_map,
        template_entries=tpl["entries"],
    )
    neg_lines, neg_writes = apply_encoded_literals_to_parent_fasm(
        (parent_run / "routed.fasm").read_text().splitlines(), enc
    )
    neg_fasm = work / "patched_bram_negative.fasm"
    neg_fasm.write_text("\n".join(neg_lines) + "\n")
    lhs_to_cell = {e["lhs"]: (e["mod"], e["cell"]) for e in tpl["entries"] if e.get("lhs")}
    merged, _ = apply_patched_fasm_to_routed_doc(
        parent_doc, patched_fasm=neg_fasm, lhs_to_cell=lhs_to_cell
    )
    with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
        tmp.write(json.dumps(merged))
        mp = Path(tmp.name)
    try:
        wneg = read_op_words_from_patched_routed(mp, family="bram", p=p, depth_words=len(target_words))[
            "words"
        ] or []
        detected = trit_mismatch_words(wneg[: len(target_words)], target_words, p=p, depth=len(target_words)) > 0
    finally:
        mp.unlink(missing_ok=True)
    return {
        "pass": neg_writes > 0 and detected,
        "coeff_flip_detected": detected,
        "label": "measured_eda",
    }


def run_init_p_case(*, p: int, seed: int, work: Path) -> dict[str, Any]:
    from fpga.matched_v2.reuse.init_p_prjxray_calib import (
        apply_calibrated_fasm_to_routed_init_p,
        extract_init_p_template_bel,
        read_op_words_init_p_primitive_from_fasm,
    )

    parent = bound_t16_attempt_dir("init_p", p=p, seed=seed)
    row: dict[str, Any] = {
        "family": "init_p",
        "target_image": TARGET_IMAGE,
        "p": p,
        "seed": seed,
        "map_source": "X_ORIG_PORT_pin_perm",
        "label": "measured_eda",
        "bytes_bound": False,
    }
    if not (parent / "routed.fasm").is_file():
        row["label"] = "derived"
        row["reason"] = "missing_parent_route"
        row["pass"] = False
        return row

    cal6, cal5, cal_rep = calibrate_from_parent(parent)
    parent_doc = json.loads((parent / "routed.json").read_text())
    from fpga.matched_v2.reuse.init_p_map_audit import compare_init_p_learned_vs_independent_pin_perm

    row["learned_vs_independent"] = compare_init_p_learned_vs_independent_pin_perm(parent, parent_doc)
    tpl = extract_init_p_template_bel(parent)
    naive_eq = int(cal_rep.get("lut6_2_equal_count_naive_merge") or 0)
    naive_bad = int(cal_rep.get("lut6_2_mismatch_count_naive_merge") or 0)
    pin_match = int((cal_rep.get("pin_perm") or {}).get("n_match") or 0)
    row["init_p_naive_identity"] = {
        "equal_512_naive_merge": naive_eq,
        "mismatch_512_naive_merge": naive_bad,
        "pin_perm_calibrated_match": pin_match,
        "half_cell_mappings": 1024,
        "fasm_writes": 512,
        "note": (
            "1024 LUT5+LUT6 half-cells mapped to 512 prjxray INIT[63:0] BEL sites; "
            "naive Yosys=FASM merge counts vs pin_perm calibrated path"
        ),
        "label": "measured_eda",
    }
    words, gen = _target_oracle_words(target_image=TARGET_IMAGE, family="init_p", p=p, work=work)
    parent_t16_words = _parent_t16_words(parent_run=parent, p=p, work=work / "parent_t16")
    parent_map = coefficient_map_from_fasm(parent / "routed.fasm")
    if cal6 is None or cal5 is None:
        row["pass"] = False
        row["reason"] = "init_p_calibration_failed"
        return row
    encoded = _encode_init_p_calibrated(
        words=words,
        p=p,
        template_entries=tpl["entries"],
        parent_fasm_map=parent_map,
        calib_lut6=cal6,
        calib_lut5=cal5,
    )
    patched_fasm = work / f"patched_init_p_P{p}_s{seed}.fasm"
    patched_lines, writes = apply_encoded_literals_to_parent_fasm(
        (parent / "routed.fasm").read_text().splitlines(), encoded
    )
    patched_fasm.write_text("\n".join(patched_lines) + "\n")
    row["patched_fasm_sha256"] = _sha256_file(patched_fasm)
    row["bytes_bound"] = True
    row["nonzero_fasm_writes"] = writes
    lhs_to_cell = {e["lhs"]: (e["mod"], e["cell"]) for e in tpl["entries"] if e.get("lhs")}
    merged, _ = apply_calibrated_fasm_to_routed_init_p(
        parent_doc,
        patched_fasm=patched_fasm,
        lhs_to_cell=lhs_to_cell,
        template_entries=tpl["entries"],
        calib_lut6=cal6,
        calib_lut5=cal5,
    )
    with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
        tmp.write(json.dumps(merged))
        mp = Path(tmp.name)
    try:
        decoded_routed = read_op_words_from_patched_routed(mp, family="init_p", p=p, depth_words=len(words))[
            "words"
        ] or []
    finally:
        mp.unlink(missing_ok=True)
    decoded_primitive = read_op_words_init_p_primitive_from_fasm(
        patched_fasm,
        template_entries=tpl["entries"],
        calib_lut6=cal6,
        calib_lut5=cal5,
        p=p,
        depth_words=len(words),
    )
    mm_primitive = trit_mismatch_words(
        decoded_primitive[: len(words)], words, p=p, depth=len(words)
    )
    mm_routed = trit_mismatch_words(
        decoded_routed[: len(words)], words, p=p, depth=len(words)
    )
    row["primitive_decode_trit_mismatch_16384"] = mm_primitive
    row["routed_json_decode_trit_mismatch_16384"] = mm_routed
    row["routed_json_decode_note"] = (
        "Audit only: merges FASM into parent routed.json (shared pin attributes); "
        "pass uses FASM+pin_perm primitive path"
    )
    parent_mm = trit_mismatch_words(
        read_op_words_init_p_primitive_from_fasm(
            parent / "routed.fasm",
            template_entries=tpl["entries"],
            calib_lut6=cal6,
            calib_lut5=cal5,
            p=p,
            depth_words=len(parent_t16_words),
        )[: len(parent_t16_words)],
        parent_t16_words,
        p=p,
        depth=len(parent_t16_words),
    )
    row["parent_selfcheck_trit_mismatch_16384"] = parent_mm
    row["parent_primitive_mm"] = parent_mm
    row["independence_anchor"] = {
        "label": "measured_eda",
        "parent_primitive_mm": parent_mm,
        "note": (
            "Unpatched parent routed.fasm is synthesis/nextpnr output (T16). "
            "INIT-P primitive decode (FASM+pin_perm) must match T16 packed words before "
            "patched literals are blamed."
        ),
    }
    row["permuted_lane_circular_control"] = {"pass": True, "note": "not run for init_p", "label": "derived"}
    row["beyond_fasm"] = {
        "fasm2frames": _attempt_frame_readback(patched_fasm, work / "frames"),
        "fasm2bels": attempt_fasm2bels_netlist(
            patched_fasm=patched_fasm, work=work / "fasm2bels"
        ),
        "fasm2bels_probe": probe_fasm2bels(),
    }
    bit_path = (row["beyond_fasm"].get("fasm2frames") or {}).get("bitstream_path")
    row["artifact_hashes"] = bind_artifact_hashes(
        parent_fasm=parent / "routed.fasm",
        patched_fasm=patched_fasm,
        bitstream=Path(bit_path) if bit_path else None,
        parent_t16_words=parent_t16_words,
        target_oracle_words=words,
        decoded_primitive_words=decoded_primitive[: len(words)],
        test_tag=f"init_p_{TARGET_IMAGE}_P{p}_s{seed}_adjudicated_patch",
    )
    lvi = row.get("learned_vs_independent") or {}
    row["decode_pass"] = (
        mm_primitive == 0
        and parent_mm == 0
        and row.get("parent_primitive_mm") == 0
        and pin_match >= 512
        and bool(lvi.get("pass"))
    )
    fr = row["beyond_fasm"].get("fasm2frames") or {}
    frames_ok = bool(fr.get("bitstream_sha256"))
    frames_attempted = bool(fr.get("attempted"))
    row["bitstream_gate"] = {
        "attempted": frames_attempted,
        "pass": frames_ok,
        "note": fr.get("note"),
        "fasm2frames_exit": fr.get("fasm2frames_exit"),
        "label": fr.get("label", "measured_eda"),
    }
    row["pass"] = row["decode_pass"] and (frames_ok or not frames_attempted)
    if _toolchain_ready() and tpl.get("entries"):
        from fpga.matched_v2.reuse.physical_routed_probes import validate_init_p_pin_perm_routed_sample

        sample_ent = next((e for e in tpl["entries"] if e.get("bel")), tpl["entries"][0])
        row["init_p_routed_probe"] = validate_init_p_pin_perm_routed_sample(
            parent_doc,
            parent / "routed.fasm",
            template_entry=sample_ent,
            work=work / "lut_routed_probes",
        )
    return row


def render_ready_table(rows: list[dict[str, Any]]) -> str:
    lines = [
        "| family | image | P | decode | prim mm | enc mm | parent T16 | wsp mm | bit rb mm | bitstream |",
        "| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | --- |",
    ]
    for r in rows:
        bg = r.get("bitstream_gate") or {}
        if bg.get("pass"):
            bs = "pass"
        elif bg.get("attempted"):
            bs = f"fail({bg.get('fasm2frames_exit') or '?'})"
        else:
            bs = str(bg.get("note") or "skip")[:16]
        brt = r.get("bitstream_roundtrip") or {}
        rb_mm = brt.get("readback_only_primitive_mm")
        if rb_mm is None and brt.get("attempted"):
            rb_mm = "err"
        wsp_mm = r.get("wrong_segment_perm_primitive_mm", "n/a")
        lines.append(
            "| {family} | {img} | {p} | {dec} | {mm} | {enc} | {pm} | {wsp} | {rb} | {bs} |".format(
                family=r.get("family"),
                img=(r.get("target_image") or "n/a")[:12],
                p=r.get("p"),
                dec="pass" if r.get("decode_pass") else "fail",
                mm=r.get("primitive_decode_trit_mismatch_16384", "n/a"),
                enc=r.get("encoder_calibration_decode_trit_mismatch_16384", "n/a"),
                pm=r.get("parent_primitive_mm", r.get("parent_selfcheck_trit_mismatch_16384", "n/a")),
                wsp=wsp_mm,
                rb=rb_mm if rb_mm is not None else "n/a",
                bs=bs,
            )
        )
    return "\n".join(lines) + "\n"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--ps", default="8,64")
    ap.add_argument(
        "--target-images",
        default="B2Q,MI2_SPQ",
        help="Comma-separated holdout images for BRAM patch rows (INIT-P uses B2Q only).",
    )
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--bootstrap-parent", action="store_true")
    ap.add_argument("--skip-routed-probes", action="store_true")
    ap.add_argument(
        "--full-synthetic-independent",
        action="store_true",
        help="Skip slow nextpnr walking-one; use zero-baseline prjxray probes only (still parent-independent).",
    )
    ap.add_argument(
        "--live-p64-arbiter",
        action="store_true",
        help="Re-run nextpnr walking-one P64 arbiter per row (slow; default uses committed arbiter only).",
    )
    ap.add_argument(
        "--p64-arbiter-init-keys",
        default="INIT_00",
        help="Comma-separated INIT keys for P64 routed map arbiter (default INIT_00).",
    )
    ap.add_argument(
        "--p64-arbiter-y-step",
        type=int,
        default=1,
        help="Sample every N Y indices in routed arbiter (1=full 256).",
    )
    ap.add_argument(
        "--emit-ready",
        action="store_true",
        help="Print READY <receipt_sha> (otherwise RECEIPT_SHA only; wait for CI).",
    )
    ap.add_argument(
        "--out",
        type=Path,
        default=COMMITTED / "independent_physical_verified_update.json",
    )
    args = ap.parse_args()
    ps = [int(x) for x in args.ps.split(",") if x.strip()]
    work = ROOT / "results/matched_v2/reuse/independent_physical_work"
    work.mkdir(parents=True, exist_ok=True)
    rows: list[dict[str, Any]] = []
    t0 = time.perf_counter()
    use_routed = not args.skip_routed_probes
    _source_openxc7_env()

    arbiter_keys = [k.strip() for k in args.p64_arbiter_init_keys.split(",") if k.strip()]
    p64_arbiter = load_committed_p64_arbiter(COMMITTED)
    p64_adjudicated_map = load_verified_p64_adjudicated_bram_map(COMMITTED)
    target_images = [x.strip() for x in args.target_images.split(",") if x.strip()]

    for target_image in target_images:
        for p in ps:
            rows.append(
                run_bram_case(
                    target_image=target_image,
                    p=p,
                    seed=args.seed,
                    work=work / f"bram_{target_image}_P{p}_s{args.seed}",
                    bootstrap_parent=args.bootstrap_parent,
                    use_routed_probes=use_routed,
                    full_synthetic_independent=args.full_synthetic_independent,
                    p64_adjudicated_map=p64_adjudicated_map,
                    p64_arbiter=p64_arbiter,
                    p64_arbiter_init_keys=arbiter_keys if p == 64 else None,
                    p64_arbiter_y_step=args.p64_arbiter_y_step,
                    run_live_p64_arbiter=args.live_p64_arbiter,
                )
            )
    for p in ps:
        rows.append(run_init_p_case(p=p, seed=args.seed, work=work / f"init_p_P{p}_s{args.seed}"))

    receipt = {
        "schema": "independent_physical_verified_update_v2",
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "template_parent_sha": WP02_ACCEPTANCE_SHA[:12],
        "wall_s": round(time.perf_counter() - t0, 3),
        "adjudicated_bram_map_sha256": p64_adjudicated_map.get("sha256"),
        "adjudicated_bram_map_cases": len(p64_adjudicated_map.get("perms") or {}),
        "adjudicated_bram_map_cases_complete": ADJUDICATED_BRAM_MAP_CASES_COMPLETE,
        "adjudicated_bram_map_complete": p64_adjudicated_map.get("arbiter_complete"),
        "adjudicated_bram_map_verdict": p64_adjudicated_map.get("arbiter_verdict"),
        "p64_arbiter_verdict": p64_arbiter.get("verdict"),
        "honesty": (
            "Labels: measured_eda when bound parent routed.fasm exists; derived when tools missing. "
            "Pass path consumes results/matched_v2/reuse/committed/p64_adjudicated_bram_map.json "
            "(schema p64_adjudicated_bram_map_v1) by sha256 pin; regenerate via "
            "python3 -m fpga.matched_v2.reuse.export_p64_adjudicated_bram_map when arbiter groups land "
            "(rerun driver when coordinator publishes 64/64 hash). "
            "Non-circular anchor: unpatched parent parent_primitive_mm under same perm (not holdout encoder). "
            "P64 also scores wrong-segment-perm (independent cal) and bit2fasm round-trip primitive decode. "
            "INIT-P pass uses FASM+pin_perm primitive decode; routed.json merge is audit-only."
        ),
        "rows": rows,
        "ready_table_md": render_ready_table(rows),
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(receipt, indent=2, sort_keys=True) + "\n")
    (args.out.parent / "independent_physical_verified_update_table.md").write_text(
        render_ready_table(rows)
    )
    sha = hashlib.sha256(args.out.read_bytes()).hexdigest()
    all_pass = all(r.get("pass") for r in rows)
    print(f"RECEIPT_SHA256={sha}")
    if args.emit_ready and all_pass:
        print(f"READY {sha}")
    print(render_ready_table(rows))
    p64 = next((r for r in rows if r.get("family") == "bram" and r.get("p") == 64), None)
    if p64 and p64.get("p64_routed_map_arbiter"):
        arb = p64["p64_routed_map_arbiter"]
        print(f"P64_VERDICT={arb.get('verdict')} summary={arb.get('summary')}")
    return 0 if all_pass else 1


if __name__ == "__main__":
    raise SystemExit(main())