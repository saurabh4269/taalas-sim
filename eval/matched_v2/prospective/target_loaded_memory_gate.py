#!/usr/bin/env python3
"""B2Q prospective target gate: synthesized bytes must be B2Q, not T16."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from fpga.matched_v2.generator.loaded_memory import fingerprint_loaded_memory
from fpga.p_storage.memory import B2Q_LOGICAL_TRITS_SHA256

ROOT = Path(__file__).resolve().parents[3]
T16_REFERENCE_PATH = ROOT / "results/matched_v2/prospective/t16_loaded_memory_reference.json"

# PR #144: coordinator emit before this commit dropped @0 readmemh markers / padding (invalid B2Q bytes).
GEOMETRY_PR144_EMIT_GATE_MIN_COMMIT = "e77452eb90e48b9ff239d048431d76f14dbc4ba8"
GEOMETRY_PR144_IMPORT_REF = "28992aac"

# Codex audit 2027-01-01 (WP02-format scheduled stream; raw hex file bytes).
B2Q_OP_STREAM_DIGEST: dict[int, str] = {
    8: "a242315882c3f03792b31f1f8e54d27eebd7f149877639107ecdecb747ace93c",
    64: "6615e052424415b776e0a12e2bfbcd711ca3f5304c25d27d392c705f2c158673",
}

# Raw on-disk hex file bytes (WP02 @0 + store_word_bits padding); Codex audit 2027-01-01.
AUDIT_B2Q_HEX_DIGEST: dict[tuple[int, str, str], str] = {
    (8, "bram", "weight_words"): "09ba87651a8647141e078708538dba88dfbaad7c25e1158d4c905793e451655b",
    (8, "lutram", "weight_words"): "d6fcd9bb2537d0a908e99c962e1c678d6db18ac5cf1b0fefe5f2feebadf19154",
    (8, "logic", "logic_bank0"): "cc7226a4db0040e1e7be0643b4439d1cd1d9f5613d21f6ebf07342a100a323fd",
    (8, "logic", "logic_bank1"): "38eaf9953e16602f77a595a6764ca557b7d196d0128e7b197d402b3353d583c5",
    (64, "bram", "weight_words"): "0c7b55ca7442d7bed894929b938a6a070c68ead406e8eacdc0fc0932dbd947c7",
    (64, "lutram", "weight_words"): "0c7b55ca7442d7bed894929b938a6a070c68ead406e8eacdc0fc0932dbd947c7",
}


def _audit_roles_for(*, p: int, family: str) -> dict[str, str]:
    fam = FAMILY_ALIASES.get(family, family)
    return {role: digest for (pp, ff, role), digest in AUDIT_B2Q_HEX_DIGEST.items() if pp == p and ff == fam}

FAMILY_ALIASES = {
    "dist": "lutram",
    "logic_inferred": "logic",
    "init_p": "init_p",
    "init_s": "init_s",
    "bram": "bram",
}


def _role_key(role: str) -> str:
    if role.startswith("logic_bank"):
        return role.replace("_hex", "")
    if role in ("readmemh_hex", "weight_words_hex"):
        return "weight_words"
    return role


def validate_b2q_target_loaded_memory(
    *,
    gen_dir: Path,
    family: str,
    p: int,
    cell_meta: dict[str, Any],
    t16_reference_digests: dict[str, str] | None = None,
) -> list[str]:
    """Return issues if gen_dir does not fingerprint as B2Q holdout bytes."""
    issues: list[str] = []
    fam = FAMILY_ALIASES.get(family, family)
    if cell_meta.get("image") != "B2Q":
        issues.append(f"cell_meta.image expected B2Q, got {cell_meta.get('image')!r}")
    row = cell_meta.get("rowmajor_logical_digest")
    if row != B2Q_LOGICAL_TRITS_SHA256:
        issues.append(
            f"rowmajor_logical_digest mismatch: got {row}, expected {B2Q_LOGICAL_TRITS_SHA256}"
        )
    op = cell_meta.get("op_stream_digest")
    expected_op = B2Q_OP_STREAM_DIGEST.get(p)
    if expected_op and op != expected_op:
        issues.append(f"op_stream_digest expected B2Q P{p} {expected_op}, got {op!r}")

    fp = fingerprint_loaded_memory(gen_dir=gen_dir, family=fam, p=p)
    audit_roles = _audit_roles_for(p=p, family=fam)
    seen_roles: set[str] = set()
    for part in fp["loaded_memory_parts"]:
        role = _role_key(part["role"])
        digest = part["sha256"]
        seen_roles.add(role)
        audit_expected = audit_roles.get(role)
        if audit_expected is not None and digest != audit_expected:
            issues.append(
                f"B2Q loaded-memory ({p}, {fam}, {role}) expected audit digest {audit_expected}, got {digest}"
            )
        if t16_reference_digests:
            t16_d = t16_reference_digests.get(role) or t16_reference_digests.get(part["role"])
            if t16_d and digest == t16_d:
                issues.append(
                    f"loaded-memory {part['role']} digest equals T16 reference {t16_d} (must differ for B2Q)"
                )
    for role, expected in audit_roles.items():
        if role not in seen_roles:
            issues.append(
                f"B2Q loaded-memory ({p}, {fam}, {role}) missing from fingerprint; expected audit digest {expected}"
            )
    return issues


def load_t16_reference_table(path: Path = T16_REFERENCE_PATH) -> dict[str, Any]:
    if not path.is_file():
        raise FileNotFoundError(path)
    return json.loads(path.read_text())


def t16_part_digests_for(*, p: int, family: str, table: dict[str, Any] | None = None) -> dict[str, str]:
    fam = FAMILY_ALIASES.get(family, family)
    table = table or load_t16_reference_table()
    block = table.get(f"P{p}/{fam}") or {}
    mapped: dict[str, str] = {}
    for role, digest in block.items():
        mapped[role] = digest
        mapped[_role_key(role)] = digest
    return mapped