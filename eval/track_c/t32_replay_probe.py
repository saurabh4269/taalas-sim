#!/usr/bin/env python3
"""One JSON object: CPU fingerprint + strict T32 replay digests (CI matrix)."""

from __future__ import annotations

import json
import sys

from eval.track_c.verify_t32_freeze_replay import apply_deterministic_replay_env

apply_deterministic_replay_env()

from eval.track_c.t32_replay_fingerprint import cpu_fingerprint
from eval.track_c.verify_t32_freeze_replay import (
    EXPECTED_BUNDLE_SHA256,
    EXPECTED_MODEL_DIGEST_SHA256,
    FIT_ANCHOR_SHORT,
    _git_rev_parse,
    _worktree_replay,
)


def main() -> None:
    anchor = _git_rev_parse(FIT_ANCHOR_SHORT)
    replayed, _results = _worktree_replay(anchor=anchor)
    print(
        json.dumps(
            {
                "fit_anchor": anchor,
                "model_digest_sha256": replayed.get("model_digest_sha256"),
                "replayed_bundle_sha256": replayed.get("bundle_sha256"),
                "bundle_ok": replayed.get("bundle_sha256") == EXPECTED_BUNDLE_SHA256,
                "digest_ok": replayed.get("model_digest_sha256")
                == EXPECTED_MODEL_DIGEST_SHA256,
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
