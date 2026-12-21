#!/usr/bin/env python3
"""XDC clock period units must be nanoseconds (S0 §10.7)."""

from __future__ import annotations

import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from fpga.box_queue.clock_manifest import (  # noqa: E402
    _MIN_PERIOD_NS,
    format_period_ns_for_xdc,
    period_ns_from_xdc_line,
    write_ooc_xdc,
)
from fpga.box_queue.route_log import analyze_nextpnr_log  # noqa: E402

FIXTURES = ROOT / "eval" / "fixtures" / "nextpnr"


def test_xdc_period_is_nanoseconds_not_seconds() -> None:
    template = ROOT / "fpga" / "constraints" / "p_storage_ooc.xdc"
    with tempfile.TemporaryDirectory() as td:
        dest = Path(td) / "ooc.xdc"
        write_ooc_xdc(template=template, dest=dest, period_ns=10.0)
        text = dest.read_text()
        period = period_ns_from_xdc_line(text)
        assert period is not None
        assert period >= _MIN_PERIOD_NS
        assert period == 10.0
        assert "1e-" not in text
        assert "0.00000001" not in text
        assert "create_clock -period 10" in text


def test_format_period_rejects_sub_nanosecond() -> None:
    try:
        format_period_ns_for_xdc(0.05)
        raised = False
    except ValueError:
        raised = True
    assert raised


def test_nextpnr_inf_constraint_uses_manifest_target() -> None:
    inf_log = (
        "Info: Routing complete.\n"
        "Info: Running post-routing legalisation\n"
        "Info: Max frequency for clock 'clk': 95.00 MHz (FAIL at inf MHz)\n"
        "Info: Program finished normally.\n"
    )
    with tempfile.TemporaryDirectory() as td:
        routed = Path(td) / "routed.json"
        routed.write_text('{"overutilized": 0}\n')
        out = analyze_nextpnr_log(
            inf_log,
            target_mhz=100.0,
            routed_json_path=routed,
            exit_code=0,
        )
    clocks = out.get("clocks") or []
    assert clocks
    assert clocks[-1].get("constraint_mhz") == 100.0
    assert out["timing_met"] is False


def main() -> None:
    test_xdc_period_is_nanoseconds_not_seconds()
    test_format_period_rejects_sub_nanosecond()
    test_nextpnr_inf_constraint_uses_manifest_target()
    print("clock_manifest checks passed")


if __name__ == "__main__":
    main()