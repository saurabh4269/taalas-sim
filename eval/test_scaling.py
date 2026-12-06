#!/usr/bin/env python3
"""The scaling file does not invent a 2-layer point or a censored fit."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from eval.scaling import build  # noqa: E402


def main() -> None:
    doc = build()
    assert doc["two_layer_slice"] == "not run"
    x = doc["nextpnr_xilinx"]
    assert [p["layers"] for p in x["points"]] == [1, 4]
    assert x["runtime_fit"] is None
    assert x["memory_fit"] is None
    assert x["congestion_fit"] is None
    assert x["points"][0]["router_overuse"][0]["iter"] == 6
    assert x["points"][1]["router_overuse"][0]["iter"] == 1

    e = doc["nextpnr_ecp5"]
    assert [p["lut4"] for p in e["points"]] == [1494, 3251, 26440]
    assert e["points"][2]["nextpnr_wall_s"] == 9 * 60 + 36.81
    slope = e["runtime_fit_vs_lut4"]["slope_log_y_vs_log_x"]
    assert 1.0 < slope < 3.0
    assert e["congestion_fit"] is None
    assert doc["openroad"]["runtime_fit"] is None

    cmds = doc["slice2_commands"]
    assert "STAGE=place" in cmds["place"] and "CLK_NS=40" in cmds["place"]
    assert "LAYERS=2" in cmds["route"] and "ROUTER=router1" in cmds["route"]
    assert cmds["place"].index("place") < len(cmds["place"])

    on_disk = json.loads((ROOT / "results" / "scaling.json").read_text())
    assert on_disk["two_layer_slice"] == "not run"
    issue = (ROOT / "docs" / "heap-upstream-issue.md").read_text()
    assert "Not filed" in issue
    assert "2147483646" in issue
    assert "1000000000" in issue
    assert "#1371" in issue
    script = (ROOT / "eval" / "slice2_box.sh").read_text()
    assert "nextpnr" in script and "run_xc7_box.sh slice" in script
    assert "exec " not in script
    print("scaling checks passed")


if __name__ == "__main__":
    main()
