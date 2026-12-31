#!/usr/bin/env python3
"""Deanonymising substitutions for FCCM export trees (stdlib re only)."""

from __future__ import annotations

import re
from collections.abc import Callable

# Callable replacements avoid re.sub interpreting backslashes in literal strings
# (e.g. a mistaken r"\\Institute…" replacement raises re.error: bad escape \\I).
Rule = tuple[re.Pattern[str], Callable[[re.Match[str]], str]]


def _lit(text: str) -> Callable[[re.Match[str]], str]:
    return lambda _m: text


REPLACEMENTS: list[Rule] = [
    (re.compile(r"/home/[^\"<> ]*"), _lit("[REDACTED_HOME]")),
    (re.compile(r"/workspace/[^\"<> ]*"), _lit("[REDACTED_WORKSPACE]")),
    (re.compile(r"/agent/repos/[^\"<> ]*"), _lit("[REDACTED_CHECKOUT]")),
    (
        re.compile(r"/agent/repos/taalas-sim/[^\"<> ]*"),
        _lit("[REDACTED_CHECKOUT]"),
    ),
    (re.compile(r'https://github\.com/[^"<> ]*'), _lit("[REDACTED_REPO_URL]")),
    (re.compile(r'https://cursor\.com/[^"<> ]*'), _lit("[REDACTED_AGENT_URL]")),
    (
        re.compile(r"[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}"),
        _lit("[REDACTED_EMAIL]"),
    ),
    (re.compile(r"saurabh4269", re.I), _lit("[REDACTED_USER]")),
    (re.compile(r"Saurabh Gupta"), _lit("[REDACTED_AUTHOR]")),
    (re.compile(r"Indian Institute of Technology Bombay", re.I), _lit("[REDACTED INSTITUTION]")),
    (re.compile(r"IIT\s+Bombay", re.I), _lit("[REDACTED INSTITUTION]")),
    (re.compile(r"\bIITB\b", re.I), _lit("[REDACTED INSTITUTION]")),
    (re.compile(r"thExplorers42", re.I), _lit("[REDACTED_USER]")),
]


def scrub_text(text: str) -> str:
    for pattern, repl_fn in REPLACEMENTS:
        text = pattern.sub(repl_fn, text)
    return text


def scrub_file_bytes(data: bytes) -> bytes:
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        return data
    scrubbed = scrub_text(text)
    if scrubbed == text:
        return data
    return scrubbed.encode("utf-8")