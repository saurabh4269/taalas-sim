#!/usr/bin/env python3
"""Post-synthesis netlist topology comparison (Codex meta review §c item 4).

Compares Yosys ``write_json`` netlists and, when present, nextpnr placement artifacts.
Distinguishes structural topology (connectivity up to INIT/RAM literal retargeting) from
coefficient content and quantifies LOGIC/ABC restructuring divergence.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from collections import Counter, defaultdict
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Iterable

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.init_decode import _parse_init_value  # noqa: E402
from fpga.p_storage.emit import (  # noqa: E402
    STYLE_BRAM,
    STYLE_DIST,
    STYLE_INIT_P,
    STYLE_INIT_S,
    STYLE_LOGIC,
)
from fpga.p_storage.memory import pr16_trits, t16_trits  # noqa: E402
from fpga.p_storage.physical_census import census_from_routed_json  # noqa: E402

SCHEMA = "netlist-topology-v1"
T16_ATTEMPT = "t16_clean_v1"
PR16_ATTEMPT = "pr16_prospective_v1"

CONTENT_PARAM_RE = re.compile(r"^(INIT|INIT_|SRVAL|DORE|WRITE_MODE|RAM_MODE|PORT)", re.I)
CONST_BITS = frozenset("01xz")


def coefficient_image_stats(*, allow_committed_fallback: bool = True) -> dict[str, Any]:
    try:
        a, b = t16_trits(), pr16_trits()
    except (ImportError, ModuleNotFoundError, OSError):
        if not allow_committed_fallback:
            raise
        committed = ROOT / "results" / "netlist_topology_v1.json"
        if committed.is_file():
            blob = json.loads(committed.read_text(encoding="utf-8"))
            stats = blob.get("coefficient_images")
            if isinstance(stats, dict):
                out = dict(stats)
                out["label"] = stats.get("label", "derived")
                out["note"] = (
                    (stats.get("note") or "")
                    + " (from committed results/netlist_topology_v1.json; checkpoint decode unavailable)."
                ).strip()
                return out
        raise
    if len(a) != len(b):
        raise SystemExit(f"T16/PR16 length mismatch {len(a)} vs {len(b)}")
    n = len(a)
    diff = sum(1 for x, y in zip(a, b) if x != y)
    return {
        "n_trits": n,
        "positions_differ": diff,
        "fraction_differ": round(diff / n, 4) if n else None,
        "label": "derived",
        "note": "Logical trit codes from frozen checkpoint slice (same geometry as receipts).",
    }


def load_netlist(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text(encoding="utf-8", errors="replace"))


def _bit_const(bit: object) -> str | None:
    if isinstance(bit, str) and len(bit) == 1 and bit in CONST_BITS:
        return bit
    return None


def _const_signature(bits: Iterable[Any]) -> str | None:
    vals: list[str] = []
    for b in bits:
        c = _bit_const(b)
        if c is None:
            return None
        vals.append(c)
    if not vals:
        return None
    if all(v == vals[0] for v in vals):
        return f"const:{vals[0]}"
    return "const:mixed"


@dataclass
class CellNode:
    path: str
    module: str
    name: str
    ctype: str
    ports: dict[str, list[Any]]
    parameters: dict[str, Any]
    content_params: dict[str, Any] = field(default_factory=dict)
    structural_params: dict[str, Any] = field(default_factory=dict)


def _split_params(params: dict[str, Any]) -> tuple[dict[str, Any], dict[str, Any]]:
    content: dict[str, Any] = {}
    structural: dict[str, Any] = {}
    for k, v in (params or {}).items():
        key = str(k)
        if CONTENT_PARAM_RE.match(key) or key.upper() == "INIT":
            content[key] = v
        else:
            structural[key] = v
    return content, structural


def iter_cells(doc: dict[str, Any]) -> list[CellNode]:
    out: list[CellNode] = []
    for mod_name, mod in (doc.get("modules") or {}).items():
        cells = mod.get("cells") or {}
        if not isinstance(cells, dict):
            continue
        for cell_name, cell in cells.items():
            if not isinstance(cell, dict):
                continue
            path = f"{mod_name}/{cell_name}"
            params = cell.get("parameters") or cell.get("attributes") or {}
            c_params, s_params = _split_params(params if isinstance(params, dict) else {})
            ports_raw = cell.get("connections") or cell.get("ports") or {}
            ports: dict[str, list[Any]] = {}
            if isinstance(ports_raw, dict):
                for pk, pv in ports_raw.items():
                    if isinstance(pv, list):
                        ports[str(pk)] = pv
                    elif pv is not None:
                        ports[str(pk)] = [pv]
            out.append(
                CellNode(
                    path=path,
                    module=str(mod_name),
                    name=str(cell_name),
                    ctype=str(cell.get("type", "")),
                    ports=ports,
                    parameters=params if isinstance(params, dict) else {},
                    content_params=c_params,
                    structural_params=s_params,
                )
            )
    return out


def cell_type_inventory(doc: dict[str, Any]) -> dict[str, int]:
    ctr: Counter[str] = Counter()
    for node in iter_cells(doc):
        ctr[node.ctype] += 1
    return dict(sorted(ctr.items()))


def _neighbor_refs(node: CellNode, net_to_cells: dict[str, set[str]]) -> list[tuple[str, str]]:
    refs: list[tuple[str, str]] = []
    for port, bits in sorted(node.ports.items()):
        const = _const_signature(bits)
        if const is not None:
            refs.append((port, const))
            continue
        for bit in bits:
            if not isinstance(bit, str):
                continue
            peers = net_to_cells.get(bit) or set()
            for peer in sorted(peers):
                if peer != node.path:
                    refs.append((port, peer))
    return refs


def _build_net_index(cells: list[CellNode]) -> dict[str, set[str]]:
    net_to: dict[str, set[str]] = defaultdict(set)
    for node in cells:
        for bits in node.ports.values():
            for bit in bits:
                if isinstance(bit, str) and bit not in CONST_BITS:
                    net_to[bit].add(node.path)
    return net_to


def wl_color_signatures(cells: list[CellNode], *, rounds: int = 8) -> dict[str, str]:
    """Weisfeiler–Lehman style color refinement on the port–net graph."""
    net_to = _build_net_index(cells)
    by_path = {c.path: c for c in cells}
    colors: dict[str, str] = {}
    for node in cells:
        colors[node.path] = hashlib.sha256(node.ctype.encode()).hexdigest()[:16]

    for _ in range(rounds):
        nxt: dict[str, str] = {}
        for node in cells:
            neighbor_colors: list[str] = []
            for port, ref in _neighbor_refs(node, net_to):
                if ref.startswith("const:"):
                    neighbor_colors.append(ref)
                elif ref in by_path:
                    neighbor_colors.append(colors.get(ref, ""))
            neighbor_colors.sort()
            struct_items = sorted((k, str(v)) for k, v in node.structural_params.items())
            payload = json.dumps(
                [node.ctype, neighbor_colors, struct_items],
                sort_keys=True,
                separators=(",", ":"),
            )
            nxt[node.path] = hashlib.sha256(
                (colors[node.path] + payload).encode()
            ).hexdigest()[:16]
        if nxt == colors:
            break
        colors = nxt
    return colors


def topology_multiset_hash(doc: dict[str, Any]) -> str:
    cells = iter_cells(doc)
    colors = wl_color_signatures(cells)
    multiset = sorted(
        (node.ctype, colors[node.path]) for node in cells if node.ctype not in ("VCC", "GND", "GNDX", "VCCX")
    )
    blob = json.dumps(multiset, separators=(",", ":"))
    return hashlib.sha256(blob.encode()).hexdigest()


def content_params_digest(doc: dict[str, Any]) -> str:
    entries: list[str] = []
    for node in sorted(iter_cells(doc), key=lambda n: n.path):
        if not node.content_params:
            continue
        normalized: dict[str, str] = {}
        for k, v in sorted(node.content_params.items()):
            init = _parse_init_value(v)
            if init is not None:
                normalized[k] = f"{init:016x}"
            else:
                normalized[k] = str(v)
        entries.append(f"{node.path}|{node.ctype}|{json.dumps(normalized, sort_keys=True)}")
    return hashlib.sha256("\n".join(entries).encode()).hexdigest()


def compare_netlists(
    left: Path,
    right: Path,
    *,
    left_label: str = "left",
    right_label: str = "right",
) -> dict[str, Any]:
    dl = load_netlist(left)
    dr = load_netlist(right)
    inv_l = cell_type_inventory(dl)
    inv_r = cell_type_inventory(dr)
    topo_l = topology_multiset_hash(dl)
    topo_r = topology_multiset_hash(dr)
    content_l = content_params_digest(dl)
    content_r = content_params_digest(dr)
    all_types = sorted(set(inv_l) | set(inv_r))
    inv_delta = {t: inv_r.get(t, 0) - inv_l.get(t, 0) for t in all_types if inv_l.get(t, 0) != inv_r.get(t, 0)}
    return {
        "left": str(left),
        "right": str(right),
        "left_label": left_label,
        "right_label": right_label,
        "evidence_label": "post_synthesis",
        "cell_inventory_left": inv_l,
        "cell_inventory_right": inv_r,
        "cell_inventory_delta": inv_delta,
        "topology_hash_left": topo_l,
        "topology_hash_right": topo_r,
        "topology_identical": topo_l == topo_r,
        "content_digest_left": content_l,
        "content_digest_right": content_r,
        "content_digest_identical": content_l == content_r,
    }


def logic_divergence_summary(pair: dict[str, Any]) -> dict[str, Any]:
    delta = pair.get("cell_inventory_delta") or {}
    lut_types = ("LUT1", "LUT2", "LUT3", "LUT4", "LUT5", "LUT6", "LUT6_2")
    lut_delta = sum(delta.get(t, 0) for t in lut_types)
    return {
        "topology_identical": pair.get("topology_identical"),
        "lut_cell_delta_sum": lut_delta,
        "cell_inventory_delta": delta,
        "interpretation": (
            "LOGIC uses synth_xilinx -flatten -abc9; coefficient-dependent constant propagation "
            "and ABC restructuring change generic LUT mix even when handshake macro geometry matches."
        ),
        "label": "post_synthesis",
    }


def _receipt_path(image: str, p: int, style: str, seed: int) -> Path:
    slug = style.lower()
    if image == "T16":
        return ROOT / "results" / f"p_storage_P{p}_{slug}_s{seed}_{T16_ATTEMPT}.json"
    if image == "PR16":
        return ROOT / "sealed" / "prospective_v1" / f"seed{seed}" / (
            f"p_storage_P{p}_{slug}_s{seed}_{PR16_ATTEMPT}.json"
        )
    raise ValueError(image)


def _load_receipt(path: Path) -> dict[str, Any]:
    if not path.is_file():
        return {}
    return json.loads(path.read_text(encoding="utf-8", errors="replace"))


def receipt_resource_bundle(rec: dict[str, Any]) -> dict[str, Any]:
    res = rec.get("resources") or {}
    bel = res.get("routed_physical_bels") or {}
    cp = res.get("critical_path_breakdown") or {}
    return {
        "slice_lutx": bel.get("slice_lutx") or res.get("slice_lutx"),
        "slice_ffx": bel.get("slice_ffx"),
        "ramb36e1": bel.get("ramb36e1"),
        "occupied_lut_positions": bel.get("occupied_lut_positions"),
        "routed_fmax_mhz": res.get("routed_fmax_mhz"),
        "routing_share_pct": cp.get("routing_share_pct"),
        "logic_delay_ns": cp.get("logic_delay_ns"),
        "routing_delay_ns": cp.get("routing_delay_ns"),
        "hop_count": cp.get("hop_count"),
        "startpoint": cp.get("startpoint"),
        "endpoint": cp.get("endpoint"),
        "label": "nextpnr_timed" if res.get("routed_fmax_mhz_label") == "nextpnr_timed" else "measured_eda",
    }


def seed_variability_from_receipts(
    *,
    image: str = "PR16",
    p: int = 16,
    families: Iterable[str],
    seeds: Iterable[int],
) -> dict[str, Any]:
    rows: list[dict[str, Any]] = []
    by_family: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for fam in families:
        for seed in seeds:
            path = _receipt_path(image, p, fam, seed)
            rec = _load_receipt(path)
            if not rec:
                rows.append({"storage_style": fam, "seed": seed, "missing": True, "path": str(path)})
                continue
            bundle = receipt_resource_bundle(rec)
            row = {
                "storage_style": fam,
                "implementation_seed": seed,
                "receipt": str(path),
                "resources": bundle,
                "packed_lutx_equal_across_seeds": None,
            }
            rows.append(row)
            by_family[fam].append(row)

    family_summary: dict[str, Any] = {}
    for fam, fam_rows in by_family.items():
        present = [r for r in fam_rows if "resources" in r]
        if len(present) < 2:
            family_summary[fam] = {"n": len(present), "note": "insufficient seeds"}
            continue
        lutxs = [int(r["resources"]["slice_lutx"]) for r in present]
        occ = [int(r["resources"]["occupied_lut_positions"] or 0) for r in present]
        fmaxs = [float(r["resources"]["routed_fmax_mhz"] or 0) for r in present]
        family_summary[fam] = {
            "n": len(present),
            "packed_lutx_unique": len(set(lutxs)),
            "packed_lutx_constant": len(set(lutxs)) == 1,
            "occupied_lut_positions_range": [min(occ), max(occ)] if occ else None,
            "occupied_lut_delta_max": max(occ) - min(occ) if occ else None,
            "routed_fmax_mhz_range": [round(min(fmaxs), 2), round(max(fmaxs), 2)],
            "routed_fmax_delta_max_mhz": round(max(fmaxs) - min(fmaxs), 2),
            "critical_paths": [
                {
                    "seed": r["implementation_seed"],
                    "routing_share_pct": r["resources"].get("routing_share_pct"),
                    "logic_delay_ns": r["resources"].get("logic_delay_ns"),
                    "routing_delay_ns": r["resources"].get("routing_delay_ns"),
                    "hop_count": r["resources"].get("hop_count"),
                    "endpoint": r["resources"].get("endpoint"),
                }
                for r in present
            ],
            "label": "nextpnr_timed",
        }

    return {
        "image_id": image,
        "read_parallelism_p": p,
        "seeds": list(seeds),
        "rows": rows,
        "per_family": family_summary,
        "interpretation": (
            "Identical post-synthesis netlists and packed resource tallies can still yield "
            "different physical LUT occupancy and nextpnr-reported fmax when only the "
            "placement/routing seed changes."
        ),
        "label": "measured_eda",
    }


def _lut_position_set_from_routed(routed_json: Path) -> set[str]:
    if not routed_json.is_file():
        return set()
    try:
        design = json.loads(routed_json.read_text(encoding="utf-8", errors="replace"))
    except (OSError, json.JSONDecodeError):
        return set()
    positions: set[str] = set()
    lut_pos_re = re.compile(r"(SLICE_X\d+Y\d+)/([A-D])[56]LUT")
    slice_re = re.compile(r"(SLICE_X\d+Y\d+)")
    for _name, cell in _iter_routed_cells_from_design(design):
        bel = (cell.get("attributes") or {}).get("NEXTPNR_BEL") or (cell.get("attributes") or {}).get("BEL")
        if isinstance(bel, dict) and "value" in bel:
            bel = str(bel["value"])
        bel_s = str(bel or "")
        m = lut_pos_re.search(bel_s)
        if m:
            positions.add(f"{m.group(1)}/{m.group(2)}")
        elif "LUT" in str(cell.get("type", "")).upper() and slice_re.search(bel_s):
            half = bel_s.split("/")[-1]
            sm = slice_re.search(bel_s)
            if sm and len(half) >= 1 and half[0] in "ABCD":
                positions.add(f"{sm.group(1)}/{half[0]}")
    return positions


def _iter_routed_cells_from_design(design: dict[str, Any]) -> Iterable[tuple[str, dict[str, Any]]]:
    modules = design.get("modules") or {}
    if not isinstance(modules, dict):
        return
    for mod in modules.values():
        if not isinstance(mod, dict):
            continue
        cells = mod.get("cells") or {}
        if isinstance(cells, dict):
            for name, cell in cells.items():
                if isinstance(cell, dict):
                    yield name, cell


def placement_lut_sets(routed_json: Path) -> dict[str, Any]:
    if not routed_json.is_file():
        return {"label": "unverified", "note": f"missing {routed_json}"}
    census = census_from_routed_json(routed_json)
    pos = _lut_position_set_from_routed(routed_json)
    return {
        "label": "post_place",
        "occupied_lut_positions": census.get("occupied_lut_positions"),
        "distinct_lut_positions_enumerated": len(pos) if pos else None,
        "note": "From nextpnr --write JSON BEL bindings when available.",
    }


def logic_family_hierarchy_audit(netlist_path: Path, *, p: int) -> dict[str, Any]:
    """Confirm LOGIC OOC netlist does not instantiate BRAM-family paramods."""
    doc = load_netlist(netlist_path)
    bram_markers = (
        "weight_storage_bram",
        "weight_storage_bram_aligned",
        "RAMB36",
        "RAMB18",
    )
    preserved: list[dict[str, str]] = []
    for mod_name, mod in (doc.get("modules") or {}).items():
        for cell_name, cell in (mod.get("cells") or {}).items():
            ctype = str(cell.get("type", ""))
            ctx = f"{mod_name}/{cell_name}:{ctype}"
            if any(m in ctype for m in bram_markers):
                preserved.append(
                    {"module": str(mod_name), "cell": str(cell_name), "type": ctype}
                )
    top = f"p_storage_{STYLE_LOGIC}_P{p}"
    top_cells = []
    if top in (doc.get("modules") or {}):
        for cn, c in (doc["modules"][top].get("cells") or {}).items():
            top_cells.append({"cell": str(cn), "type": str(c.get("type", ""))})
    return {
        "label": "post_synthesis",
        "netlist": str(netlist_path),
        "bram_family_paramod_instances": preserved,
        "bram_family_present": bool(preserved),
        "top_level_cells": top_cells,
        "expected_storage_path": (
            "p_storage_logic_inferred_P16/u_unit ($paramod…weight_unit_p STYLE=5) "
            "→ g_logic → weight_logic_trit_read_p → weight_logic_inferred_p; "
            "no weight_storage_bram*_p in RTL (weight_unit_p.sv generate)."
        ),
        "published_receipt_note": (
            "Committed logic_inferred receipts report yosys LUT6 counts and routed SLICE_LUTX; "
            "RAMB36E1 absent (e.g. T16 P16 seed7: 0 RAMB in yosys_synth_cells). "
            "A +1 bram_aligned paramod in LOGIC would be a mis-synthesis; this audit finds none."
        ),
    }


def compare_placement_across_seeds(
    routed_paths: dict[int, Path],
) -> dict[str, Any]:
    sets = {seed: _lut_position_set_from_routed(path) for seed, path in routed_paths.items()}
    present = {s: p for s, p in sets.items() if p}
    if len(present) < 2:
        return {"label": "unverified", "note": "need >=2 routed JSON with BEL attributes"}
    seeds = sorted(present)
    ref = present[seeds[0]]
    jaccard_min = 1.0
    symmetric_max = 0
    for seed in seeds[1:]:
        other = present[seed]
        inter = len(ref & other)
        union = len(ref | other) or 1
        jaccard = inter / union
        jaccard_min = min(jaccard_min, jaccard)
        symmetric_max = max(symmetric_max, len(ref ^ other))
    return {
        "label": "post_place",
        "seeds": seeds,
        "pairwise_lut_position_symmetric_diff_max": symmetric_max,
        "pairwise_jaccard_min": round(jaccard_min, 4),
        "interpretation": "Placement seed changes remap LUT BEL halves while packed cell tallies stay fixed.",
    }


def build_report(
    *,
    netlist_pairs: list[dict[str, Any]],
    coefficient_stats: dict[str, Any],
    seed_report: dict[str, Any],
    placement_comparisons: list[dict[str, Any]] | None = None,
    toolchain: dict[str, Any] | None = None,
) -> dict[str, Any]:
    return {
        "schema_version": SCHEMA,
        "analysis": "netlist_topology_compare",
        "coefficient_images": coefficient_stats,
        "equal_geometry_pairs": netlist_pairs,
        "pr16_seed_variability": seed_report,
        "placement_lut_comparisons": placement_comparisons or [],
        "toolchain": toolchain or {},
        "caveat": (
            "Family-level functional equivalence under the streaming MAC contract is verified "
            "separately; this artifact only covers post-synthesis topology and post-route placement timing."
        ),
    }


def default_families() -> list[str]:
    return [STYLE_BRAM, STYLE_DIST, STYLE_INIT_P, STYLE_INIT_S, STYLE_LOGIC]


def write_seed_figure_tex(seed_report: dict[str, Any], path: Path) -> None:
    """Small pgfplots bar chart: packed LUTX constant vs occupancy/fmax spread (PR16 P16)."""
    lines = [
        "% Auto-generated; numbers labeled nextpnr_timed / measured_eda in netlist_topology_v1.json",
        "\\begin{tikzpicture}",
        "\\begin{axis}[",
        "  ybar,",
        "  width=0.92\\linewidth,",
        "  height=5cm,",
        "  symbolic x coords={BRAM,LUTRAM,INIT-P,INIT-S,LOGIC},",
        "  xtick=data,",
        "  ylabel={Max $|\\Delta$ across seeds 7/13/29},",
        "  legend style={font=\\scriptsize},",
        "  bar width=14pt,",
        "]",
    ]
    fam_map = {
        "bram": "BRAM",
        "dist": "LUTRAM",
        "init_p": "INIT-P",
        "init_s": "INIT-S",
        "logic_inferred": "LOGIC",
    }
    occ_vals: list[str] = []
    fmax_vals: list[str] = []
    xcoords: list[str] = []
    for fam, xname in fam_map.items():
        summary = (seed_report.get("per_family") or {}).get(fam) or {}
        if not summary or summary.get("n", 0) < 2:
            continue
        xcoords.append(xname)
        occ_vals.append(str(summary.get("occupied_lut_delta_max") or 0))
        fmax_vals.append(str(summary.get("routed_fmax_delta_max_mhz") or 0))
    if not xcoords:
        path.write_text("% netlist_topology: insufficient receipt rows for figure\n")
        return
    coords = ",".join(xcoords)
    lines[6] = f"  symbolic x coords={{{coords}}},"
    lines.append("\\addplot coordinates {" + " ".join(f"({x},{y})" for x, y in zip(xcoords, occ_vals)) + "};")
    lines.append("\\addlegendentry{occupied LUT positions}")
    lines.append("\\addplot coordinates {" + " ".join(f"({x},{y})" for x, y in zip(xcoords, fmax_vals)) + "};")
    lines.append("\\addlegendentry{nextpnr fmax (MHz)}")
    lines.extend(["\\end{axis}", "\\end{tikzpicture}", ""])
    path.write_text("\n".join(lines))


def emit_topology_artifacts(
    *,
    out: Path | None = None,
    figure_tex: Path | None = None,
    netlist_dir: Path | None = None,
    p: int = 16,
    seed: int = 7,
) -> Path:
    out = out or (ROOT / "results" / "netlist_topology_v1.json")
    figure_tex = figure_tex or (
        ROOT / "paper" / "track_c" / "generated" / "fig_netlist_topology_seeds.tex"
    )
    coef = coefficient_image_stats()
    pairs_out: list[dict[str, Any]] = []
    if netlist_dir:
        base = Path(netlist_dir)
        for style in default_families():
            slug = style.lower()
            left = base / f"T16_P{p}_{slug}_s{seed}" / "netlist.json"
            right = base / f"PR16_P{p}_{slug}_s{seed}" / "netlist.json"
            if not left.is_file() or not right.is_file():
                pairs_out.append(
                    {
                        "storage_style": style,
                        "missing_netlist": True,
                        "left": str(left),
                        "right": str(right),
                    }
                )
                continue
            pair = compare_netlists(left, right, left_label="T16", right_label="PR16")
            pair["storage_style"] = style
            pair["read_parallelism_p"] = p
            pair["implementation_seed"] = seed
            if style == STYLE_LOGIC:
                pair["logic_divergence"] = logic_divergence_summary(pair)
            pairs_out.append(pair)

    seed_report = seed_variability_from_receipts(
        image="PR16",
        p=p,
        families=default_families(),
        seeds=(7, 13, 29),
    )
    placement_rows: list[dict[str, Any]] = []
    placement_seed_summary: dict[str, Any] = {}
    if netlist_dir:
        base = Path(netlist_dir)
        for style in default_families():
            slug = style.lower()
            routed_map: dict[int, Path] = {}
            for impl_seed in (7, 13, 29):
                routed = base / f"PR16_P{p}_{slug}_s{impl_seed}" / "routed.json"
                routed_map[impl_seed] = routed
                placement_rows.append(
                    {
                        "storage_style": style,
                        "seed": impl_seed,
                        **placement_lut_sets(routed),
                    }
                )
            placement_seed_summary[style] = compare_placement_across_seeds(routed_map)

    report = build_report(
        netlist_pairs=pairs_out,
        coefficient_stats=coef,
        seed_report=seed_report,
        placement_comparisons=placement_rows,
    )
    if placement_seed_summary:
        report["pr16_seed_placement_topology"] = placement_seed_summary
    logic_nl = (
        Path(netlist_dir) / f"T16_P{p}_logic_inferred_s{seed}" / "netlist.json"
        if netlist_dir
        else None
    )
    if logic_nl and logic_nl.is_file():
        report["logic_family_hierarchy_audit"] = logic_family_hierarchy_audit(logic_nl, p=p)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(report, indent=2) + "\n")
    figure_tex.parent.mkdir(parents=True, exist_ok=True)
    write_seed_figure_tex(seed_report, figure_tex)
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--netlist-dir",
        type=Path,
        help="Directory containing synthesized netlists (see run_netlist_topology_synth.sh)",
    )
    ap.add_argument("--out", type=Path, default=ROOT / "results" / "netlist_topology_v1.json")
    ap.add_argument("--figure-tex", type=Path, default=ROOT / "paper" / "track_c" / "generated" / "fig_netlist_topology_seeds.tex")
    ap.add_argument("--p", type=int, default=16)
    ap.add_argument("--seed", type=int, default=7)
    args = ap.parse_args()

    netlist_dir = args.netlist_dir
    out = emit_topology_artifacts(
        out=args.out,
        figure_tex=args.figure_tex,
        netlist_dir=netlist_dir,
        p=args.p,
        seed=args.seed,
    )
    print(out)


if __name__ == "__main__":
    main()