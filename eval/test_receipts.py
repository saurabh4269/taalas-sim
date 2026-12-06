#!/usr/bin/env python3
"""P-sweep receipt schema reader."""

from __future__ import annotations

import json
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from eval.receipts import (  # noqa: E402
    SCHEMA_VERSION,
    load_receipt,
    measured_points,
    parse_receipt_name,
    validate_receipt,
)


def _sample() -> dict:
    return {
        "schema_version": SCHEMA_VERSION,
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
    validate_receipt(_sample())
    assert parse_receipt_name(Path("p_storage_P32_lut.json")) == (32, "lut")
    with tempfile.TemporaryDirectory() as td:
        p = Path(td) / "p_storage_P8_bram.json"
        doc = _sample()
        doc["read_parallelism_p"] = 8
        doc["storage_style"] = "bram"
        doc["resources"]["slice_lutx"] = 40
        p.write_text(json.dumps(doc))
        pts = measured_points(Path(td))
        assert len(pts) == 1 and pts[0]["p"] == 8 and pts[0]["style"] == "bram"
        load_receipt(p)
        fail = Path(td) / "p_storage_P32_bram.json"
        fdoc = _sample()
        fdoc["read_parallelism_p"] = 32
        fdoc["storage_style"] = "bram"
        fdoc["label"] = "tooling_failure"
        fdoc["exit_code"] = 152
        fdoc["failure_class"] = "memory_cap"
        fdoc["resources"]["slice_lutx"] = 0
        fail.write_text(json.dumps(fdoc))
        pts = measured_points(Path(td))
        assert len(pts) == 1 and pts[0]["style"] == "bram" and pts[0]["p"] == 8
        load_receipt(fail)
    print("receipt checks passed")


if __name__ == "__main__":
    main()