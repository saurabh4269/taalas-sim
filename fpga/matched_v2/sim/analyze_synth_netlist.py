#!/usr/bin/env python3
"""Post-synth netlist: coefficient-storage vs datapath LUT breakdown (WP02 gap 2)."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.init_decode import _is_p_storage_init_cell  # noqa: E402
from fpga.p_storage.explicit_init import (  # noqa: E402
    expected_init_p_leaves,
    expected_init_s_leaves,
    word_depth,
)

COEFF_MOD_MARKERS = (
    "weight_init_s_read_p",
    "weight_init_p_read_p",
    "weight_logic_inferred_p",
    "matched_storage_bram",
    "matched_storage_lutram",
    "matched_storage_logic",
)
MAC_MOD = "ternary_mac_p"
TOP_MOD = "matched_weight_unit_p"

_LOGIC_LUT_SRC = re.compile(r"weight_logic_inferred_P\d+\.sv")
_SV_MOD_HDL = re.compile(r'\(\* hdlname = "([^"]+)" \*\)')
_INIT_S_CELL = re.compile(r"\) u_s(\d+)_g(\d+)_p(\d+) \(")
_INIT_P_CELL = re.compile(r"\) u_p(\d+)_g(\d+) \(")


def _mod_hdlname(mod: dict[str, Any], mod_key: str) -> str:
    attrs = mod.get("attributes", {}) or {}
    hd = attrs.get("hdlname")
    if hd:
        return str(hd)
    return str(mod_key)


def _count_json_doc(doc: dict[str, Any], *, family: str, p: int, n_trits: int) -> dict[str, Any]:
    coeff_lut6 = coeff_lut6_2 = coeff_logic_lut6 = 0
    datapath_lut6 = datapath_lut6_2 = 0
    ramb18 = ramb36 = dist_ram = 0
    named_init_leaves = 0
    per_module: dict[str, dict[str, int]] = {}

    dw = word_depth(n_trits, p)
    if family == "init_s":
        expected_leaves = expected_init_s_leaves(p, dw)
    elif family == "init_p":
        expected_leaves = expected_init_p_leaves(p, dw)
    else:
        expected_leaves = None

    for mod_key, mod in doc.get("modules", {}).items():
        hd = _mod_hdlname(mod, mod_key)
        mod_counts: dict[str, int] = {}
        is_coeff_mod = any(m in hd for m in COEFF_MOD_MARKERS)
        is_mac = MAC_MOD in hd
        is_top = TOP_MOD in hd

        for cell_name, cell in mod.get("cells", {}).items():
            ctype = str(cell.get("type", ""))
            if ctype == "LUT6":
                mod_counts["LUT6"] = mod_counts.get("LUT6", 0) + 1
            elif ctype == "LUT6_2":
                mod_counts["LUT6_2"] = mod_counts.get("LUT6_2", 0) + 1
            elif ctype == "RAMB18E1":
                ramb18 += 1
                mod_counts["RAMB18E1"] = mod_counts.get("RAMB18E1", 0) + 1
            elif ctype == "RAMB36E1":
                ramb36 += 1
                mod_counts["RAMB36E1"] = mod_counts.get("RAMB36E1", 0) + 1
            elif ctype.startswith("RAM") and "X" in ctype:
                dist_ram += 1
                mod_counts["dist_ram"] = mod_counts.get("dist_ram", 0) + 1

            if _is_p_storage_init_cell(hd, str(cell_name), ctype):
                named_init_leaves += 1

            src = str((cell.get("attributes") or {}).get("src", ""))
            if family == "logic" and "LUT6" in ctype and _LOGIC_LUT_SRC.search(src):
                coeff_logic_lut6 += 1

        lut6_m = mod_counts.get("LUT6", 0)
        lut6_2_m = mod_counts.get("LUT6_2", 0)
        if "weight_init_s_read_p" in hd:
            coeff_lut6 += lut6_m
        elif "weight_init_p_read_p" in hd:
            coeff_lut6_2 += lut6_2_m
        elif "weight_logic_inferred" in hd:
            coeff_lut6 += lut6_m
        elif is_mac or is_top:
            datapath_lut6 += lut6_m
            datapath_lut6_2 += lut6_2_m
        elif lut6_m or lut6_2_m:
            datapath_lut6 += lut6_m
            datapath_lut6_2 += lut6_2_m

        if mod_counts:
            per_module[hd] = mod_counts

    if family == "logic":
        named_init_leaves = coeff_logic_lut6

    total_lut6 = sum(
        c.get("LUT6", 0) for c in per_module.values()
    ) or coeff_lut6 + datapath_lut6 + coeff_logic_lut6
    total_lut6_2 = sum(c.get("LUT6_2", 0) for c in per_module.values()) or coeff_lut6_2 + datapath_lut6_2

    coeff_storage = {
        "lut6_explicit_planes": coeff_lut6 + coeff_logic_lut6,
        "lut6_2_explicit_planes": coeff_lut6_2,
        "named_init_leaves": named_init_leaves,
        "expected_init_leaves": expected_leaves,
        "ramb18": ramb18,
        "ramb36": ramb36,
        "distributed_ram": dist_ram,
    }
    datapath = {
        "lut6": datapath_lut6,
        "lut6_2": datapath_lut6_2,
    }
    if expected_leaves is not None and named_init_leaves != expected_leaves:
        coeff_storage["leaf_mismatch"] = True
    else:
        coeff_storage["leaf_mismatch"] = False

    return {
        "coefficient_storage": coeff_storage,
        "datapath": datapath,
        "totals": {"lut6": total_lut6, "lut6_2": total_lut6_2},
        "per_module": per_module,
        "topology_fingerprint": _fingerprint(per_module, family),
    }


def _fingerprint(per_module: dict[str, dict[str, int]], family: str) -> dict[str, Any]:
    """Payload-invariant fingerprint: INIT-S/INIT-P/BRAM/LUTRAM storage modules only."""
    fp: dict[str, Any] = {}
    for hd, counts in sorted(per_module.items()):
        if family == "logic" and "weight_logic" in hd:
            fp["logic_inferred_lut6"] = counts.get("LUT6", 0)
        if "weight_init_s_read_p" in hd:
            fp["weight_init_s_read_p"] = dict(counts)
        if "weight_init_p_read_p" in hd:
            fp["weight_init_p_read_p"] = dict(counts)
        if "matched_storage_bram" in hd:
            fp["matched_storage_bram"] = dict(counts)
        if "matched_storage_lutram" in hd:
            fp["matched_storage_lutram"] = dict(counts)
    return fp


def _module_bodies_by_hdlname(text: str) -> dict[str, str]:
    out: dict[str, str] = {}
    for m in _SV_MOD_HDL.finditer(text):
        hd = m.group(1)
        mod_start = text.find("module ", m.end())
        if mod_start < 0:
            continue
        end = text.find("endmodule", mod_start)
        if end < 0:
            continue
        out[hd] = text[mod_start:end]
    return out


def _parse_synth_verilog(synth_v: Path, *, family: str, p: int, n_trits: int) -> dict[str, Any]:
    text = synth_v.read_text()
    bodies = _module_bodies_by_hdlname(text)

    per_module: dict[str, dict[str, int]] = {}
    coeff_lut6 = coeff_lut6_2 = coeff_logic = 0
    named = 0
    datapath_lut6 = 0
    datapath_lut6_2 = 0

    for hd, body in bodies.items():
        if hd == "weight_init_s_read_p":
            n_lut = len(re.findall(r"^\s*LUT6\b", body, re.M))
            n_named = len(_INIT_S_CELL.findall(body))
            coeff_lut6 += n_lut
            named += n_named
            per_module[hd] = {"LUT6": n_lut, "named_init_cells": n_named}
        elif hd == "weight_init_p_read_p":
            n_lut = body.count("LUT6_2")
            n_named = len(_INIT_P_CELL.findall(body))
            coeff_lut6_2 += n_lut
            named += n_named
            per_module[hd] = {"LUT6_2": n_lut, "named_init_cells": n_named}
        elif hd in (MAC_MOD, TOP_MOD):
            l6 = len(re.findall(r"^\s*LUT6\b", body, re.M))
            l62 = body.count("LUT6_2")
            datapath_lut6 += l6
            datapath_lut6_2 += l62
            if l6 or l62:
                per_module[hd] = {"LUT6": l6, "LUT6_2": l62}

    if family == "logic":
        coeff_logic = sum(
            1
            for ln in text.splitlines()
            if re.match(r"^\s*LUT6\b", ln)
            and _LOGIC_LUT_SRC.search(text[max(0, text.find(ln) - 200) : text.find(ln) + 80])
        )
        # Simpler: count LUT6 in entire netlist whose nearby src cites weight_logic_inferred
        coeff_logic = 0
        lines = text.splitlines()
        for i, ln in enumerate(lines):
            if not re.match(r"^\s*LUT6\b", ln):
                continue
            ctx = "\n".join(lines[max(0, i - 3) : i + 1])
            if _LOGIC_LUT_SRC.search(ctx):
                coeff_logic += 1
        named = coeff_logic
        per_module["weight_logic_inferred_rom_lut6"] = {"LUT6": coeff_logic}

    total_lut6_file = len(re.findall(r"^\s*LUT6\b", text, re.M))
    total_lut6_2_file = text.count("LUT6_2")
    classified_lut6 = coeff_lut6 + coeff_logic + datapath_lut6
    datapath_other = max(0, total_lut6_file - classified_lut6)

    dw = word_depth(n_trits, p)
    expected = None
    if family == "init_s":
        expected = expected_init_s_leaves(p, dw)
    elif family == "init_p":
        expected = expected_init_p_leaves(p, dw)

    return {
        "coefficient_storage": {
            "lut6_explicit_planes": coeff_lut6 + coeff_logic,
            "lut6_2_explicit_planes": coeff_lut6_2,
            "named_init_leaves": named,
            "expected_init_leaves": expected,
            "leaf_mismatch": expected is not None and named != expected,
            "ramb18": 0,
            "ramb36": 0,
            "distributed_ram": 0,
            "source": "synth.v_parse",
        },
        "datapath": {
            "lut6": datapath_lut6,
            "lut6_2": datapath_lut6_2,
            "lut6_unattributed": datapath_other,
        },
        "totals": {
            "lut6": total_lut6_file,
            "lut6_2": total_lut6_2_file,
        },
        "per_module": per_module,
        "topology_fingerprint": _fingerprint(per_module, family),
    }


def analyze_cell_dir(cell_dir: Path, *, family: str, p: int, n_trits: int) -> dict[str, Any]:
    synth_v = cell_dir / "synth.v"
    json_path = cell_dir / "netlist.json"
    sv_out: dict[str, Any] | None = None
    if synth_v.is_file():
        sv_out = _parse_synth_verilog(synth_v, family=family, p=p, n_trits=n_trits)
    if json_path.is_file():
        doc = json.loads(json_path.read_text())
        out = _count_json_doc(doc, family=family, p=p, n_trits=n_trits)
        out["netlist_source"] = "netlist.json"
        # Prefer post-synth write_json; reject read_verilog-only dumps that lose INIT leaf names.
        if sv_out is not None:
            sv_named = int(sv_out["coefficient_storage"].get("named_init_leaves", 0))
            js_named = int(out["coefficient_storage"].get("named_init_leaves", 0))
            if sv_named > js_named:
                sv_out["netlist_source"] = "synth.v"
                return sv_out
        return out
    if sv_out is not None:
        sv_out["netlist_source"] = "synth.v"
        return sv_out
    raise FileNotFoundError(f"no netlist.json or synth.v in {cell_dir}")


def compare_init_s_topology(
    rows: list[dict[str, Any]], *, p: int
) -> dict[str, Any]:
    t16 = next((r for r in rows if r.get("image") == "t16" and r.get("p") == p and r.get("family") == "init_s"), None)
    pr16 = next((r for r in rows if r.get("image") == "pr16" and r.get("p") == p and r.get("family") == "init_s"), None)
    logic_t = next((r for r in rows if r.get("image") == "t16" and r.get("p") == p and r.get("family") == "logic"), None)
    logic_p = next((r for r in rows if r.get("image") == "pr16" and r.get("p") == p and r.get("family") == "logic"), None)
    init_match = False
    logic_match = False
    if t16 and pr16:
        fp_t = (t16.get("lut_breakdown") or {}).get("topology_fingerprint", {})
        fp_p = (pr16.get("lut_breakdown") or {}).get("topology_fingerprint", {})
        init_match = fp_t.get("weight_init_s_read_p") == fp_p.get("weight_init_s_read_p")
    if logic_t and logic_p:
        fp_t = (logic_t.get("lut_breakdown") or {}).get("topology_fingerprint", {})
        fp_p = (logic_p.get("lut_breakdown") or {}).get("topology_fingerprint", {})
        logic_match = fp_t == fp_p
    return {
        f"P{p}": {
            "init_s_storage_topology_t16_eq_pr16": init_match,
            "logic_topology_t16_eq_pr16": logic_match,
        }
    }


def main() -> int:
    import argparse

    ap = argparse.ArgumentParser()
    ap.add_argument("--cell-dir", type=Path, required=True)
    ap.add_argument("--family", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--n-trits", type=int, default=16384)
    args = ap.parse_args()
    meta = json.loads((args.cell_dir / "cell_meta.json").read_text())
    nt = int(meta.get("n_trits", args.n_trits))
    rep = analyze_cell_dir(args.cell_dir, family=args.family, p=args.p, n_trits=nt)
    print(json.dumps(rep, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())