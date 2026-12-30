#!/usr/bin/env python3
"""One JSON object: CPU fingerprint + ADR-116 T32 replay contract (CI matrix)."""

from __future__ import annotations

import json
import sys

from eval.track_c.verify_t32_freeze_replay import apply_deterministic_replay_env

apply_deterministic_replay_env()

from eval.track_c.t32_replay_fingerprint import cpu_fingerprint
from eval.track_c.verify_t32_freeze_replay import (
    FIT_ANCHOR_SHORT,
    _git_rev_parse,
    _worktree_replay,
    verify_replay_contract,
)
from pathlib import Path

COMMITTED_FREEZE_PATH = (
    Path(__file__).resolve().parents[2]
    / "paper"
    / "track_c"
    / "preregistered"
    / "tournament_predictions_t32_sealed.json"
)


def main() -> None:
    anchor = _git_rev_parse(FIT_ANCHOR_SHORT)
    committed = json.loads(COMMITTED_FREEZE_PATH.read_text())
    replayed, model_dict, results_dir = _worktree_replay(anchor=anchor)
    contract = verify_replay_contract(
        committed, replayed, model_dict, results_dir=results_dir
    )
    print(
        json.dumps(
            {
                "fit_anchor": anchor,
                "model_digest_sha256": replayed.get("model_digest_sha256"),
                "replayed_bundle_sha256": replayed.get("bundle_sha256"),
                "replay_variant": contract["replay_variant"],
                "rounded_model_digest_sha256": contract["rounded_model_digest_sha256"],
                "contract_ok": True,
                "cpu": cpu_fingerprint(),
            },
            sort_keys=True,
        )
    )


if __name__ == "__main__":
    try:
        main()
    except SystemExit as exc:
        print(json.dumps({"status": "error", "message": str(exc)}), file=sys.stderr)
        raise