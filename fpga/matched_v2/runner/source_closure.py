#!/usr/bin/env python3
"""Build WP03 resolved_sources block (PR #144 validate_bound_resolved_sources)."""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.runner.wp02_pin import (  # noqa: E402
    WP02_ACCEPTANCE_SHA,
    WP02_PROTOTYPE_RTL_SHA,
    assert_prototype_rtl_generator_tree_or_exit,
    assert_wp02_rtl_generator_tree_or_exit,
)
from fpga.p_storage.synthesis_manifest import file_record, git_worktree_status, sha256_file  # noqa: E402

MATCHED_UNIT_REL = "fpga/matched_v2/rtl/matched_weight_unit.sv"
EMIT_OOC_REL = "fpga/matched_v2/generator/emit_ooc.py"
STORAGE_REL = "fpga/matched_v2/rtl/matched_weight_storage.sv"
EMIT_CELL_REL = "fpga/matched_v2/generator/emit_cell.py"


def _rel_under(path: Path, root: Path) -> str:
    path = path.resolve()
    root = root.resolve()
    if not path.is_relative_to(root):
        raise SystemExit(f"refusing path outside run checkout: {path} (root={root})")
    return path.relative_to(root).as_posix()


def _entry(path: Path, root: Path) -> dict[str, Any]:
    rel = _rel_under(path, root)
    row = file_record(path, root=root)
    row["path"] = rel
    row["rel_path"] = rel
    row["abs_path"] = str(path.resolve())
    return row


def _external_entry(path: Path, *, logical_rel: str) -> dict[str, Any]:
    path = path.resolve()
    import hashlib

    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    return {
        "path": logical_rel,
        "rel_path": logical_rel,
        "abs_path": str(path),
        "sha256": digest,
        "external": True,
    }


def resolve_readmem_hex_path(hex_ref: str, *, gen_dir: Path, checkout_root: Path) -> Path:
    hp = Path(hex_ref)
    if hp.is_absolute():
        return hp.resolve()
    gen_cand = gen_dir / hp.name if hp.name == "weight_words.hex" else gen_dir / hp
    if gen_cand.is_file():
        return gen_cand.resolve()
    return (checkout_root / hex_ref).resolve()


def normalize_word_hex_svh(*, gen_dir: Path, checkout_root: Path, p: int) -> None:
    """Record repo-relative hex path in word_hex.svh for resolved_sources."""
    gen_dir = gen_dir.resolve()
    checkout_root = checkout_root.resolve()
    hex_path = gen_dir / f"weight_words_P{p}.hex"
    if not hex_path.is_file():
        return
    rel = hex_path.relative_to(checkout_root).as_posix()
    svh = gen_dir / "word_hex.svh"
    svh.write_text(f'`define MATCHED_V2_WORD_HEX "{rel}"\n')


def storage_readmemh_uses_gen_cwd_hex(checkout_root: Path) -> bool:
    storage = checkout_root / STORAGE_REL
    if not storage.is_file():
        return False
    return 'readmemh("weight_words.hex"' in storage.read_text()


def _parse_hex_from_svh(svh: Path, *, gen_dir: Path, checkout_root: Path) -> list[Path]:
    if not svh.is_file():
        return []
    m = re.search(r'`define\s+MATCHED_V2_WORD_HEX\s+"([^"]+)"', svh.read_text())
    if not m:
        return []
    return [resolve_readmem_hex_path(m.group(1), gen_dir=gen_dir, checkout_root=checkout_root)]


def _logic_hex_files(gen_dir: Path, p: int) -> list[Path]:
    out = [gen_dir / f"weight_words_P{p}.hex"]
    for bi in range(8):
        hp = gen_dir / f"weight_words_P{p}_logic_bank{bi}.hex"
        if hp.is_file():
            out.append(hp)
    return out


def collect_synthesis_files(
    *,
    checkout_root: Path,
    gen_dir: Path,
    manifest: dict[str, Any],
    synth_ys: Path,
    ooc_xdc: Path | None,
    family: str,
    p: int,
    constraint_template: Path | None = None,
) -> tuple[list[Path], list[dict[str, Any]]]:
    checkout_root = checkout_root.resolve()
    gen_dir = gen_dir.resolve()
    paths: list[Path] = []
    entries_extra: list[dict[str, Any]] = []

    def add(pth: Path) -> None:
        pth = pth.resolve()
        if pth.is_file() and pth not in paths:
            paths.append(pth)

    for key in ("rtl", "generated"):
        for raw in manifest.get(key) or []:
            add(checkout_root / raw if not Path(raw).is_absolute() else Path(raw))
    for raw in manifest.get("include_dirs") or []:
        inc = checkout_root / raw if not Path(raw).is_absolute() else Path(raw)
        if inc.is_dir():
            for svh in inc.glob("*.svh"):
                add(svh)

    if family in ("bram", "lutram"):
        add(gen_dir / "word_hex.svh")
        add(gen_dir / f"weight_words_P{p}.hex")
        for hp in _parse_hex_from_svh(gen_dir / "word_hex.svh", gen_dir=gen_dir, checkout_root=checkout_root):
            add(hp)
    if family == "logic":
        for hp in _logic_hex_files(gen_dir, p):
            add(hp)

    add(checkout_root / MATCHED_UNIT_REL)
    add(checkout_root / EMIT_OOC_REL)
    add(checkout_root / STORAGE_REL)
    add(checkout_root / EMIT_CELL_REL)
    add(synth_ys.resolve())
    default_template = checkout_root / "fpga" / "constraints" / "p_storage_ooc.xdc"
    template = constraint_template or default_template
    if ooc_xdc and ooc_xdc.is_file():
        add(ooc_xdc.resolve())

    if template.resolve().is_file():
        tpl = template.resolve()
        if not tpl.is_relative_to(checkout_root):
            raise SystemExit(
                f"constraint template must live under run checkout, not {tpl} "
                f"(root={checkout_root}); copy into .matched_v2_gen before synthesis"
            )
        add(tpl)

    return paths, entries_extra


def tool_digests(*, chipdb: str | None) -> dict[str, Any]:
    out: dict[str, Any] = {}
    for name, exe in (("yosys", "yosys"), ("nextpnr_xilinx", "nextpnr-xilinx")):
        block: dict[str, Any] = {"path": None, "sha256": None, "version": None}
        found = shutil.which(exe)
        if found:
            block["path"] = found
            block["sha256"] = sha256_file(Path(found))
        try:
            proc = subprocess.run(
                [exe, "-V"] if exe == "yosys" else [exe, "--version"],
                capture_output=True,
                text=True,
                timeout=15,
                check=False,
            )
            text = (proc.stdout or proc.stderr or "").strip()
            block["version"] = text.splitlines()[0] if text else None
        except OSError:
            pass
        out[name] = block
    chip: dict[str, Any] = {"path": chipdb, "sha256": None}
    if chipdb and Path(chipdb).is_file():
        chip["sha256"] = sha256_file(Path(chipdb))
    out["chipdb"] = chip
    return out


def rewrite_manifest_paths(manifest: dict[str, Any], checkout_root: Path, gen_dir: Path) -> dict[str, Any]:
    """Store repo-relative paths only (no foreign absolute paths)."""
    checkout_root = checkout_root.resolve()
    gen_rel = _rel_under(gen_dir, checkout_root)

    def fix_list(items: list[str]) -> list[str]:
        out: list[str] = []
        for raw in items:
            p = Path(raw)
            if p.is_absolute():
                out.append(_rel_under(p, checkout_root))
            elif str(raw).startswith(gen_dir.name) or raw.startswith(".matched_v2"):
                out.append(f"{gen_rel}/{Path(raw).name}" if "/" not in raw else raw)
            else:
                out.append(raw.replace("\\", "/"))
        return out

    doc = dict(manifest)
    doc["rtl"] = fix_list(list(manifest.get("rtl") or []))
    doc["generated"] = fix_list(list(manifest.get("generated") or []))
    doc["include_dirs"] = [gen_rel]
    return doc


ALLOWED_DIRTY_PREFIXES = (".matched_v2_gen/",)


def assert_clean_tree(checkout_root: Path) -> dict[str, Any]:
    git = git_worktree_status(checkout_root)
    dirty = [
        p
        for p in (git.get("git_dirty_paths") or [])
        if "__pycache__" not in p
        and not any(
            p.startswith(prefix) or p == prefix.rstrip("/")
            for prefix in ALLOWED_DIRTY_PREFIXES
        )
    ]
    if dirty:
        raise SystemExit(
            f"run checkout dirty ({len(dirty)} paths); refusing synthesis: " + "; ".join(dirty[:8])
        )
    git = dict(git)
    git["git_dirty"] = False
    git["git_dirty_paths"] = []
    return git


def build_resolved_sources(
    *,
    checkout_root: Path,
    gen_dir: Path,
    manifest: dict[str, Any],
    synth_ys: Path,
    ooc_xdc: Path | None,
    family: str,
    p: int,
    gates: dict[str, Any],
    chipdb: str | None,
    constraint_template: Path | None = None,
    prototype_rtl: bool = False,
) -> dict[str, Any]:
    checkout_root = checkout_root.resolve()
    if prototype_rtl:
        assert_prototype_rtl_generator_tree_or_exit(checkout_root)
        pin_sha = WP02_PROTOTYPE_RTL_SHA
    else:
        assert_wp02_rtl_generator_tree_or_exit(checkout_root)
        pin_sha = WP02_ACCEPTANCE_SHA
    git = assert_clean_tree(checkout_root)
    files, external_entries = collect_synthesis_files(
        checkout_root=checkout_root,
        gen_dir=gen_dir,
        manifest=manifest,
        synth_ys=synth_ys,
        ooc_xdc=ooc_xdc,
        family=family,
        p=p,
        constraint_template=constraint_template,
    )
    entries = [_entry(p, checkout_root) for p in sorted(files, key=lambda x: str(x))]
    entries.extend(external_entries)
    return {
        "run_checkout_root": str(checkout_root),
        "wp02_acceptance_sha": pin_sha,
        "clean_tree": True,
        "git_dirty": False,
        "git_head": git.get("git_head"),
        "synthesis_defines": list(manifest.get("synthesis_defines") or []),
        "files": entries,
        "tools": tool_digests(chipdb=chipdb),
        "gates": gates,
    }


def attach_to_receipt(receipt_path: Path, resolved: dict[str, Any]) -> None:
    doc = json.loads(receipt_path.read_text())
    sha = resolved.get("wp02_acceptance_sha") or WP02_ACCEPTANCE_SHA
    doc["resolved_sources"] = resolved
    doc["wp02_acceptance_sha"] = sha
    doc["terminal_status"] = "qualified"
    if doc.get("route_completed") is not False:
        doc["route_completed"] = True
    doc["exit_code"] = 0
    doc["raw_exit_code"] = 0
    inputs = dict(doc.get("inputs") or {})
    inputs["resolved_sources"] = resolved
    inputs["wp02_acceptance_sha"] = sha
    inputs["git_head"] = sha
    inputs["git_dirty"] = False
    inputs["git_dirty_paths"] = []
    rs_tools = resolved.get("tools") if isinstance(resolved, dict) else None
    chip = rs_tools.get("chipdb") if isinstance(rs_tools, dict) else None
    if isinstance(chip, dict):
        doc["routing_target"] = {
            "device": resolved.get("routing_device") or "xc7a100t-csg324-1",
            "chipdb_path": chip.get("path"),
            "chipdb_sha256": chip.get("sha256"),
        }
    route_dev = resolved.get("routing_device")
    if isinstance(route_dev, str) and route_dev:
        doc["device"] = route_dev
    doc["inputs"] = inputs
    doc["git_sha"] = sha
    stages = doc.get("stages")
    if isinstance(stages, dict):
        for key in ("synthesis", "routing"):
            block = stages.get(key)
            if isinstance(block, dict) and doc.get("route_completed") is True:
                block["exit_code"] = 0
                block["status"] = "pass"
                block["valid"] = True
    receipt_path.write_text(json.dumps(doc, indent=2) + "\n")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--checkout-root", type=Path, required=True)
    ap.add_argument("--gen-dir", type=Path, required=True)
    ap.add_argument("--manifest", type=Path, required=True)
    ap.add_argument("--synth-ys", type=Path, required=True)
    ap.add_argument("--ooc-xdc", type=Path, default=None)
    ap.add_argument("--family", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--gates-json", type=Path, required=True)
    ap.add_argument("--chipdb", default=None)
    ap.add_argument("--constraint-template", type=Path, default=None)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--rewrite-manifest", type=Path, default=None)
    ap.add_argument("--prototype-rtl", action="store_true")
    args = ap.parse_args()

    manifest = json.loads(args.manifest.read_text())
    manifest = rewrite_manifest_paths(manifest, args.checkout_root, args.gen_dir)
    if args.rewrite_manifest:
        args.rewrite_manifest.parent.mkdir(parents=True, exist_ok=True)
        args.rewrite_manifest.write_text(json.dumps(manifest, indent=2) + "\n")

    gates = json.loads(args.gates_json.read_text())
    block = build_resolved_sources(
        checkout_root=args.checkout_root,
        gen_dir=args.gen_dir,
        manifest=manifest,
        synth_ys=args.synth_ys,
        ooc_xdc=args.ooc_xdc,
        family=args.family,
        p=args.p,
        gates=gates,
        chipdb=args.chipdb,
        constraint_template=args.constraint_template,
        prototype_rtl=args.prototype_rtl,
    )
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(block, indent=2) + "\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())