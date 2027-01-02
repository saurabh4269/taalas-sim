#!/usr/bin/env python3
"""Coefficient (INIT/INITP) maps from nextpnr prjxray FASM (``key = value`` lines)."""

from __future__ import annotations

import re
from pathlib import Path

from eval.matched_v2.topology.fasm_adjudication import is_coefficient_fasm_key, parse_fasm_lines

PRJXR_LINE = re.compile(r"^(.+?)\s+=\s+(.+)$")


def normalize_fasm_lhs(lhs: str) -> str:
    return " ".join(lhs.strip().split())


def dotted_lhs_from_feature(feat_site: str, feat_name: str) -> str:
    return f"{feat_site}.{feat_name}" if feat_name else feat_site


def coefficient_map_from_fasm(path: Path) -> dict[str, str]:
    """Map dotted prjxray LHS (``TILE.BEL.FEATURE``) → value string."""
    text = path.read_text(errors="replace")
    out: dict[str, str] = {}
    for feat in parse_fasm_lines(text):
        if not is_coefficient_fasm_key(feat.key):
            continue
        lhs = dotted_lhs_from_feature(feat.site, feat.feature)
        out[normalize_fasm_lhs(lhs)] = feat.value.strip()
    return out


def patch_parent_fasm_from_donor_coefficients(
    parent_fasm: Path,
    donor_fasm: Path,
    dest: Path,
) -> dict[str, int | bool]:
    parent_map = coefficient_map_from_fasm(parent_fasm)
    donor_map = coefficient_map_from_fasm(donor_fasm)
    keys_requiring_edit = {
        k for k in donor_map if donor_map.get(k) != parent_map.get(k)
    }
    donor_only = set(donor_map) - set(parent_map)
    patched_writes = 0
    out_lines: list[str] = []
    for raw in parent_fasm.read_text(errors="replace").splitlines():
        line = raw.rstrip("\n")
        m = PRJXR_LINE.match(line.strip())
        if not m:
            out_lines.append(line)
            continue
        lhs = normalize_fasm_lhs(m.group(1))
        if lhs not in donor_map:
            out_lines.append(line)
            continue
        new_val = donor_map[lhs]
        old_val = m.group(2).strip()
        if new_val != old_val:
            patched_writes += 1
        out_lines.append(f"{m.group(1).strip()} = {new_val}")
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text("\n".join(out_lines) + ("\n" if out_lines else ""))
    patched_map = coefficient_map_from_fasm(dest)
    mismatched_donor = [k for k in donor_map if patched_map.get(k) != donor_map[k]]
    mismatched_extra = sorted(set(patched_map) - set(donor_map))
    readback_ok = not mismatched_donor and not mismatched_extra
    return {
        "donor_coefficient_keys": len(donor_map),
        "parent_coefficient_keys": len(parent_map),
        "keys_requiring_edit": len(keys_requiring_edit),
        "patched_init_feature_writes": patched_writes,
        "donor_keys_missing_on_parent": len(donor_only),
        "target_coefficient_readback_ok": readback_ok,
        "pr16_coefficient_readback_ok": readback_ok,
        "readback_mismatch_count": len(mismatched_donor) + len(mismatched_extra),
        "readback_mismatch_keys": mismatched_donor[:50] + mismatched_extra[:50],
        "readback_mismatch_keys_sample": (mismatched_donor + mismatched_extra)[:20],
        "lines": len(out_lines),
    }