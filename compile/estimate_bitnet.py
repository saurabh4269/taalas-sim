"""Full-chip estimate for microsoft/bitnet-b1.58-2B-4T. This is an estimate.

Config only: ``load_config`` downloads config.json and never the
safetensors. The lm_head is off-fabric in the estimator already.
sky130_v4 is the as-built descriptor. sky130_biroma_bound is a density
bound and is labelled as one.
"""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

OUT = ROOT / "results" / "estimate_bitnet_sky130_v4.txt"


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
    common = [
        "--repo-id", "microsoft/bitnet-b1.58-2B-4T",
        "--k-bits", "8",
        "--subcol-rows", "64",
        "--die-budget-mm2", "815",
        "--kv-context", "4096",
    ]
    parts = [
        "ESTIMATE. Not a place-and-route measurement.\n",
        "Model: microsoft/bitnet-b1.58-2B-4T, config.json only.\n",
        "Primary descriptor: sky130_v4 (as-built 130 nm, 2.21 um^2/weight).\n",
        "Die budget 815 mm^2 is the estimator default, not a floorplan.\n\n",
        "===== sky130_v4 (as-built descriptor) =====\n",
        _run(["--pdk", "sky130_v4", *common]),
        "\n===== sky130_biroma_bound (density bound, not as-built) =====\n",
        "NO-GO at 130 nm in the Ankhdjet pack. Shown only as a bound.\n\n",
        _run(["--pdk", "sky130_biroma_bound", *common]),
    ]
    text = "".join(parts)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(text)
    print(f"\nwrote {OUT}")


if __name__ == "__main__":
    main()
