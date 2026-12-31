#!/usr/bin/env python3
"""Track C entry: historical linear-layout geometry-vs-seed (delegates to eval.matched_v2.analysis)."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from eval.matched_v2.analysis.bundle import (
    build_full_historical_bundle_doc,
    codex_meta_discrepancies,
    write_geometry_seed_macros,
    write_historical_geometry_bundle,
)

# Re-export for tests importing build_geometry_seed_report
build_geometry_seed_report = build_full_historical_bundle_doc
codex_discrepancy_report = codex_meta_discrepancies


def write_geometry_seed_bundle(*, out_dir: Path | None = None) -> dict[str, Path]:
    """Regenerate bundle; mirrors into paper/track_c/generated when using default layout."""
    from eval.matched_v2.analysis.bundle import DEFAULT_OUT, TRACK_C_LEGACY_OUT

    if out_dir is None or out_dir == TRACK_C_LEGACY_OUT:
        return write_historical_geometry_bundle(
            out_dir=DEFAULT_OUT,
            mirror_track_c=True,
        )
    return write_historical_geometry_bundle(out_dir=out_dir, mirror_track_c=False)


def main() -> None:
    paths = write_geometry_seed_bundle()
    print(json.dumps({k: str(v) for k, v in paths.items()}, indent=2))


if __name__ == "__main__":
    main()