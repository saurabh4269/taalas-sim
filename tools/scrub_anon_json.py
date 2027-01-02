#!/usr/bin/env python3
"""Parse JSON, redact string fields, re-serialize (export-safe; no regex-on-raw-text)."""

from __future__ import annotations

import json
from typing import Any

from tools.scrub_anon_content import scrub_file_bytes, scrub_text


def scrub_json_value(value: Any) -> Any:
    if isinstance(value, str):
        return scrub_text(value)
    if isinstance(value, list):
        return [scrub_json_value(v) for v in value]
    if isinstance(value, dict):
        return {k: scrub_json_value(v) for k, v in value.items()}
    return value


def scrub_json_bytes(data: bytes) -> bytes:
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        return data
    try:
        doc = json.loads(text)
    except json.JSONDecodeError:
        return scrub_file_bytes(data)
    scrubbed = scrub_json_value(doc)
    return (json.dumps(scrubbed, indent=2, ensure_ascii=False) + "\n").encode("utf-8")


def verify_json_bytes(data: bytes) -> None:
    json.loads(data.decode("utf-8"))