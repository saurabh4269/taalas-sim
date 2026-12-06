#!/usr/bin/env python3
"""Storage model arithmetic and crossover sanity."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from eval.storage_model import (  # noqa: E402
    FULL_MODEL_TRITS,
    MACRO_TRITS,
    TRITS_PER_LUT6_2,
    build_document,
    lut_storage_cells,
    predict,
    write_json,
)


def main() -> None:
    assert lut_storage_cells("lut_init", FULL_MODEL_TRITS) == FULL_MODEL_TRITS // TRITS_PER_LUT6_2
    assert lut_storage_cells("lut_init", MACRO_TRITS) == 64
    p1_lut = predict("lut_init", 1, n_trits=MACRO_TRITS)
    p1_bram = predict("bram", 1, n_trits=MACRO_TRITS)
    assert p1_lut["lut_storage_sites"] == 64
    assert p1_lut["label"] == "estimated"
    assert p1_bram["ramb36_equiv"] >= 1.0
    assert p1_bram["lut_read_sites"] >= 0
    doc = build_document()
    assert doc["crossover_lut_vs_bram_p"] is not None
    assert all(r["label"] == "estimated" for r in doc["predictions"])

    out = write_json()
    on_disk = json.loads((ROOT / "results" / "storage_model.json").read_text())
    assert on_disk["crossover_lut_vs_bram_p"] == doc["crossover_lut_vs_bram_p"]
    assert out.is_file()
    print("storage_model checks passed")


if __name__ == "__main__":
    main()