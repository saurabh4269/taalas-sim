#!/usr/bin/env python3
"""Receipt schema, timing classification and migration tests."""

from __future__ import annotations

import json
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
FIXTURES = ROOT / "eval" / "fixtures" / "nextpnr"


def _import():
    from eval.receipts import (  # noqa: E402
        SCHEMA_V2,
        SCHEMA_VERSION,
        canonical_receipt,
        count_distributed_and_srl,
        load_receipt,
        measured_points,
        migrate_v1_to_v2,
        parse_receipt_name,
        validate_receipt,
    )
    from eval.s0_matrix import planned_matrix, partition_manifest  # noqa: E402
    from fpga.box_queue.clock_manifest import (  # noqa: E402
        nextpnr_freq_arg,
        target_mhz_from_period_ns,
        write_ooc_xdc,
    )
    from fpga.box_queue.route_log import analyze_nextpnr_log  # noqa: E402
    from fpga.p_storage.write_receipt import build_receipt  # noqa: E402

    return locals()


def _sample_v1() -> dict:
    return {
        "schema_version": 1,
        "experiment": "p_sweep_ooc",
        "device": "xc7a200t",
        "macro_trits": 2048,
        "read_parallelism_p": 32,
        "storage_style": "lut",
        "label": "measured",
        "source": "results/p_storage_P32_lut.json",
        "inputs": {"checkpoint": {"present": True}},
        "exit_code": 0,
        "resources": {
            "slice_lutx": 120,
            "slice_lutx_label": "measured",
        },
    }


def main() -> None:
    env = _import()
    SCHEMA_VERSION = env["SCHEMA_VERSION"]
    SCHEMA_V2 = env["SCHEMA_V2"]
    validate_receipt = env["validate_receipt"]
    parse_receipt_name = env["parse_receipt_name"]
    measured_points = env["measured_points"]
    load_receipt = env["load_receipt"]
    migrate_v1_to_v2 = env["migrate_v1_to_v2"]
    canonical_receipt = env["canonical_receipt"]
    count_distributed_and_srl = env["count_distributed_and_srl"]
    planned_matrix = env["planned_matrix"]
    partition_manifest = env["partition_manifest"]
    target_mhz_from_period_ns = env["target_mhz_from_period_ns"]
    nextpnr_freq_arg = env["nextpnr_freq_arg"]
    write_ooc_xdc = env["write_ooc_xdc"]
    analyze_nextpnr_log = env["analyze_nextpnr_log"]
    build_receipt = env["build_receipt"]

    assert target_mhz_from_period_ns(10.0) == 100.0
    assert nextpnr_freq_arg(10.0) == "100"

    sample = _sample_v1()
    sample["schema_version"] = SCHEMA_VERSION
    validate_receipt(sample)
    assert parse_receipt_name(Path("p_storage_P32_lut.json")) == (32, "lut")

    m = migrate_v1_to_v2(
        {
            **sample,
            "exit_code": 1,
            "label": "tooling_failure",
            "failure_class": "tooling_failure",
            "resources": {
                **sample["resources"],
                "routed_fmax_mhz": 69.82,
                "routed_fmax_mhz_label": "nextpnr-timed",
                "wire_overuse": 0,
            },
        }
    )
    assert m["schema_version"] == SCHEMA_V2
    assert m["route_completed"] is True
    assert m["timing_met"] is False
    assert m["failure_class"] == "timing_miss"

    miss = analyze_nextpnr_log(
        (FIXTURES / "timing_miss_routed.log").read_text(),
        target_mhz=100.0,
        routed_json_path=Path("/dev/null"),
        exit_code=1,
    )
    assert miss["route_completed"] is False

    counts = count_distributed_and_srl({"RAM64M": 32, "LUT6": 10})
    assert counts["distributed_ram_cells"] == 32

    assert len(planned_matrix()) > 50
    assert "calibration" in partition_manifest()["partitions"]

    template = ROOT / "fpga" / "constraints" / "p_storage_ooc.xdc"
    with tempfile.TemporaryDirectory() as td:
        td_path = Path(td)
        write_ooc_xdc(template=template, dest=td_path / "ooc.xdc", period_ns=10.0)
        from fpga.box_queue.clock_manifest import period_ns_from_xdc_line  # noqa: E402

        xdc_text = (td_path / "ooc.xdc").read_text()
        period = period_ns_from_xdc_line(xdc_text)
        assert period is not None and period >= 0.1
        assert period == 10.0

        routed_path = td_path / "routed.json"
        routed_path.write_text('{"overutilized": 0}\n')
        miss2 = analyze_nextpnr_log(
            (FIXTURES / "timing_miss_routed.log").read_text(),
            target_mhz=100.0,
            routed_json_path=routed_path,
            exit_code=1,
        )
        assert miss2["route_completed"] is True
        assert miss2["route_legal"] is True
        assert miss2["timing_met"] is False
        assert miss2["failure_class"] == "timing_miss"
        assert miss2["routed_fmax_mhz"] == 87.67

        pass_log = analyze_nextpnr_log(
            (FIXTURES / "timing_pass_routed.log").read_text(),
            target_mhz=100.0,
            routed_json_path=routed_path,
            exit_code=0,
        )
        assert pass_log["timing_met"] is True
        assert pass_log["failure_class"] is None

        place_only = analyze_nextpnr_log(
            (FIXTURES / "placement_only.log").read_text(),
            target_mhz=100.0,
        )
        assert place_only["route_completed"] is False
        assert place_only["failure_class"] == "placement_only"

        illegal = analyze_nextpnr_log(
            (FIXTURES / "illegal_route.log").read_text(),
            target_mhz=100.0,
            routed_json_path=routed_path,
            exit_code=0,
        )
        assert illegal["route_legal"] is False
        assert illegal["failure_class"] == "illegal_route"

        p = td_path / "p_storage_P8_bram.json"
        doc = _sample_v1()
        doc["read_parallelism_p"] = 8
        doc["storage_style"] = "bram"
        validate_receipt({**doc, "storage_style": "init_p"}, path=None)
        validate_receipt({**doc, "storage_style": "free"}, path=None)
        doc["resources"]["slice_lutx"] = 40
        p.write_text(json.dumps(doc))
        pts = measured_points(td_path)
        assert len(pts) == 1 and pts[0]["p"] == 8 and pts[0]["style"] == "bram"
        load_receipt(p)

        fail = td_path / "p_storage_P32_bram.json"
        fdoc = _sample_v1()
        fdoc["read_parallelism_p"] = 32
        fdoc["storage_style"] = "bram"
        fdoc["label"] = "tooling_failure"
        fdoc["exit_code"] = 152
        fdoc["failure_class"] = "memory_cap"
        fdoc["resources"]["slice_lutx"] = 0
        fail.write_text(json.dumps(fdoc))
        pts = measured_points(td_path)
        assert len(pts) == 1 and pts[0]["style"] == "bram" and pts[0]["p"] == 8
        load_receipt(fail)

        out_dir = td_path / "run"
        out_dir.mkdir()
        (out_dir / "yosys.log").write_text("Yosys 0.71\n   Number of cells: 1\n     LUT6 1\n")
        (out_dir / "netlist.json").write_text('{"modules": {}}\n')
        (out_dir / "nextpnr.log").write_text((FIXTURES / "timing_miss_routed.log").read_text())
        (out_dir / "routed.json").write_text('{"overutilized": 0}\n')
        rec = build_receipt(
            style="lut",
            p=8,
            dest=td_path / "dest.json",
            out_dir=out_dir,
            synth_exit=0,
            nextpnr_exit=1,
            period_ns=10.0,
            image_id="T16",
            partition="development",
        )
        assert rec["schema_version"] == SCHEMA_V2
        assert rec["route_completed"] is True
        assert rec["route_legal"] is True
        assert rec["stages"]["routing"]["valid"] is True
        assert rec["timing_met"] is False
        assert rec["failure_class"] == "timing_miss"
        assert rec.get("config_digest")
        validate_receipt(rec)

    print("receipt checks passed")


if __name__ == "__main__":
    main()