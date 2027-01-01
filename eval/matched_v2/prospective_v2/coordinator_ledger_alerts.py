#!/usr/bin/env python3
"""Silent poll hooks: bogus failures, 3+ real attempts (coordinator only)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

from eval.matched_v2.prospective_v2.constants import ROOT

ALERT_DIR = ROOT / "logs"
BOGUS_ALERT = ALERT_DIR / "prospective_v2_integrity_alert.txt"
INTERVENTION_ALERT = ALERT_DIR / "prospective_v2_intervention_required.txt"
SCORE_DONE = ALERT_DIR / "prospective_v2_score_complete.marker"


def analyze(doc: dict) -> tuple[list[str], list[str]]:
    corrections = doc.get("corrections", [])
    invalidated = {
        c.get("invalidates_correction_id")
        for c in corrections
        if c.get("action") == "invalid_failure_record"
    }
    bogus_lines: list[str] = []
    per_cell: dict[str, int] = {}
    for c in corrections:
        if c.get("action") != "routing_attempt_failed":
            continue
        cid = c.get("correction_id")
        if cid in invalidated:
            continue
        key = str(c.get("cell_key", ""))
        ec = c.get("exit_code")
        logp = c.get("log_path")
        if ec == 0 or not logp:
            bogus_lines.append(f"bogus routing_attempt_failed {cid} {key} ec={ec} log={logp}")
        else:
            per_cell[key] = per_cell.get(key, 0) + 1
    intervention = [f"{k} real_failures={n}" for k, n in sorted(per_cell.items()) if n >= 3]
    return bogus_lines, intervention


def main() -> int:
    doc = json.loads(sys.stdin.read())
    bogus, intervention = analyze(doc)
    ALERT_DIR.mkdir(parents=True, exist_ok=True)
    code = 0
    if bogus:
        BOGUS_ALERT.write_text("\n".join(bogus) + "\n", encoding="utf-8")
        code = 1
    if intervention:
        prev = INTERVENTION_ALERT.read_text() if INTERVENTION_ALERT.is_file() else ""
        new_body = prev + ("\n" if prev else "") + "\n".join(intervention) + "\n"
        INTERVENTION_ALERT.write_text(new_body, encoding="utf-8")
        code = 2 if code == 0 else 3
    return code


if __name__ == "__main__":
    raise SystemExit(main())