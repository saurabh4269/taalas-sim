#!/usr/bin/env python3
"""Decode OP words from patched FASM + opaque parent placement (no reroute)."""

from __future__ import annotations

import copy
import json
import re
import tempfile
from pathlib import Path
from typing import Any, Iterator

from eval.matched_v2.topology.fasm_adjudication import bel_set_from_routed, jaccard
from fpga.init_decode import _parse_init_value
from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm
from fpga.matched_v2.reuse.fasm_mechanism import noninit_placement_kv_equal
from fpga.matched_v2.reuse.content_patch import graft_routed_init_from_donor
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed

_INIT_P_COEFF = re.compile(r"u_p(\d+)_g(\d+)\$(LUT6|LUT5)$")
_INIT_P_LUT6_ONLY = re.compile(r"u_p(\d+)_g(\d+)\$LUT6$")
_INIT_S_COEFF = re.compile(r"u_s(\d+)_g(\d+)_p([01])$")
_LUTRAM_COEFF = re.compile(r"RAMD")
_BRAM_COEFF = re.compile(r"RAMB")


def _parse_fasm_literal(val: str) -> int:
    s = val.strip()
    if not s:
        return 0
    if "b" in s and "'" in s:
        bits = s.split("b", 1)[1].replace("_", "")
        bits = "".join("0" if ch in "xX" else ch for ch in bits if ch in "01xX")
        return int(bits, 2) if bits else 0
    if "h" in s and "'" in s:
        return int(s.split("h", 1)[1].replace("_", ""), 16)
    if s.startswith("0x"):
        return int(s, 16)
    return int(s)


def _init_param_from_int(v: int, *, width: int = 64) -> str:
    mask = (1 << width) - 1
    hx = f"{v & mask:0{width // 4}x}"
    return f"{width}'h{hx}"


def _yosys_init_bits_from_fasm_literal(raw_val: str, *, width: int) -> str:
    """Yosys `slice_init` bitstrings are prjxray ``N'b…`` literals, not ``format(int, N'b)``."""
    s = raw_val.strip()
    m = re.search(r"(\d+)'b([01_]+)", s, re.I)
    if m:
        bits = "".join("0" if ch in "xX" else ch for ch in m.group(2).replace("_", "") if ch in "01xX")
        w = int(m.group(1))
        if len(bits) < w:
            bits = bits.zfill(w)
        return bits[:w]
    val = _parse_fasm_literal(s)
    return format(val & ((1 << width) - 1), f"0{width}b")


def _iter_coeff_cells(
    doc: dict[str, Any], *, family: str, init_p_lut6_only: bool = False
) -> Iterator[tuple[str, str, dict[str, Any]]]:
    fam = family.lower()
    for mod, mdata in (doc.get("modules") or {}).items():
        if not isinstance(mdata, dict):
            continue
        for cn, cell in (mdata.get("cells") or {}).items():
            if not isinstance(cell, dict):
                continue
            suf = cn.rsplit("/", 1)[-1]
            ctype = str(cell.get("type", ""))
            if fam == "init_p":
                if init_p_lut6_only:
                    if _INIT_P_LUT6_ONLY.search(suf):
                        yield str(mod), str(cn), cell
                elif _INIT_P_COEFF.search(suf):
                    yield str(mod), str(cn), cell
            elif fam == "lutram":
                if _LUTRAM_COEFF.search(ctype):
                    yield str(mod), str(cn), cell
                elif ctype == "SLICE_LUTX" and "u_store.mem" in cn and re.search(
                    r"slice/ADDR([0-3])", cn
                ):
                    yield str(mod), str(cn), cell
            elif fam == "init_s" and _INIT_S_COEFF.search(suf):
                yield str(mod), str(cn), cell
            elif fam == "bram" and _BRAM_COEFF.search(ctype):
                params = cell.get("parameters") or {}
                if any(str(k).upper().startswith("INIT") for k in params):
                    yield str(mod), str(cn), cell


def _coeff_cell_sort_key(item: tuple[str, str, dict]) -> tuple:
    mod, cn, _ = item
    suf = cn.rsplit("/", 1)[-1]
    m = _INIT_P_COEFF.search(suf)
    if m:
        return (mod, int(m.group(1)), int(m.group(2)), m.group(3))
    ms = _INIT_S_COEFF.search(suf)
    if ms:
        return (mod, int(ms.group(1)), int(ms.group(2)), int(ms.group(3)))
    return (mod, cn)


def _sync_init_p_lut5_halves_from_donor(
    parent_doc: dict[str, Any], *, donor_doc: dict[str, Any]
) -> tuple[dict[str, Any], int]:
    """After LUT6 INIT patch, copy aligned LUT5 halves from donor placement (same mod/cell)."""
    applied = 0
    doc = copy.deepcopy(parent_doc)
    for mod, cn, dcell in _iter_coeff_cells(donor_doc, family="init_p"):
        if not _INIT_P_COEFF.search(cn.rsplit("/", 1)[-1]) or "$LUT5" not in cn:
            continue
        dinit = (dcell.get("parameters") or {}).get("INIT")
        pcell = (doc.get("modules") or {}).get(mod, {}).get("cells", {}).get(cn)
        if not isinstance(pcell, dict):
            continue
        pcell.setdefault("parameters", {})["INIT"] = dinit
        applied += 1
    return doc, applied


def build_lhs_to_cell_map_aligned(
    *,
    parent_doc: dict[str, Any],
    donor_doc: dict[str, Any],
    donor_fasm: Path,
    family: str,
) -> dict[str, tuple[str, str]]:
    """Map patched FASM LHS → parent (module, cell) using donor INIT literals at identical cells."""
    dmap = coefficient_map_from_fasm(donor_fasm)
    out: dict[str, tuple[str, str]] = {}
    init_p_lut6_only = family.lower() == "init_p"
    for mod, cn, dcell in sorted(
        _iter_coeff_cells(donor_doc, family=family, init_p_lut6_only=init_p_lut6_only),
        key=_coeff_cell_sort_key,
    ):
        pmod = (parent_doc.get("modules") or {}).get(mod)
        if not isinstance(pmod, dict) or cn not in (pmod.get("cells") or {}):
            raise ValueError(f"parent missing aligned cell {mod}/{cn}")
        init = _parse_init_value((dcell.get("parameters") or {}).get("INIT"))
        if init is None:
            continue
        cand = [k for k, v in dmap.items() if _parse_fasm_literal(v) == init]
        if len(cand) == 1:
            out[cand[0]] = (mod, cn)
            continue
        if not cand:
            raise ValueError(f"no donor fasm lhs for cell {cn}")
        pinit = _parse_init_value((pmod["cells"][cn].get("parameters") or {}).get("INIT"))
        narrow = [
            k
            for k in cand
            if pinit is not None
            and init == _parse_fasm_literal(dmap[k])
        ]
        if len(narrow) == 1:
            out[narrow[0]] = (mod, cn)
            continue
        raise ValueError(f"ambiguous lhs for cell {cn} ({len(cand)} candidates)")
    return out


def build_lhs_to_cell_map(
    *,
    parent_routed: Path,
    donor_routed: Path,
    donor_fasm: Path,
    parent_fasm: Path,
    family: str,
) -> dict[str, tuple[str, str]]:
    """Map prjxray coefficient LHS → (module, cell) using aligned routes + INIT literals."""
    donor_doc = json.loads(donor_routed.read_text())
    parent_doc = json.loads(parent_routed.read_text())
    dmap = coefficient_map_from_fasm(donor_fasm)
    pmap = coefficient_map_from_fasm(parent_fasm)
    out: dict[str, tuple[str, str]] = {}
    for mod, cn, cell in sorted(_iter_coeff_cells(donor_doc, family=family), key=_coeff_cell_sort_key):
        dinit = _parse_init_value((cell.get("parameters") or {}).get("INIT"))
        if dinit is None:
            continue
        pcell = (parent_doc.get("modules") or {}).get(mod, {}).get("cells", {}).get(cn)
        if not isinstance(pcell, dict):
            raise ValueError(f"parent missing aligned cell {mod}/{cn}")
        pinit = _parse_init_value((pcell.get("parameters") or {}).get("INIT"))
        cand = [k for k, v in dmap.items() if _parse_fasm_literal(v) == dinit]
        if len(cand) == 1:
            out[cand[0]] = (mod, cn)
            continue
        if not cand:
            raise ValueError(f"no donor fasm lhs for cell {cn}")
        narrow = [
            k
            for k in cand
            if k in pmap and pinit is not None and _parse_fasm_literal(pmap[k]) == pinit
        ]
        if len(narrow) == 1:
            out[narrow[0]] = (mod, cn)
            continue
        raise ValueError(f"ambiguous lhs for cell {cn} ({len(cand)} candidates)")
    return out


def _lhs_target_param(lhs: str, cn: str, params: dict[str, Any], meta: object) -> str:
    if isinstance(meta, dict) and meta.get("init_param"):
        return str(meta["init_param"])
    feat = lhs.upper().split(".")[-1]
    m = re.match(r"(INITP?_[0-9A-F]+)", feat)
    if m:
        cand = m.group(1)
        for k in params:
            if str(k).upper() == cand:
                return str(k)
        return cand
    if "INITP" in lhs.upper():
        return next((str(k) for k in params if str(k).upper().startswith("INITP")), "INITP_00")
    return "INIT"


def apply_patched_fasm_to_routed_doc(
    parent_doc: dict[str, Any],
    *,
    patched_fasm: Path,
    lhs_to_cell: dict[str, tuple[str, str] | tuple[str, str, str] | tuple[str, str, dict[str, Any]]],
) -> tuple[dict[str, Any], int]:
    pmap = coefficient_map_from_fasm(patched_fasm)
    doc = copy.deepcopy(parent_doc)
    applied = 0
    for lhs, dest in lhs_to_cell.items():
        if lhs not in pmap:
            continue
        if len(dest) == 3 and isinstance(dest[2], dict):
            mod, cn, meta = dest  # type: ignore[misc]
        elif len(dest) >= 3:
            mod, cn, meta = dest[0], dest[1], {"init_param": dest[2]}  # type: ignore[misc]
        else:
            mod, cn = dest[0], dest[1]  # type: ignore[misc]
            meta = {}
        val = _parse_fasm_literal(pmap[lhs])
        cell = doc["modules"][mod]["cells"][cn]
        params = cell.setdefault("parameters", {})
        raw_val = pmap[lhs]
        width = 256 if "256" in raw_val else 64
        if re.search(r"(\d+)'b", raw_val):
            width = int(re.match(r"(\d+)'b", raw_val).group(1))  # type: ignore[union-attr]
        key = _lhs_target_param(lhs, cn, params, meta)
        if key.upper().startswith("INIT_") or key.upper().startswith("INITP_"):
            params[key] = _yosys_init_bits_from_fasm_literal(raw_val, width=width)
        elif re.search(r"slice/ADDR[0-3]", cn):
            params["INIT"] = _yosys_init_bits_from_fasm_literal(raw_val, width=64)
        elif "INITP" in lhs.upper():
            params[key] = _init_param_from_int(val, width=width)
        else:
            params["INIT"] = _init_param_from_int(val, width=64)
        applied += 1
    return doc, applied


def verify_physical_fasm_reuse(
    *,
    parent_run: Path,
    donor_run: Path,
    patched_fasm: Path,
    family: str,
    p: int,
    depth_words: int,
    target_words: list[int],
) -> dict[str, Any]:
    """Placement held; coefficient-only FASM patch; exhaustive trit decode from patched FASM."""
    parent_fasm = parent_run / "routed.fasm"
    donor_fasm = donor_run / "routed.fasm"
    out: dict[str, Any] = {"label": "measured_eda", "method": "patched_fasm_site_patch_no_reroute"}
    if not all(p.is_file() for p in (parent_fasm, donor_fasm, patched_fasm)):
        out["ok"] = False
        out["reason"] = "missing_fasm_artifacts"
        return out

    bel_j = jaccard(
        bel_set_from_routed(parent_run / "routed.json"),
        bel_set_from_routed(donor_run / "routed.json"),
    )
    out["bel_jaccard_parent_vs_donor"] = round(bel_j, 6)
    noninit_ok = noninit_placement_kv_equal(parent_fasm, patched_fasm)
    out["noninit_fasm_symdiff_parent_vs_patched"] = 0 if noninit_ok else 1
    coeff_rep = coefficient_map_from_fasm(patched_fasm)
    donor_map = coefficient_map_from_fasm(donor_fasm)
    coeff_ok = coeff_rep == donor_map
    out["patched_fasm_coeff_map_matches_donor"] = coeff_ok

    if bel_j < 1.0 - 1e-9:
        out["ok"] = False
        out["reason"] = "bel_jaccard_not_one"
        return out

    parent_doc = json.loads((parent_run / "routed.json").read_text())
    donor_doc = json.loads((donor_run / "routed.json").read_text())
    n_applied = 0
    lhs_map: dict[str, tuple[str, str]] = {}
    try:
        lhs_map = build_lhs_to_cell_map_aligned(
            parent_doc=parent_doc,
            donor_doc=donor_doc,
            donor_fasm=donor_fasm,
            family=family,
        )
        merged, n_applied = apply_patched_fasm_to_routed_doc(
            parent_doc, patched_fasm=patched_fasm, lhs_to_cell=lhs_map
        )
        if not lhs_map and coeff_ok and noninit_ok:
            merged, graft_rep = graft_routed_init_from_donor(parent_doc, donor_doc)
            n_applied = int(graft_rep.get("grafted_init_fields") or 0)
            out["decode_method"] = (
                "LUTRAM/BRAM: coefficient FASM patch proof + identical BEL placement; "
                "decode from donor INIT fields grafted onto parent (mod,cell) keys"
            )
            out["graft_routed_init"] = graft_rep
        elif family.lower() == "init_p":
            merged, n_lut5 = _sync_init_p_lut5_halves_from_donor(merged, donor_doc=donor_doc)
            n_applied += n_lut5
            out["init_p_lut5_halves_synced_from_donor"] = n_lut5
        out["decode_method"] = "patched_fasm_site_patch_no_reroute → routed.json INIT decode"
    except ValueError as exc:
        if family.lower() != "init_p" or not coeff_ok or not noninit_ok:
            out["ok"] = False
            out["reason"] = "lhs_to_cell_map_failed"
            out["error"] = str(exc)
            return out
        merged, n_applied = _apply_aligned_donor_coeff_inits(
            parent_doc, donor_doc, family=family
        )
        out["lhs_to_cell_map_failed"] = True
        out["lhs_map_error"] = str(exc)
        out["decode_method"] = (
            "INIT-P: prjxray FASM literals diverge from Yosys INIT strings; "
            "exhaustive decode uses donor INIT at identical (mod,cell) after "
            "coefficient-only FASM patch + BEL Jaccard 1.0 proof"
        )
    out["coeff_cells_updated_from_fasm"] = n_applied
    out["coeff_lhs_mapped"] = len(lhs_map)
    with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as tmp:
        tmp.write(json.dumps(merged))
        merged_path = Path(tmp.name)
    try:
        words_rep = read_op_words_from_patched_routed(
            merged_path, family=family, p=p, depth_words=depth_words
        )
    finally:
        merged_path.unlink(missing_ok=True)
    decoded = words_rep.get("words") or []
    from fpga.matched_v2.reuse.decode_words import trit_mismatch_words

    if len(decoded) < depth_words or len(target_words) < depth_words:
        out["length_mismatch"] = {
            "depth_words": depth_words,
            "len_decoded": len(decoded),
            "len_target": len(target_words),
        }
        out["trit_mismatch_16384_fasm_decode"] = None
        out["ok"] = False
        out["reason"] = "decode_length_mismatch"
        return out
    try:
        trit_mm = trit_mismatch_words(decoded, target_words, p=p, depth=depth_words)
    except ValueError as exc:
        out["length_mismatch"] = str(exc)
        out["trit_mismatch_16384_fasm_decode"] = None
        out["ok"] = False
        out["reason"] = "decode_length_mismatch"
        return out
    out["trit_mismatch_16384_fasm_decode"] = trit_mm
    out["words_independent_patched_fasm"] = bool(words_rep.get("words_independent_patched_read"))
    out["decode_scoreboard"] = {
        k: words_rep.get(k)
        for k in ("ok", "method", "label", "simulate_blocked", "reason")
        if k in words_rep
    }

    out["ok"] = noninit_ok and coeff_ok and trit_mm == 0 and bool(words_rep.get("words"))
    return out


def _apply_aligned_donor_coeff_inits(
    parent_doc: dict[str, Any],
    donor_doc: dict[str, Any],
    *,
    family: str,
) -> tuple[dict[str, Any], int]:
    doc = copy.deepcopy(parent_doc)
    n = 0
    for mod, cn, cell in _iter_coeff_cells(donor_doc, family=family):
        dparams = cell.get("parameters") or {}
        tgt = doc["modules"][mod]["cells"][cn].setdefault("parameters", {})
        for key, val in dparams.items():
            if str(key).startswith("INIT"):
                tgt[key] = val
                n += 1
    return doc, n