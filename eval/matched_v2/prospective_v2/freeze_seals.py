#!/usr/bin/env python3
"""Write protocol, predictions, prior-routing audit, and sha256 sidecars."""

from __future__ import annotations

import hashlib
import subprocess
from pathlib import Path

from eval.matched_v2.prospective_v2.constants import (
    PREDICTIONS_PATH,
    PRIOR_ROUTING_PATH,
    PROTOCOL_PATH,
    SEALS_DIR,
)
from eval.matched_v2.prospective_v2.predictions import write_predictions
from eval.matched_v2.prospective_v2.prior_routing_audit import write_prior_routing_audit
from eval.matched_v2.prospective_v2.protocol import write_protocol


def write_sha256_sidecar(path: Path) -> None:
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    path.with_suffix(path.suffix + ".sha256").write_text(digest + "\n")


def main() -> int:
    SEALS_DIR.mkdir(parents=True, exist_ok=True)
    write_prior_routing_audit(PRIOR_ROUTING_PATH)
    proto = write_protocol(PROTOCOL_PATH)
    write_predictions(PREDICTIONS_PATH, protocol_path=PROTOCOL_PATH)
    for p in (PROTOCOL_PATH, PREDICTIONS_PATH, PRIOR_ROUTING_PATH):
        write_sha256_sidecar(p)
    print(f"protocol_sha256={proto['protocol_sha256']}")
    print(f"analysis_script_sha256={proto['analysis_script_sha256']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())