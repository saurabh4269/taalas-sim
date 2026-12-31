#!/usr/bin/env python3
"""Deterministic byte substitutions for hash-pinned anonymised export files."""

from __future__ import annotations

import re
from typing import NamedTuple

# Order: longest path prefixes first (literal string replace on UTF-8 text).
PATH_REPLACEMENTS: tuple[tuple[str, str], ...] = (
    ("/agent/repos/taalas-sim/", "/work/repo/"),
    ("/home/ubuntu/taalas-research/", "/work/research/"),
    ("/home/ubuntu/taalas-ws/", "/work/ws/"),
    ("/workspace/taalas-research/", "/work/research/"),
    ("/home/ubuntu/", "/work/home/"),
    ("/workspace/", "/work/workspace/"),
    ("/agent/repos/", "/work/repos/"),
)

# Exact token replacements before broad patterns.
TOKEN_REPLACEMENTS: tuple[tuple[str, str], ...] = (
    ("taalas-experiment-v2", "mask-experiment-v2"),
    ("taalas-prospective-v1-manifest", "mask-prospective-v1-manifest"),
    ("taalas_protocol_v2", "mask_protocol_v2"),
    ("taalas_counters", "mask_counters"),
    ("taalas-sim", "mask-sim"),
    ("TAALAS_", "MASK_"),
)

# Case-insensitive identity scrub (applied after path + exact tokens).
IDENTITY_REPLACEMENTS: tuple[tuple[re.Pattern[str], str], ...] = (
    (re.compile(r"Indian\s+Institute\s+of\s+Technology\s+Bombay", re.I), "[REDACTED INSTITUTION]"),
    (re.compile(r"IIT\s+Bombay", re.I), "[REDACTED INSTITUTION]"),
    (re.compile(r"\bIITB\b", re.I), "[REDACTED INSTITUTION]"),
    (re.compile(r"\bBombay\b", re.I), "[REDACTED INSTITUTION]"),
    (re.compile(r"saurabh4269", re.I), "[REDACTED_USER]"),
    (re.compile(r"thExplorers42", re.I), "[REDACTED_USER]"),
    (re.compile(r"\bsaurabh\b", re.I), "[REDACTED_USER]"),
    (re.compile(r"taalas", re.I), "mask"),
)


class SubstitutionRecord(NamedTuple):
    old: str
    new: str
    count: int


def substitution_catalog() -> list[dict[str, str]]:
    """Machine-readable list of replacement rules (for RESEAL_MAPPING.json)."""
    rows: list[dict[str, str]] = []
    for old, new in PATH_REPLACEMENTS:
        rows.append({"kind": "path_prefix", "old": old, "new": new})
    for old, new in TOKEN_REPLACEMENTS:
        rows.append({"kind": "token", "old": old, "new": new})
    for pattern, repl in IDENTITY_REPLACEMENTS:
        rows.append({"kind": "regex", "old": pattern.pattern, "new": repl, "flags": "i"})
    return rows


def apply_text(text: str) -> tuple[str, list[SubstitutionRecord]]:
    """Apply all rules; return new text and per-rule hit counts."""
    records: list[SubstitutionRecord] = []
    for old, new in PATH_REPLACEMENTS:
        if old not in text:
            continue
        n = text.count(old)
        text = text.replace(old, new)
        records.append(SubstitutionRecord(old=old, new=new, count=n))
    for old, new in TOKEN_REPLACEMENTS:
        if old not in text:
            continue
        n = text.count(old)
        text = text.replace(old, new)
        records.append(SubstitutionRecord(old=old, new=new, count=n))
    for pattern, repl in IDENTITY_REPLACEMENTS:
        text, n = pattern.subn(repl, text)
        if n:
            records.append(SubstitutionRecord(old=pattern.pattern, new=repl, count=n))
    return text, records


def apply_file_bytes(data: bytes) -> tuple[bytes, list[SubstitutionRecord]]:
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        return data, []
    new_text, records = apply_text(text)
    if new_text == text:
        return data, []
    return new_text.encode("utf-8"), records