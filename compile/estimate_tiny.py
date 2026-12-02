"""Full-chip area estimate for the tiny model. This is an estimate.

``ankhdjet estimate`` reads a Hugging Face config. The local checkpoint
is exposed by patching ``hf_hub_download``. The primary number is the
sky130_v4 as-built descriptor. sky130_biroma_bound is a density bound,
not a result from this flow.
"""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from compile.hf_local import patch_local_repo

CKPT = ROOT / "model" / "checkpoint"
OUT = ROOT / "results" / "estimate_tiny.txt"


class _Tee:
    def __init__(self, sink):
        self.sink = sink
        self.buf = []

    def write(self, text):
        self.sink.write(text)
        self.buf.append(text)

    def flush(self):
        self.sink.flush()


def _run(argv: list[str]) -> str:
    from ankhdjet.estimate.report import main

    tee = _Tee(sys.stdout)
    old = sys.stdout
    sys.stdout = tee
    try:
        rc = main(argv)
    finally:
        sys.stdout = old
    if rc != 0:
        raise SystemExit(f"ankhdjet estimate failed ({rc}) for {argv}")
    return "".join(tee.buf)


def main() -> None:
    if not (CKPT / "config.json").is_file():
        raise SystemExit(f"missing {CKPT}; run model/train.py first")
    patch_local_repo(CKPT)
    common = [
        "--repo-id", "local/tiny-ternary",
        "--k-bits", "8",
        "--subcol-rows", "64",
        "--die-budget-mm2", "20",
        "--kv-context", "128",
    ]
    parts = [
        "ESTIMATE. Not a place-and-route measurement.\n",
        "Primary descriptor: sky130_v4, the as-built 130 nm CiROM tile\n",
        "(2.21 um^2/weight in the Ankhdjet pack). Die budget 20 mm^2 is\n",
        "only the estimator's fitting target.\n\n",
        "===== sky130_v4 (as-built descriptor) =====\n",
        _run(["--pdk", "sky130_v4", *common]),
        "\n===== sky130_biroma_bound (density bound, not as-built) =====\n",
        "The biroma_bound pack is a 0.325 um^2/weight ceiling. Ankhdjet\n",
        "marks that encoding NO-GO at 130 nm. The number below is not a\n",
        "prediction of this mask set.\n\n",
        _run(["--pdk", "sky130_biroma_bound", *common]),
    ]
    text = "".join(parts)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(text)
    print(f"\nwrote {OUT}")


if __name__ == "__main__":
    main()
