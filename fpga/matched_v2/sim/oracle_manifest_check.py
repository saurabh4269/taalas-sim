#!/usr/bin/env python3
"""Cross-check generated cells against WP01 oracle manifest/fixtures (read-only)."""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
MANIFEST = ROOT / "results" / "matched_v2" / "oracle" / "manifest.json"
FIXTURE = ROOT / "results" / "matched_v2" / "oracle" / "fixture_t16_p8_layout.json"


def _load_manifest() -> dict:
    if not MANIFEST.is_file():
        raise SystemExit(f"missing WP01 manifest {MANIFEST}")
    return json.loads(MANIFEST.read_text())


def check_cell_meta(cell_dir: Path, *, image: str = "T16", p: int = 8) -> None:
    meta = json.loads((cell_dir / "cell_meta.json").read_text())
    man = _load_manifest()["layout_compare"][image][f"P{p}"]
    assert meta["word_digest"] == man["packed_words_op_payload_sha256"]
    assert meta["op_stream_digest"] == man["scheduled_op_codes_sha256"]
    if p == 8 and image == "T16" and FIXTURE.is_file():
        fix = json.loads(FIXTURE.read_text())
        assert fix["differing_count"] == man["differing_count"] == 2045
        wt = fix["word_tests"][0]
        # word hex lives in layout_compare too
        assert man["word1_hex"]["op"] == wt["op_packed_hex"] == "8596"


def run_oracle_module_if_present() -> int:
    """Run WP01 oracle self-test when eval tree is present (subprocess, no code copy)."""
    oracle_main = ROOT / "eval" / "matched_v2" / "oracle" / "__main__.py"
    if not oracle_main.is_file():
        return 0
    proc = subprocess.run(
        [sys.executable, "-m", "eval.matched_v2.oracle"],
        cwd=ROOT,
        capture_output=True,
        text=True,
    )
    if proc.returncode != 0:
        sys.stderr.write(proc.stderr)
        return proc.returncode
    return 0


def main() -> int:
    import argparse

    ap = argparse.ArgumentParser()
    ap.add_argument("--cell-dir", type=Path, required=True)
    ap.add_argument("--image", default="T16")
    ap.add_argument("--p", type=int, default=8)
    args = ap.parse_args()
    check_cell_meta(args.cell_dir, image=args.image, p=args.p)
    print("manifest_check: ok")
    return run_oracle_module_if_present()


if __name__ == "__main__":
    raise SystemExit(main())