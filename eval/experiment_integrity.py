#!/usr/bin/env python3
"""taalas-experiment-v2 receipt integrity: digests, fit_eligible, PILOT7 guards."""

from __future__ import annotations

import hashlib
import json
import shutil
import subprocess
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]

STYLE_TO_S0_STORAGE: dict[str, str] = {
    "lut": "INIT-P",
    "init_p": "INIT-P",
    "init_s": "INIT-S",
    "logic_inferred": "LOGIC",
    "logic": "LOGIC",
    "dist": "LUTRAM",
    "lutram": "LUTRAM",
    "bram": "BRAM",
    "const": "LOGIC",
    "free": "FREE",
}

# Yosys LUT counts this low on a P≥8 macro slice imply ROM/prune or wrong closure (PILOT7 C6).
PRUNED_DATAPATH_LUT_THRESHOLD = 64

PILOT7_DIAGNOSTIC_STYLES = frozenset({"logic_inferred", "dist", "bram", "free"})


def canonical_json(obj: Any) -> str:
    return json.dumps(obj, sort_keys=True, separators=(",", ":"))


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_file(path: Path) -> str | None:
    if not path.is_file():
        return None
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1 << 20), b""):
            digest.update(block)
    return digest.hexdigest()


def _which_binary(name: str) -> Path | None:
    found = shutil.which(name)
    return Path(found) if found else None


def tool_binaries_record() -> dict[str, Any]:
    """Exact tool identity: version line plus sha256 of the resolved executable when present."""
    specs: tuple[tuple[str, list[str]], ...] = (
        ("yosys", ["yosys", "-V"]),
        ("nextpnr_xilinx", ["nextpnr-xilinx", "--version"]),
        ("nextpnr_ecp5", ["nextpnr-ecp5", "--version"]),
    )
    out: dict[str, Any] = {}
    for key, argv in specs:
        entry: dict[str, Any] = {"version": None, "path": None, "sha256": None}
        exe = _which_binary(argv[0])
        if exe is not None:
            entry["path"] = str(exe)
            entry["sha256"] = sha256_file(exe)
        try:
            proc = subprocess.run(argv, capture_output=True, text=True, timeout=20, check=False)
            text = (proc.stdout or proc.stderr or "").strip()
            entry["version"] = text.splitlines()[0] if text else f"exit {proc.returncode}"
        except OSError as exc:
            entry["version"] = f"unavailable: {exc}"
        out[key] = entry
    head = subprocess.run(
        ["git", "-C", str(ROOT), "rev-parse", "HEAD"],
        capture_output=True,
        text=True,
        check=False,
    )
    out["git_head"] = head.stdout.strip() if head.returncode == 0 else None
    return out


def enrich_inputs_manifest(manifest: dict[str, Any], *, root: Path | None = None) -> dict[str, Any]:
    """Ensure every listed input file carries a sha256 when present on disk."""
    root = root or ROOT
    doc = dict(manifest)
    files: list[dict[str, Any]] = []
    for rec in doc.get("files") or []:
        row = dict(rec)
        rel = row.get("path")
        if row.get("present") and rel:
            path = root / str(rel)
            if path.is_file() and not row.get("sha256"):
                row["sha256"] = sha256_file(path)
        files.append(row)
    doc["files"] = files
    from fpga.p_storage.synthesis_manifest import git_worktree_status  # noqa: WPS433

    git = git_worktree_status(root)
    if doc.get("git_head") in (None, ""):
        doc["git_head"] = git.get("git_head")
    doc["git_dirty"] = git.get("git_dirty")
    doc["git_dirty_paths"] = git.get("git_dirty_paths")
    return doc


def configuration_payload(
    *,
    style: str,
    p: int,
    period_ns: float,
    device: str,
    macro_trits: int,
    strategy_id: str,
    experiment_id: str,
    configuration_id: str,
    root: Path | None = None,
    yosys_sources: list[dict[str, Any]] | None = None,
) -> dict[str, Any]:
    root = root or ROOT
    storage = STYLE_TO_S0_STORAGE.get(style.strip().lower(), style)
    fileset: dict[str, Any] | None = None
    try:
        from fpga.vivado.s0_filesets import PRIMARY_PART, p_storage_ooc_sources  # noqa: WPS433

        part = PRIMARY_PART if "sbg484" in device.lower() else device.replace("-", "")
        fileset = p_storage_ooc_sources(storage, p, part=part)
    except (ValueError, FileNotFoundError):
        fileset = None

    closure: list[dict[str, Any]] = []
    if yosys_sources is not None:
        closure = [dict(row) for row in yosys_sources]
    else:
        from fpga.p_storage.synthesis_manifest import yosys_verilog_sources  # noqa: WPS433

        closure = yosys_verilog_sources(style, p, root=root)

    from fpga.box_queue.clock_manifest import target_mhz_from_period_ns  # noqa: WPS433

    template = root / "fpga" / "constraints" / "p_storage_ooc.xdc"
    return {
        "configuration_id": configuration_id,
        "experiment_id": experiment_id,
        "strategy_id": strategy_id,
        "device": device,
        "read_parallelism_p": p,
        "storage_style": style,
        "storage_realization": storage,
        "macro_trits": macro_trits,
        "clock": {
            "period_ns": float(period_ns),
            "target_mhz": target_mhz_from_period_ns(period_ns),
            "constraint_template": str(template.relative_to(root)) if template.is_relative_to(root) else str(template),
            "constraint_template_sha256": sha256_file(template),
        },
        "source_closure": closure,
        "emit_style": (fileset or {}).get("emit_style"),
        "top": (fileset or {}).get("top"),
    }


def configuration_digest(payload: dict[str, Any]) -> str:
    return sha256_bytes(canonical_json(payload).encode())


def infer_pack_completed(
    out_dir: Path,
    *,
    synth_completed: bool,
    route_completed: bool,
) -> bool:
    """Packing is distinct from synthesis: require nextpnr placement/pack evidence."""
    if not synth_completed:
        return False
    if route_completed:
        return True
    nlog = out_dir / "nextpnr.log"
    if not nlog.is_file():
        return False
    text = nlog.read_text(errors="replace")
    return any(
        needle in text
        for needle in (
            "Running placement",
            "Placing cells",
            "Running router",
            "Routing complete.",
            "post-routing legalisation",
        )
    )


def init_mapping_suspect(receipt: dict[str, Any]) -> bool:
    from fpga.p_storage.explicit_init import (  # noqa: WPS433
        expected_init_p_leaves,
        expected_init_s_leaves,
    )
    from fpga.p_storage.layout import word_depth  # noqa: WPS433

    style = str(receipt.get("storage_style") or "")
    if style == "lut":
        style = "init_p"
    if style not in ("init_p", "init_s"):
        return False
    p = int(receipt.get("read_parallelism_p") or 0)
    macro = int(receipt.get("macro_trits") or 2048)
    dw = word_depth(macro, p)
    exp = expected_init_s_leaves(p, dw) if style == "init_s" else expected_init_p_leaves(p, dw)
    res = receipt.get("resources") or {}
    lut_cells = res.get("lut_cells_yosys")
    if lut_cells is None:
        return True
    return int(lut_cells) < exp // 2


def pruned_datapath_suspect(receipt: dict[str, Any]) -> bool:
    style = str(receipt.get("storage_style") or "")
    if style in ("init_p", "init_s", "lut", "free"):
        return False
    if style not in PILOT7_DIAGNOSTIC_STYLES and style not in ("lut", "bram", "dist", "const"):
        return False
    res = receipt.get("resources") or {}
    lut_cells = res.get("lut_cells_yosys")
    if lut_cells is None:
        return False
    p = int(receipt.get("read_parallelism_p") or 1)
    if p < 8:
        return False
    return int(lut_cells) < PRUNED_DATAPATH_LUT_THRESHOLD


def fit_eligibility(
    receipt: dict[str, Any],
    *,
    require_v2_fields: bool = True,
) -> tuple[bool, str | None]:
    """Return (fit_eligible, rejection_reason)."""
    if receipt.get("schema_version") != "taalas-experiment-v2":
        return False, "schema_not_v2"

    digest = receipt.get("config_digest") or receipt.get("configuration_sha256")
    if require_v2_fields and not digest:
        return False, "missing_config_digest"

    tools = receipt.get("tools") or {}
    if require_v2_fields:
        yosys = tools.get("yosys")
        if isinstance(yosys, str):
            return False, "tools_not_hashed"
        if isinstance(yosys, dict) and yosys.get("path") and not yosys.get("sha256"):
            return False, "missing_tool_binary_sha256"

    partition = str(receipt.get("partition") or "")
    if partition in ("historical", "exploratory"):
        return False, f"partition_{partition}"

    if not receipt.get("synth_completed"):
        return False, "synthesis_incomplete"
    if not receipt.get("pack_completed") and receipt.get("route_completed"):
        return False, "pack_not_completed"

    fc = receipt.get("failure_class")
    if fc in ("mapping_failure", "synthesis_failure", "tooling_failure", "memory_cap"):
        return False, fc or "failure_class"
    if fc == "timing_unverified":
        return False, "timing_unverified"

    if receipt.get("route_completed"):
        if receipt.get("route_legal") is not True:
            return False, "route_not_legal"
    else:
        return False, "route_incomplete"

    if init_mapping_suspect(receipt):
        return False, "init_mapping_failure"

    if pruned_datapath_suspect(receipt):
        return False, "pruned_weight_datapath"

    if str(receipt.get("image_id")) == "PILOT7" and str(receipt.get("storage_style")) in PILOT7_DIAGNOSTIC_STYLES:
        if pruned_datapath_suspect(receipt) or receipt.get("storage_style") == "free":
            return False, "pilot7_diagnostic_only"

    from eval.s0_matrix import matrix_fit_eligible  # noqa: WPS433

    if not matrix_fit_eligible(
        image_id=str(receipt.get("image_id") or ""),
        partition=partition,
        p=int(receipt.get("read_parallelism_p") or 0),
    ):
        return False, "holdout_partition"

    explicit = receipt.get("fit_rejection_reason")
    if explicit:
        return False, str(explicit)

    return True, None


def apply_integrity_fields(
    receipt: dict[str, Any],
    *,
    root: Path | None = None,
    period_ns: float | None = None,
    out_dir: Path | None = None,
) -> dict[str, Any]:
    """Mutate receipt with digests, enriched inputs/tools, pack_completed, fit_eligible."""
    root = root or ROOT
    doc = dict(receipt)
    style = str(doc.get("storage_style") or "")
    p = int(doc.get("read_parallelism_p") or 0)
    period = float(period_ns if period_ns is not None else (doc.get("clock") or {}).get("period_ns", 10.0))
    cfg_id = str(doc.get("configuration_id") or f"p_sweep_ooc_P{p}_{style}")
    run_path = out_dir or (Path(doc["_run_dir"]) if doc.get("_run_dir") else None)
    syn_manifest: dict[str, Any] | None = None
    yosys_sources: list[dict[str, Any]] | None = None
    if run_path is not None:
        from fpga.p_storage.synthesis_manifest import (  # noqa: WPS433
            assert_sources_match_manifest,
            load_manifest,
        )

        for name in ("synthesis_manifest.json", "wp02_synthesis_manifest.json"):
            syn_manifest = load_manifest(run_path / name)
            if syn_manifest:
                break
        if syn_manifest and syn_manifest.get("kind") == "yosys_synthesis_manifest":
            assert_sources_match_manifest(syn_manifest, root=root)
            yosys_sources = syn_manifest.get("sources")
        synth_ys = run_path / "synth.ys"
        if not yosys_sources and synth_ys.is_file():
            from fpga.p_storage.synthesis_manifest import parse_verilog_paths_from_synth_ys  # noqa: WPS433

            yosys_sources = parse_verilog_paths_from_synth_ys(synth_ys, root=root)
    payload = configuration_payload(
        style=style,
        p=p,
        period_ns=period,
        device=str(doc.get("device") or "xc7a200t-sbg484-1"),
        macro_trits=int(doc.get("macro_trits") or 2048),
        strategy_id=str(doc.get("strategy_id") or "openxc7_ooc_default"),
        experiment_id=str(doc.get("experiment_id") or "E01"),
        configuration_id=cfg_id,
        root=root,
        yosys_sources=yosys_sources,
    )
    digest = configuration_digest(payload)
    doc["configuration_sha256"] = digest
    doc["config_digest"] = digest
    doc["configuration"] = payload

    doc["inputs"] = enrich_inputs_manifest(doc.get("inputs") or {}, root=root)
    from fpga.p_storage.synthesis_manifest import git_worktree_status  # noqa: WPS433

    git_stat = git_worktree_status(root)
    doc["git_sha"] = git_stat.get("git_head")
    doc["git_dirty"] = git_stat.get("git_dirty")
    if syn_manifest:
        doc["synthesis_manifest"] = {
            "path": str((run_path / "synthesis_manifest.json").relative_to(root))
            if run_path and (run_path / "synthesis_manifest.json").is_relative_to(root)
            else "synthesis_manifest.json",
            "sha256": sha256_file(run_path / "synthesis_manifest.json"),
            "synth_script_sha256": syn_manifest.get("synth_script_sha256"),
        }
    merged_tools = dict(doc.get("tools") or {})
    for key, val in tool_binaries_record().items():
        if key == "git_head":
            continue
        if isinstance(val, dict):
            prior = merged_tools.get(key)
            merged_tools[key] = {**prior, **val} if isinstance(prior, dict) else val
    doc["tools"] = merged_tools

    route_completed = bool(doc.get("route_completed"))
    synth_completed = bool(doc.get("synth_completed"))
    if run_path is not None:
        doc["pack_completed"] = infer_pack_completed(
            run_path,
            synth_completed=synth_completed,
            route_completed=route_completed,
        )
    elif route_completed and synth_completed:
        doc["pack_completed"] = True

    eligible, reason = fit_eligibility(doc, require_v2_fields=True)
    doc["fit_eligible"] = eligible
    doc["fit_rejection_reason"] = None if eligible else reason
    return doc


def annotate_pilot7_invalid_receipt(doc: dict[str, Any]) -> dict[str, Any]:
    """Mark known-bad PILOT7 C6 arms (pruned LOGIC/LUTRAM/BRAM/FREE) diagnostic-only."""
    out = apply_integrity_fields(dict(doc))
    if str(out.get("image_id")) != "PILOT7":
        return out
    style = str(out.get("storage_style") or "")
    if style not in PILOT7_DIAGNOSTIC_STYLES:
        return out
    reason: str | None = None
    if style == "free" or out.get("failure_class") == "timing_unverified":
        reason = "pilot7_free_timing_unverified"
    elif pruned_datapath_suspect(out):
        reason = "pilot7_pruned_datapath"
    if reason:
        out["fit_eligible"] = False
        out["fit_rejection_reason"] = reason
        out["diagnostic_only"] = True
        note = f"DIAGNOSTIC ONLY (not paper-eligible): {reason}."
        out["notes"] = f"{note} {out.get('notes') or ''}".strip()
    return out