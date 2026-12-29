#!/usr/bin/env python3
"""Unit tests for post-route physical BEL census (nextpnr-xilinx artifacts)."""

from __future__ import annotations

import json
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

FIXTURES = ROOT / "eval" / "fixtures" / "physical_census"
NPNR_FIX = ROOT / "eval" / "fixtures" / "nextpnr"


def main() -> None:
    from fpga.p_storage.physical_census import (  # noqa: E402
        analyze_run_artifacts,
        census_from_routed_json,
        merge_util_and_bel,
        parse_critical_path_breakdown,
        parse_device_utilisation,
        yosys_synth_cells_from_dir,
    )
    from fpga.p_storage.write_receipt import build_receipt  # noqa: E402

    log = (FIXTURES / "timing_routed.log").read_text()
    util = parse_device_utilisation(log)
    assert util["label"] == "measured_eda"
    assert util["by_type"]["SLICE_LUTX"]["used"] == 12
    assert util["by_type"]["SLICE_FFX"]["used"] == 3
    assert util["by_type"]["RAMB18E1"]["used"] == 1

    bel = census_from_routed_json(FIXTURES / "routed_mini.json")
    assert bel["label"] == "measured_eda"
    assert bel["occupied_lut_positions"] == 1
    assert bel["occupied_slices"] == 4
    assert bel["carry4_bel"] == 1
    assert bel["muxf7_bel"] == 1
    assert bel["ramd_bel"] == 1
    assert bel["ramb18e1_sites"] == 1
    assert bel["dsp48e1_sites"] == 1
    assert bel["slice_ffx_bel"] == 1

    merged = merge_util_and_bel(util, bel, wire_overuse=0)
    assert merged["slice_lutx"] == 12
    assert merged["occupied_lut_positions"] == 1
    assert merged["wire_overuse"] == 0

    cp = parse_critical_path_breakdown(log, preferred_clock="clk")
    assert cp["label"] == "measured_eda"
    assert cp["clock_id"] == "clk"
    assert cp["logic_delay_ns"] == 0.72
    assert cp["routing_delay_ns"] == 2.05
    assert cp["hop_count"] == 2
    assert cp["routing_share_pct"] == round(100.0 * 2.05 / (0.72 + 2.05), 2)
    assert "u_ff" in (cp["startpoint"] or "")
    assert "u_dst" in (cp["endpoint"] or "")
    assert cp.get("cp_owner") == "routing-heavy"

    legacy_cp = parse_critical_path_breakdown(
        "Info: Critical path report for clock 'clk_IBUF_I_O' (posedge -> posedge):\n"
        "Info: curr total\n"
        "Info:  0.5  0.5  Source ledCounter_DFFE_Q_DFFLC.Q\n"
        "Info:  1.9  2.4    Net ledCounter[5] (3,17) -> (1,22)\n"
        "Info:  1.0  3.4  Source ledCounter_LUT1_I0_3_LC.F\n"
        "Info:  1.4  4.8    Net led_OBUF_O_I[5] (1,22) -> (0,25)\n"
        "Info: 1.5 ns logic, 3.4 ns routing\n",
        preferred_clock="clk_IBUF_I_O",
    )
    assert legacy_cp["hop_count"] == 2
    assert legacy_cp["logic_delay_ns"] == 1.5

    with tempfile.TemporaryDirectory() as td:
        out = Path(td)
        (out / "yosys.log").write_text(
            "Yosys 0.71\n   Number of cells: 6\n"
            "     LUT6_2 2\n     FDRE 1\n     RAMB36E1 1\n     CARRY4 1\n     MUXF7 1\n"
        )
        (out / "netlist.json").write_text('{"modules": {}}\n')
        y = yosys_synth_cells_from_dir(out, synth_completed=True)
        assert y["lut_cells"] == 2
        assert y["cells_by_type"]["RAMB36E1"] == 1

        (out / "nextpnr.log").write_text(log)
        (out / "routed.json").write_text((FIXTURES / "routed_mini.json").read_text())
        census = analyze_run_artifacts(out, synth_completed=True, route_completed=True, wire_overuse=0)
        assert census["yosys_synth_cells"]["cells_by_type"]["LUT6_2"] == 2
        assert census["routed_physical_bels"]["slice_lutx"] == 12
        assert census["critical_path_breakdown"]["logic_delay_ns"] == 0.72

        rec = build_receipt(
            style="dist",
            p=8,
            dest=out / "dest.json",
            out_dir=out,
            synth_exit=0,
            nextpnr_exit=0,
            period_ns=10.0,
            image_id="T16",
            partition="development",
        )
        assert rec["resources"]["cells_by_type"]["LUT6_2"] == 2
        assert rec["resources"]["yosys_synth_cells"]["lut_cells"] == 2
        assert rec["resources"]["routed_physical_bels"]["slice_lutx"] == 12
        assert rec["resources"]["critical_path_breakdown"]["hop_count"] == 2
        assert rec["resources"]["cells_by_type"] == rec["resources"]["yosys_synth_cells"]["cells_by_type"]

    with tempfile.TemporaryDirectory() as td:
        out = Path(td)
        (out / "yosys.log").write_text("Yosys 0.71\n   Number of cells: 1\n     LUT6 1\n")
        (out / "netlist.json").write_text('{"modules": {}}\n')
        miss = analyze_run_artifacts(out, synth_completed=True, route_completed=False)
        assert miss["routed_physical_bels"]["label"] == "not_applicable"
        assert miss["critical_path_breakdown"]["label"] == "not_applicable"

    miss_timing = parse_critical_path_breakdown((NPNR_FIX / "timing_pass_routed.log").read_text())
    assert miss_timing["label"] == "unverified"

    print("physical_census tests passed")


if __name__ == "__main__":
    main()