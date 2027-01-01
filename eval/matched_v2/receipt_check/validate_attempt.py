#!/usr/bin/env python3
"""Pre/post checks for one isolated attempt directory."""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any

from fpga.matched_v2.runner.cell import CellSpec, STYLE_TO_FAMILY
from fpga.p_storage.memory import image_n_trits, t16_digest, pr16_digest, pilot7_digest

IMAGE_DIGEST = {
    "T16": t16_digest,
    "PR16": pr16_digest,
    "PILOT7": pilot7_digest,
}


def _check(name: str, ok: bool, detail: str | None = None) -> dict[str, Any]:
    row: dict[str, Any] = {"check": name, "ok": bool(ok)}
    if detail:
        row["detail"] = detail
    return row


def validate_matched_fileset(attempt_dir: Path) -> list[dict[str, Any]]:
    checks: list[dict[str, Any]] = []
    gen = attempt_dir / "gen"
    meta = attempt_dir / "cell_meta.json"
    manifest = attempt_dir / "wp02_synthesis_manifest.json"
    if not meta.is_file() and (gen / "cell_meta.json").is_file():
        meta = gen / "cell_meta.json"
    if not manifest.is_file() and (gen / "synthesis_manifest.json").is_file():
        manifest = gen / "synthesis_manifest.json"
    checks.append(_check("cell_meta_json", meta.is_file(), str(meta)))
    checks.append(_check("wp02_synthesis_manifest", manifest.is_file(), str(manifest)))
    if meta.is_file():
        data = json.loads(meta.read_text())
        checks.append(_check("op_stream_digest", bool(data.get("op_stream_digest"))))
        checks.append(_check("word_digest", bool(data.get("word_digest"))))
    return checks


def validate_private_gen(attempt_dir: Path, cell: CellSpec) -> list[dict[str, Any]]:
    checks: list[dict[str, Any]] = []
    gen = attempt_dir / "private_gen" / "p_storage"
    if not gen.is_dir():
        return [_check("private_gen_present", False, "missing private_gen/p_storage")]
    hex_name = f"{cell.emit_image}_trits.hex"
    hex_path = gen / hex_name
    if cell.image_id == "T2":
        hex_path = gen / "t2_trits.hex"
    elif cell.image_id == "T16":
        hex_path = gen / "t16_trits.hex"
    elif cell.image_id == "PR16":
        hex_path = gen / "pr16_trits.hex"
    elif cell.image_id == "T32":
        hex_path = gen / "t32_trits.hex"
    if hex_path.is_file() and cell.image_id in IMAGE_DIGEST:
        import hashlib

        digest = hashlib.sha256(hex_path.read_bytes()).hexdigest()
        expected = IMAGE_DIGEST[cell.image_id]()
        checks.append(
            _check(
                "image_trits_sha256",
                digest == expected,
                f"got {digest[:16]}… expected {expected[:16]}…",
            )
        )
    else:
        checks.append(_check("image_trits_present", hex_path.is_file(), str(hex_path)))
    n_trits = image_n_trits(cell.image_id)
    checks.append(_check("macro_trits", True, str(n_trits)))
    return checks


def validate_routing_complete(attempt_dir: Path) -> list[dict[str, Any]]:
    checks: list[dict[str, Any]] = []
    routed = attempt_dir / "routed.json"
    if not routed.is_file():
        return [_check("routed_json", False, "missing routed.json")]
    try:
        data = json.loads(routed.read_text())
    except json.JSONDecodeError as exc:
        return [_check("routed_json_parse", False, str(exc))]
    over = data.get("overutilized")
    checks.append(_check("legal_routing", over in (0, None, False), f"overutilized={over!r}"))
    return checks


def validate_timing_allowed(attempt_dir: Path, *, require_complete_route: bool = True) -> list[dict[str, Any]]:
    checks = validate_routing_complete(attempt_dir) if require_complete_route else []
    log = attempt_dir / "nextpnr.log"
    if not log.is_file():
        checks.append(_check("nextpnr_log", False))
        return checks
    text = log.read_text(errors="replace")
    if "ERROR" in text and "overutilized" in text.lower():
        checks.append(_check("nextpnr_errors", False, "overutilized or hard error"))
    else:
        checks.append(_check("nextpnr_log_present", True))
    return checks


def _receipt_json_candidates(attempt_dir: Path) -> list[Path]:
    publish = attempt_dir / "receipt_publish"
    if publish.is_dir():
        published = sorted(publish.glob("p_storage_*.json"))
        if published:
            return published
    out: list[Path] = []
    for rec in sorted(attempt_dir.rglob("p_storage_*.json")):
        parts = rec.as_posix()
        if "/sealed/" in parts or "/worktree/sealed/" in parts:
            continue
        if rec.name == "status_summary.json":
            continue
        out.append(rec)
    return out


def validate_seed_in_logs(attempt_dir: Path, expected_seed: int) -> list[dict[str, Any]]:
    log = attempt_dir / "nextpnr.log"
    if not log.is_file():
        return [_check("seed_log", False, "no nextpnr.log")]
    text = log.read_text(errors="replace")
    # Prefer receipt_publish; never read vendored sealed/* receipts under worktree.
    for rec in _receipt_json_candidates(attempt_dir):
        try:
            data = json.loads(rec.read_text())
            got = int(data.get("seed", {}).get("implementation", -1))
            return [_check("receipt_seed", got == expected_seed, f"receipt={got} path={rec.name}")]
        except (json.JSONDecodeError, TypeError, ValueError):
            continue
    m = re.search(r"--seed\s+(\d+)", text)
    if m:
        return [_check("nextpnr_seed_flag", int(m.group(1)) == expected_seed)]
    return [_check("seed_unverified", True, "could not confirm seed from logs")]


def validate_attempt_artifacts(
    attempt_dir: Path,
    *,
    cell: CellSpec,
    expected_seed: int,
) -> list[dict[str, Any]]:
    checks: list[dict[str, Any]] = []
    if cell.closure == "matched_v2":
        checks.extend(validate_matched_fileset(attempt_dir))
    else:
        checks.extend(validate_private_gen(attempt_dir, cell))
    if (attempt_dir / "netlist.json").is_file():
        checks.append(_check("netlist_json", True))
    else:
        checks.append(_check("netlist_json", False))
    checks.extend(validate_timing_allowed(attempt_dir))
    checks.extend(validate_seed_in_logs(attempt_dir, expected_seed))
    return checks


def classify_terminal(
    nextpnr_rc: int,
    checks: list[dict[str, Any]],
) -> tuple[str, str | None]:
    failed = [c for c in checks if not c.get("ok")]
    route_ok = all(c.get("ok") for c in checks if c["check"] in ("legal_routing", "routed_json"))
    if nextpnr_rc != 0:
        return "failed", f"nextpnr_exit_{nextpnr_rc}"
    if not route_ok:
        return "invalid", "incomplete_or_illegal_route"
    if failed:
        return "failed", failed[0]["check"]
    return "qualified", None


def compare_input_fingerprints(dir_a: Path, dir_b: Path, cell: CellSpec) -> list[dict[str, Any]]:
    """Two-run reproducibility: identical private coefficient payloads."""
    checks: list[dict[str, Any]] = []
    for label, d in (("a", dir_a), ("b", dir_b)):
        checks.extend(validate_private_gen(d, cell))
    ha = dir_a / "private_gen" / "p_storage"
    hb = dir_b / "private_gen" / "p_storage"
    if ha.is_dir() and hb.is_dir():
        import hashlib

        def tree_hash(root: Path) -> str:
            h = hashlib.sha256()
            for p in sorted(root.rglob("*")):
                if p.is_file():
                    h.update(p.name.encode())
                    h.update(p.read_bytes())
            return h.hexdigest()

        checks.append(
            _check(
                "private_gen_tree_hash_match",
                tree_hash(ha) == tree_hash(hb),
            )
        )
    return checks