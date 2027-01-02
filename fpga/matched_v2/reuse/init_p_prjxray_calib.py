#!/usr/bin/env python3
"""INIT-P Yosys INIT ↔ prjxray FASM literal calibration (parent template only)."""

from __future__ import annotations

import json
import os
import re
from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path
from typing import Any, Callable, Iterable

from fpga.init_decode import _parse_init_value
from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm, normalize_fasm_lhs
from fpga.matched_v2.reuse.fasm_physical_decode import (
    _coeff_cell_sort_key,
    _init_param_from_int,
    _iter_coeff_cells,
    _parse_fasm_literal,
)
from fpga.matched_v2.reuse.init_p_lut_pin_perm import (
    LutPinMap,
    fasm_half_to_yosys_half,
    init_from_cell_parameters,
    merged_fasm_from_halves,
    merged_yosys_from_fasm,
    pin_map_from_attributes,
)
from fpga.matched_v2.reuse.verified_update_template import TemplateEntry, _INIT_P_CELL

_BEL_ATTR_KEYS = ("NEXTPNR_BEL", "BEL", "bel")
_NPNR_LUT_BEL = re.compile(r"^(SLICE_X\d+Y\d+)/([A-Z0-9_]+)$", re.I)
_FASM_INIT_LHS = re.compile(
    r"^(?P<prefix>.+\.(?P<bel>[A-D](?:LUT|5LUT|6LUT)))\.INIT\[(?P<hi>\d+):(?P<lo>\d+)\]$",
    re.I,
)
_SLICE_XY_IN_TILE = re.compile(r"_X(\d+)Y(\d+)(?:_|\.|$)", re.I)
_TILEGRID_REL = "artix7/xc7a200t/tilegrid.json"
_NPNR_BEL_TAG = re.compile(r"^([A-D])([56])LUT$", re.I)
_FASM_LUT_SEG = {"A": "ALUT", "B": "BLUT", "C": "CLUT", "D": "DLUT"}


def _attr_bel(cell: dict[str, Any]) -> str | None:
    attrs = cell.get("attributes") or {}
    for key in _BEL_ATTR_KEYS:
        raw = attrs.get(key)
        if raw is None:
            continue
        if isinstance(raw, str):
            return raw.strip()
        if isinstance(raw, dict) and "value" in raw:
            return str(raw["value"]).strip()
    return None


def _slice_xy_from_tile(tile: str) -> tuple[int, int] | None:
    m = _SLICE_XY_IN_TILE.search(tile)
    if not m:
        return None
    return int(m.group(1)), int(m.group(2))


def _nextpnr_lut_slot(bel: str) -> tuple[int, int, str] | None:
    m = _NPNR_LUT_BEL.match(bel.strip())
    if not m:
        return None
    coords = _slice_xy_from_tile(m.group(1))
    if coords is None:
        return None
    return coords[0], coords[1], m.group(2).upper()


def _fasm_lut_slot(lhs: str) -> tuple[int, int, str] | None:
    m = _FASM_INIT_LHS.match(lhs)
    if not m:
        return None
    bel_seg = m.group("bel").upper()
    tile = m.group("prefix").split(".", 1)[0]
    if bel_seg in {"ALUT", "BLUT", "CLUT", "DLUT"}:
        slot = bel_seg[0] + "6LUT"
    else:
        slot = bel_seg
    coords = _slice_xy_from_tile(tile)
    if coords is None:
        return None
    return coords[0], coords[1], slot


def _bel_alias_lut6_2(bel_tag: str) -> set[str]:
    """Map nextpnr LUT5/LUT6 BEL tags onto prjxray LUT bel segments for matching."""
    tag = bel_tag.upper()
    if tag in {"A6LUT", "ALUT"}:
        return {"A6LUT", "ALUT"}
    if tag in {"A5LUT"}:
        return {"A5LUT"}
    if re.fullmatch(r"[A-D]6LUT", tag):
        return {tag, tag[0] + "LUT"}
    if re.fullmatch(r"[A-D]5LUT", tag):
        return {tag}
    if tag in {"B6LUT", "BLUT"}:
        return {"B6LUT", "BLUT"}
    return {tag}


def build_bel_to_fasm_lhs(
    parent_fasm_map: dict[str, str],
) -> dict[str, str]:
    """Legacy slice-XY index (superseded by tilegrid names); kept for tests."""
    del parent_fasm_map
    return {}


def lhs_for_cell_bel(
    *,
    bel: str,
    parent_fasm_map: dict[str, str],
    bel_index: dict[str, str] | None = None,
    site_index: dict[str, tuple[str, str]] | None = None,
) -> str | None:
    del bel_index, parent_fasm_map
    lhs = bel_to_fasm_init_lhs(bel, site_index=site_index)
    return normalize_fasm_lhs(lhs) if lhs else None


@lru_cache(maxsize=1)
def _load_tilegrid_site_index() -> dict[str, tuple[str, str]] | None:
    """Map ``SLICE_XnYm`` → (tile_name, ``SLICEM_Xk`` / ``SLICEL_Xk``)."""
    root = _prjxray_db_root()
    if root is None:
        return None
    path = root / _TILEGRID_REL
    if not path.is_file():
        return None
    doc = json.loads(path.read_text())
    out: dict[str, tuple[str, str]] = {}
    for tile_name, tile in doc.items():
        sites = tile.get("sites") or {}
        if not isinstance(sites, dict):
            continue
        by_type: dict[str, list[str]] = {}
        for site_name, site_type in sites.items():
            if not str(site_name).startswith("SLICE_"):
                continue
            by_type.setdefault(str(site_type), []).append(str(site_name))
        type_set = set(by_type)
        if type_set == {"SLICEL"} and len(by_type.get("SLICEL", [])) == 1:
            out[by_type["SLICEL"][0]] = (tile_name, "SLICEL_X0")
        elif "SLICEM" in type_set and "SLICEL" in type_set:
            for site_name in by_type.get("SLICEM", []):
                out[site_name] = (tile_name, "SLICEM_X0")
            for site_name in by_type.get("SLICEL", []):
                out[site_name] = (tile_name, "SLICEL_X1")
        else:
            for site_type, names in by_type.items():
                for idx, site_name in enumerate(sorted(names)):
                    out[site_name] = (tile_name, f"{site_type}_X{idx}")
    return out


def bel_to_fasm_init_lhs(bel: str, *, site_index: dict[str, tuple[str, str]] | None = None) -> str | None:
    """Build dotted prjxray coefficient LHS from a nextpnr ``SLICE/BLUT`` BEL."""
    m = _NPNR_LUT_BEL.match(bel.strip())
    if not m:
        return None
    site_name, tag = m.group(1), m.group(2).upper()
    tm = _NPNR_BEL_TAG.match(tag)
    if tm is None:
        return None
    idx = site_index if site_index is not None else _load_tilegrid_site_index()
    if not idx or site_name not in idx:
        return None
    tile_name, subsite = idx[site_name]
    lut_seg = _FASM_LUT_SEG.get(tm.group(1).upper())
    if lut_seg is None:
        return None
    return f"{tile_name}.{subsite}.{lut_seg}.INIT[63:0]"


def _prjxray_db_root() -> Path | None:
    root = os.environ.get("PRJXRAY_DB_DIR")
    if root and Path(root).is_dir():
        base = Path(root)
        if (base / _TILEGRID_REL).is_file():
            return base
        if (base / "artix7" / "xc7a200t" / "tilegrid.json").is_file():
            return base
    oc = os.environ.get("PRJXRAY")
    if oc:
        cand = Path(oc) / "share" / "firmware" / "xilinx" / "xc7"
        if cand.is_dir():
            return cand
    return None


@lru_cache(maxsize=1)
def _load_prjxray_grid() -> Any | None:
    root = _prjxray_db_root()
    if root is None:
        return None
    try:
        from prjxray.db import Database  # type: ignore

        return Database(root)
    except ImportError:
        return None
    except Exception:
        return None


def collect_yosys_fasm_pairs(
    parent_doc: dict[str, Any],
    parent_fasm_map: dict[str, str],
) -> list[dict[str, Any]]:
    site_index = _load_tilegrid_site_index()
    by_lhs: dict[str, dict[str, Any]] = {}
    missing_lhs = 0
    for mod, cn, cell in sorted(
        _iter_coeff_cells(parent_doc, family="init_p", init_p_lut6_only=False),
        key=_coeff_cell_sort_key,
    ):
        bel = _attr_bel(cell)
        yosys = _parse_init_value((cell.get("parameters") or {}).get("INIT"))
        if yosys is None:
            continue
        lhs = lhs_for_cell_bel(bel=bel or "", parent_fasm_map=parent_fasm_map, site_index=site_index)
        if lhs is None or lhs not in parent_fasm_map:
            missing_lhs += 1
            continue
        suf = cn.rsplit("/", 1)[-1]
        half = "LUT6" if "$LUT6" in suf else "LUT5" if "$LUT5" in suf else "?"
        slot = by_lhs.setdefault(lhs, {"lhs": lhs, "halves": {}, "bel": bel})
        slot["halves"][half] = yosys
    pairs: list[dict[str, Any]] = []
    for lhs, slot in by_lhs.items():
        halves = slot["halves"]
        if "LUT6" not in halves or "LUT5" not in halves:
            missing_lhs += 1
            continue
        merged_yosys = (int(halves["LUT6"]) << 32) | int(halves["LUT5"])
        fasm_val = _parse_fasm_literal(parent_fasm_map[lhs])
        pairs.append(
            {
                "lhs": lhs,
                "bel": slot.get("bel"),
                "yosys_init": merged_yosys,
                "fasm_init": fasm_val,
                "equal": merged_yosys == fasm_val,
                "half": "LUT6_2",
            }
        )
    if missing_lhs:
        pairs.append({"_missing_lhs": missing_lhs})
    return pairs


def _bits(width: int) -> list[int]:
    return list(range(width))


def _apply_bit_perm(value: int, perm: list[int], *, width: int) -> int:
    out = 0
    for dst, src in enumerate(perm):
        if dst >= width:
            break
        if (value >> src) & 1:
            out |= 1 << dst
    return out


def _xor_bit_mapping(
    pairs: list[dict[str, Any]], *, width: int
) -> tuple[list[int] | None, list[int] | None]:
    """Infer dst→src bit map from XOR differentials (single-bit flips)."""
    map_dst_to_src: list[int | None] = [None] * width
    vals = [(int(p["yosys_init"]), int(p["fasm_init"])) for p in pairs]
    for y1, f1 in vals:
        for y2, f2 in vals:
            yd = y1 ^ y2
            fd = f1 ^ f2
            if yd == 0 or fd == 0:
                continue
            ybits = [i for i in range(width) if (yd >> i) & 1]
            fbits = [i for i in range(width) if (fd >> i) & 1]
            if len(ybits) != 1 or len(fbits) != 1:
                continue
            src, dst = ybits[0], fbits[0]
            prev = map_dst_to_src[dst]
            if prev is not None and prev != src:
                return None, None
            map_dst_to_src[dst] = src
    if any(v is None for v in map_dst_to_src):
        return None, None
    dst_to_src = [int(v) for v in map_dst_to_src]
    src_to_dst = [0] * width
    for dst, src in enumerate(dst_to_src):
        src_to_dst[src] = dst
    return dst_to_src, src_to_dst


def discover_global_perm(
    pairs: Iterable[dict[str, Any]], *, width: int = 64
) -> dict[str, Any] | None:
    """If ∃ bit permutation π with fasm = π(yosys) for all paired sites, return it."""
    clean = [p for p in pairs if "yosys_init" in p and "fasm_init" in p]
    if len(clean) < 2:
        return None
    if all(p.get("equal") for p in clean):
        ident = list(range(width))
        return {
            "width": width,
            "perm_dst_to_src": ident,
            "perm_src_to_dst": ident,
            "n_pairs": len(clean),
            "all_equal_without_perm": True,
        }
    dst_to_src, src_to_dst = _xor_bit_mapping(clean, width=width)
    if dst_to_src is None or src_to_dst is None:
        return None
    for p in clean:
        y, f = int(p["yosys_init"]), int(p["fasm_init"])
        expect = _apply_bit_perm(y, dst_to_src, width=width)
        if expect != f:
            return None
    return {
        "width": width,
        "perm_dst_to_src": dst_to_src,
        "perm_src_to_dst": src_to_dst,
        "n_pairs": len(clean),
        "all_equal_without_perm": False,
    }


@dataclass
class InitPCalib:
    """INIT conversion learned from the parent route template only."""

    width: int
    method: str
    label: str = "measured_eda"
    pin_by_lhs: dict[str, tuple[LutPinMap, LutPinMap]] | None = None
    yosys_to_fasm: Callable[[int], int] | None = None
    fasm_to_yosys: Callable[[int], int] | None = None

    def yosys_halves_to_fasm64(self, lhs: str, y6: int, y5: int) -> int:
        if self.method == "pin_perm" and self.pin_by_lhs and lhs in self.pin_by_lhs:
            m6, m5 = self.pin_by_lhs[lhs]
            return merged_fasm_from_halves(
                yosys_lut6_init=y6,
                yosys_lut5_init=y5,
                pin_map_lut6=m6,
                pin_map_lut5=m5,
            )
        mask = (1 << self.width) - 1
        merged = ((y6 & ((1 << 32) - 1)) << 32) | (y5 & ((1 << 32) - 1))
        if self.yosys_to_fasm is not None:
            return self.yosys_to_fasm(merged)
        return merged & mask

    def fasm64_to_yosys_params(
        self, lhs: str, fasm64: int
    ) -> tuple[int, int]:
        if self.method == "pin_perm" and self.pin_by_lhs and lhs in self.pin_by_lhs:
            m6, m5 = self.pin_by_lhs[lhs]
            return merged_yosys_from_fasm(fasm64, pin_map_lut6=m6, pin_map_lut5=m5)
        if self.fasm_to_yosys is not None:
            merged = self.fasm_to_yosys(fasm64)
            mask = (1 << 32) - 1
            return (merged >> 32) & mask, merged & mask
        mask = (1 << 32) - 1
        return (fasm64 >> 32) & mask, fasm64 & mask


def build_pin_perm_calib(
    parent_doc: dict[str, Any],
    fasm_map: dict[str, str],
) -> tuple[InitPCalib | None, dict[str, Any]]:
    """Verify nextpnr pin permutation explains every parent coeff ALUT INIT."""
    site_index = _load_tilegrid_site_index()
    by_lhs: dict[str, dict[str, Any]] = {}
    missing = 0
    for mod, cn, cell in sorted(
        _iter_coeff_cells(parent_doc, family="init_p", init_p_lut6_only=False),
        key=_coeff_cell_sort_key,
    ):
        bel = _attr_bel(cell) or ""
        lhs = lhs_for_cell_bel(bel=bel, parent_fasm_map=fasm_map, site_index=site_index)
        if not lhs or lhs not in fasm_map:
            missing += 1
            continue
        half = "LUT6" if "$LUT6" in cn else "LUT5" if "$LUT5" in cn else ""
        if not half:
            continue
        by_lhs.setdefault(lhs, {})[half] = cell

    pin_by_lhs: dict[str, tuple[LutPinMap, LutPinMap]] = {}
    failures: list[dict[str, Any]] = []
    n_ok = 0
    for lhs, halves in by_lhs.items():
        if "LUT6" not in halves or "LUT5" not in halves:
            missing += 1
            continue
        m6 = pin_map_from_attributes(halves["LUT6"].get("attributes") or {})
        m5 = pin_map_from_attributes(halves["LUT5"].get("attributes") or {})
        y6 = init_from_cell_parameters(halves["LUT6"]) or 0
        y5 = init_from_cell_parameters(halves["LUT5"]) or 0
        if not m6 or not m5:
            missing += 1
            failures.append({"lhs": lhs, "reason": "pin_map_parse"})
            continue
        pred = merged_fasm_from_halves(
            yosys_lut6_init=y6,
            yosys_lut5_init=y5,
            pin_map_lut6=m6,
            pin_map_lut5=m5,
        )
        fasm_val = _parse_fasm_literal(fasm_map[lhs])
        if pred != fasm_val:
            failures.append(
                {
                    "lhs": lhs,
                    "reason": "init_mismatch",
                    "pred": hex(pred),
                    "fasm": hex(fasm_val),
                }
            )
            continue
        pin_by_lhs[lhs] = (m6, m5)
        n_ok += 1

    report = {
        "label": "measured_eda",
        "method": "pin_perm",
        "n_sites": n_ok + len(failures),
        "n_match": n_ok,
        "n_fail": len(failures),
        "missing_lhs": missing,
        "failure_sample": failures[:8],
        "pass": len(failures) == 0 and n_ok > 0,
    }
    if len(failures) > 0 or n_ok == 0:
        return None, report
    return (
        InitPCalib(width=64, method="pin_perm", pin_by_lhs=pin_by_lhs),
        report,
    )


def calibrate_from_parent(
    parent_run: Path,
) -> tuple[InitPCalib | None, InitPCalib | None, dict[str, Any]]:
    """Return (lut6_calib, lut5_calib, report) from one bound parent attempt dir."""
    parent_run = parent_run.resolve()
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    fasm_map = coefficient_map_from_fasm(parent_run / "routed.fasm")
    pairs = collect_yosys_fasm_pairs(parent_doc, fasm_map)
    lut_pairs = [p for p in pairs if p.get("half") == "LUT6_2"]
    pin_calib, pin_rep = build_pin_perm_calib(parent_doc, fasm_map)
    report: dict[str, Any] = {
        "label": "measured_eda",
        "parent_run": str(parent_run),
        "n_pairs": sum(1 for p in pairs if "yosys_init" in p),
        "missing_lhs": next((p["_missing_lhs"] for p in pairs if "_missing_lhs" in p), 0),
        "lut6_2_equal_count_naive_merge": sum(1 for p in lut_pairs if p.get("equal")),
        "lut6_2_mismatch_count_naive_merge": sum(1 for p in lut_pairs if not p.get("equal")),
        "pin_perm": pin_rep,
    }
    lut_perm = discover_global_perm(lut_pairs, width=64)
    report["lut6_2_global_bit_perm"] = lut_perm
    if pin_calib is not None:
        return pin_calib, pin_calib, report

    def _mk(perm_info: dict[str, Any] | None, width: int) -> InitPCalib | None:
        if perm_info is None:
            if lut_pairs and all(p.get("equal") for p in lut_pairs):
                return InitPCalib(
                    width=width,
                    method="identity",
                    yosys_to_fasm=lambda v, w=width: v & ((1 << w) - 1),
                    fasm_to_yosys=lambda v, w=width: v & ((1 << w) - 1),
                )
            return None
        perm = perm_info["perm_src_to_dst"]
        inv = perm_info["perm_dst_to_src"]

        def y2f(v: int, *, p=perm, w=width) -> int:
            return _apply_bit_perm(v, p, width=w)

        def f2y(v: int, *, p=inv, w=width) -> int:
            return _apply_bit_perm(v, p, width=w)

        return InitPCalib(
            width=width,
            method="global_bit_perm",
            yosys_to_fasm=y2f,
            fasm_to_yosys=f2y,
        )

    calib = _mk(lut_perm, 64)
    return calib, calib, report


def yosys_literal_to_fasm_value(
    yosys_int: int,
    *,
    sample_fasm: str,
    calib: InitPCalib | None,
) -> str:
    """Convert a Yosys-style INIT integer to a prjxray FASM value string."""
    from fpga.matched_v2.reuse.verified_update_encode import _format_fasm_literal

    width = calib.width if calib else 64
    mask = (1 << width) - 1
    y = yosys_int & mask
    if calib and calib.method == "identity":
        fasm_int = y
    elif calib and calib.yosys_to_fasm is not None:
        fasm_int = calib.yosys_to_fasm(y)
    else:
        fasm_int = y
    return _format_fasm_literal(fasm_int, sample_fasm)


def fasm_literal_to_yosys_param(
    fasm_value: str,
    *,
    calib: InitPCalib | None,
) -> str:
    """Convert patched FASM INIT into routed.json parameter text for decode."""
    from fpga.matched_v2.reuse.fasm_physical_decode import _init_param_from_int

    fasm_int = _parse_fasm_literal(fasm_value)
    width = calib.width if calib else 64
    mask = (1 << width) - 1
    if calib and calib.method == "identity":
        yosys_int = fasm_int & mask
    elif calib and calib.fasm_to_yosys is not None:
        yosys_int = calib.fasm_to_yosys(fasm_int) & mask
    else:
        yosys_int = fasm_int & mask
    return _init_param_from_int(yosys_int, width=width)


def apply_calibrated_fasm_to_routed_init_p(
    parent_doc: dict[str, Any],
    *,
    patched_fasm: Path,
    lhs_to_cell: dict[str, tuple[str, str]],
    template_entries: list[dict[str, Any]],
    calib_lut6: InitPCalib | None,
    calib_lut5: InitPCalib | None,
) -> tuple[dict[str, Any], int]:
    """Patch routed.json coefficient INIT fields using FASM + Yosys↔FASM calibration."""
    import copy

    from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm

    pmap = coefficient_map_from_fasm(patched_fasm)
    half_by_cell: dict[tuple[str, str], str] = {}
    lhs_by_lane_grp: dict[tuple[int, int], str] = {}
    for e in template_entries:
        lhs = e.get("lhs")
        if not lhs:
            continue
        mod, cn = e["mod"], e["cell"]
        half_by_cell[(mod, cn)] = e["slot"].get("half", "")
        if e["slot"].get("half") == "LUT6":
            lhs_by_lane_grp[(int(e["slot"]["lane"]), int(e["slot"]["group"]))] = lhs

    del lhs_to_cell
    doc = copy.deepcopy(parent_doc)
    applied = 0
    calib = calib_lut6 or calib_lut5
    for e in template_entries:
        lhs = e.get("lhs")
        if not lhs or lhs not in pmap:
            continue
        mod, cn = e["mod"], e["cell"]
        half = half_by_cell.get((mod, cn))
        fasm64 = _parse_fasm_literal(pmap[lhs])
        if calib and calib.method == "pin_perm":
            y6, y5 = calib.fasm64_to_yosys_params(lhs, fasm64)
            yval = y6 if half == "LUT6" else y5 if half == "LUT5" else None
            if yval is None:
                continue
            val = f"{(yval & ((1 << 32) - 1)):032b}"
        else:
            c = calib_lut6 if half == "LUT6" else calib_lut5 if half == "LUT5" else None
            val = fasm_literal_to_yosys_param(pmap[lhs], calib=c)
        cell = doc["modules"][mod]["cells"][cn]
        cell.setdefault("parameters", {})["INIT"] = val
        applied += 1
    return doc, applied


def encode_init_p_fasm_from_words(
    *,
    words: list[int],
    p: int,
    n_trits: int,
    template_entries: list[dict[str, Any]],
    parent_fasm_map: dict[str, str],
    calib: InitPCalib,
) -> dict[str, str]:
    """One prjxray INIT line per physical ALUT site."""
    from fpga.matched_v2.reuse.verified_update_encode import _format_fasm_literal
    from fpga.p_storage.explicit_init import init_p_leaf_init
    from fpga.p_storage.layout import coeffs_from_packed_words

    coeffs = coeffs_from_packed_words(words, p, n_trits)
    groups: dict[tuple[int, int], int] = {}
    lhs_for_pair: dict[tuple[int, int], str] = {}
    for ent in template_entries:
        lhs = ent.get("lhs")
        if not lhs:
            continue
        lane, grp = int(ent["slot"]["lane"]), int(ent["slot"]["group"])
        if ent["slot"].get("half") == "LUT6":
            groups[(lane, grp)] = init_p_leaf_init(coeffs, p, n_trits, lane, grp)
            lhs_for_pair[(lane, grp)] = lhs

    out: dict[str, str] = {}
    mask32 = (1 << 32) - 1
    for (lane, grp), merged in groups.items():
        lhs = lhs_for_pair.get((lane, grp))
        if not lhs:
            continue
        y6 = (merged >> 32) & mask32
        y5 = merged & mask32
        fasm64 = calib.yosys_halves_to_fasm64(lhs, y6, y5)
        sample = parent_fasm_map.get(lhs, "64'h0")
        out[lhs] = _format_fasm_literal(fasm64, sample)
    return out


def read_op_words_init_p_primitive_from_fasm(
    patched_fasm: Path,
    *,
    template_entries: list[dict[str, Any]],
    calib_lut6: InitPCalib | None,
    calib_lut5: InitPCalib | None,
    p: int,
    depth_words: int,
) -> list[int]:
    """Decode INIT-P packed words from FASM literals + pin_perm calibration only (no routed.json)."""
    from fpga.init_decode import decode_lut_init

    pmap = coefficient_map_from_fasm(patched_fasm)
    halves: dict[tuple[int, int], dict[str, int]] = {}
    calib = calib_lut6 or calib_lut5
    for ent in template_entries:
        lhs = ent.get("lhs")
        if not lhs or lhs not in pmap:
            continue
        half = (ent.get("slot") or {}).get("half")
        if half not in ("LUT6", "LUT5"):
            continue
        lane = int(ent["slot"]["lane"])
        grp = int(ent["slot"]["group"])
        fasm64 = _parse_fasm_literal(pmap[lhs])
        if calib and calib.method == "pin_perm":
            y6, y5 = calib.fasm64_to_yosys_params(lhs, fasm64)
            yval = y6 if half == "LUT6" else y5
        else:
            c = calib_lut6 if half == "LUT6" else calib_lut5 if half == "LUT5" else None
            yval = _parse_init_value(fasm_literal_to_yosys_param(pmap[lhs], calib=c)) or 0
        halves.setdefault((lane, grp), {})[half] = int(yval or 0) & ((1 << 32) - 1)

    inits: dict[tuple[int, int], int] = {}
    for key, h in halves.items():
        if "LUT6" not in h or "LUT5" not in h:
            continue
        inits[key] = (int(h["LUT6"]) << 32) | int(h["LUT5"])
    words: list[int] = []
    for word_addr in range(depth_words):
        grp = word_addr >> 5
        col = word_addr & 31
        val = 0
        for lane in range(p):
            init = inits.get((lane, grp), 0)
            code = decode_lut_init(init)[col] if init else 0
            val |= (code & 3) << (2 * lane)
        words.append(val)
    return words


def extract_init_p_template_bel(
    parent_run: Path,
) -> dict[str, Any]:
    """Like extract_template but LHS from NEXTPNR_BEL → FASM (no INIT literal matching)."""
    parent_run = parent_run.resolve()
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    fasm_map = coefficient_map_from_fasm(parent_run / "routed.fasm")
    site_index = _load_tilegrid_site_index()
    entries: list[TemplateEntry] = []
    missing: list[str] = []
    for mod, cn, cell in sorted(
        _iter_coeff_cells(parent_doc, family="init_p", init_p_lut6_only=False),
        key=_coeff_cell_sort_key,
    ):
        if _parse_init_value((cell.get("parameters") or {}).get("INIT")) is None:
            continue
        bel = _attr_bel(cell) or ""
        lhs = lhs_for_cell_bel(bel=bel, parent_fasm_map=fasm_map, site_index=site_index)
        slot: dict[str, Any] = {"family": "init_p", "bel": bel}
        suf = cn.rsplit("/", 1)[-1]
        m = _INIT_P_CELL.search(suf)
        if m:
            slot.update(lane=int(m.group(1)), group=int(m.group(2)), half=m.group(3))
        if lhs is None:
            missing.append(cn)
            entries.append(TemplateEntry(lhs="", mod=mod, cell=cn, slot=slot))
            continue
        entries.append(TemplateEntry(lhs=lhs, mod=mod, cell=cn, slot=slot))
    return {
        "schema": "matched_v2_verified_update_template_v1",
        "label": "measured_eda",
        "family": "init_p",
        "parent_run": str(parent_run),
        "n_coeff_sites": len(entries),
        "lhs_map_method": "bel_to_fasm_lhs(template_parent)",
        "n_lhs_mapped": sum(1 for e in entries if e.lhs),
        "n_lhs_missing": len(missing),
        "lhs_missing_sample": missing[:8],
        "entries": [
            {
                "lhs": e.lhs,
                "mod": e.mod,
                "cell": e.cell,
                "slot": e.slot,
            }
            for e in entries
        ],
    }