"""Fingerprint coefficient bytes actually loaded into synthesis (INIT / readmemh hex)."""

from __future__ import annotations

import hashlib
import json
import re
from pathlib import Path
from typing import Any

INIT64_RE = re.compile(r"\.INIT\(64'h([0-9a-fA-F]{16})\)")
READMEMH_RE = re.compile(r"\$readmemh\s*\(\s*\"([^\"]+)\"")
WORD_HEX_RE = re.compile(r'`define\s+MATCHED_V2_WORD_HEX\s+"([^"]+)"')


def _sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def _digest_init_literals(sv_text: str) -> str:
    inits = [m.group(1).lower() for m in INIT64_RE.finditer(sv_text)]
    payload = ",".join(inits).encode()
    return _sha256_bytes(payload)


def _canonical_hex_payload(hex_text: str) -> bytes:
    lines: list[str] = []
    for raw in hex_text.splitlines():
        line = raw.strip()
        if not line or line.startswith("//"):
            continue
        if line.startswith("@"):
            continue
        lines.append(line.upper())
    return ("\n".join(lines) + "\n").encode() if lines else b""


def _digest_hex_file(path: Path) -> str:
    """SHA-256 of the on-disk hex file (audit / Yosys readmemh bytes)."""
    return _sha256_bytes(path.read_bytes())


def _resolve_hex_path(gen_dir: Path, ref: str) -> Path:
    p = Path(ref)
    if p.is_absolute():
        return p
    if "/" not in ref:
        return gen_dir / ref
    # logic_inferred readmemh strings are repo-relative from the bound worktree root.
    worktree_root = gen_dir.parent.parent if gen_dir.parent.name == ".matched_v2_gen" else gen_dir
    candidate = (worktree_root / ref).resolve()
    if candidate.is_file():
        return candidate
    by_name = gen_dir / p.name
    if by_name.is_file():
        return by_name
    return candidate


def _readmemh_targets(gen_dir: Path, sv_path: Path) -> list[Path]:
    if not sv_path.is_file():
        return []
    out: list[Path] = []
    for m in READMEMH_RE.finditer(sv_path.read_text()):
        out.append(_resolve_hex_path(gen_dir, m.group(1)))
    return out


def _word_hex_targets(gen_dir: Path) -> list[Path]:
    svh = gen_dir / "word_hex.svh"
    if not svh.is_file():
        return []
    m = WORD_HEX_RE.search(svh.read_text())
    if not m:
        return []
    return [_resolve_hex_path(gen_dir, m.group(1))]


def fingerprint_loaded_memory(*, gen_dir: Path, family: str, p: int) -> dict[str, Any]:
    """Return loaded_memory_sha256 and per-part digests for the synthesis closure."""
    gen_dir = gen_dir.resolve()
    parts: list[dict[str, str]] = []

    def add(role: str, path: Path, digest: str) -> None:
        parts.append({"role": role, "path": str(path.relative_to(gen_dir)) if path.is_relative_to(gen_dir) else str(path), "sha256": digest})

    if family == "init_s":
        sv = gen_dir / f"weight_init_s_P{p}.sv"
        add("init_s_literals", sv, _digest_init_literals(sv.read_text()))
    elif family == "init_p":
        sv = gen_dir / f"weight_init_p_P{p}.sv"
        add("init_p_literals", sv, _digest_init_literals(sv.read_text()))
    elif family in ("bram", "lutram"):
        for hp in _word_hex_targets(gen_dir):
            if hp.is_file():
                add("readmemh_hex", hp, _digest_hex_file(hp))
        wp = gen_dir / f"weight_words_P{p}.hex"
        if wp.is_file():
            d = _digest_hex_file(wp)
            if not any(p["sha256"] == d and p["role"] == "readmemh_hex" for p in parts):
                add("weight_words_hex", wp, d)
    elif family == "logic":
        sv = gen_dir / f"weight_logic_inferred_P{p}.sv"
        for hp in _readmemh_targets(gen_dir, sv):
            if hp.is_file():
                add("readmemh_hex", hp, _digest_hex_file(hp))
        for bi in range(8):
            hp = gen_dir / f"weight_words_P{p}_logic_bank{bi}.hex"
            if hp.is_file():
                add(f"logic_bank{bi}_hex", hp, _digest_hex_file(hp))
        if not parts and sv.is_file():
            add("logic_inferred_sv", sv, _sha256_bytes(sv.read_bytes()))
    else:
        raise ValueError(f"unknown family {family!r}")

    parts_sorted = sorted(parts, key=lambda row: (row["role"], row["path"]))
    envelope = json.dumps(
        {"family": family, "p": p, "parts": parts_sorted},
        sort_keys=True,
        separators=(",", ":"),
    ).encode()
    return {
        "loaded_memory_sha256": _sha256_bytes(envelope),
        "loaded_memory_parts": parts_sorted,
    }