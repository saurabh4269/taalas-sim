"""Cross-check measured_eda rollups recorded on the WP02 RC branch (derived from repo JSON)."""

from __future__ import annotations

import json
import subprocess
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
MATRIX = "results/matched_v2/synth/synth_matrix_results.json"


@dataclass
class RefResult:
    name: str
    passed: bool
    label: str
    detail: str
    counterexample: dict | None = None


def _rows_at_sha(sha: str) -> list[dict]:
    txt = subprocess.check_output(["git", "-C", str(ROOT), "show", f"{sha}:{MATRIX}"], text=True)
    return json.loads(txt)


def reference_lut6_checks(*, wp02_sha: str, image: str, p: int) -> list[RefResult]:
    label = "derived"
    try:
        rows = _rows_at_sha(wp02_sha)
    except subprocess.CalledProcessError:
        return [
            RefResult(
                "wp02_synth_matrix_present",
                False,
                label,
                f"cannot read {MATRIX} at {wp02_sha[:8]}",
            )
        ]
    by_family = {
        (r["image"], r["p"], r["family"]): r for r in rows if "rollup" in r and "family" in r
    }
    out = [
        RefResult(
            "wp02_synth_matrix_present",
            True,
            label,
            f"{len(rows)} rows at {wp02_sha[:8]}",
        )
    ]
    for family, exp_lut6, exp_lut62 in (("init_s", 1042, 0), ("logic", 1044, 0)):
        key = (image, p, family)
        row = by_family.get(key)
        if not row:
            out.append(
                RefResult(
                    f"wp02_{family}_lut6_reference",
                    False,
                    label,
                    f"missing row {key}",
                )
            )
            continue
        lut6 = int(row["rollup"].get("LUT6", 0))
        lut62 = int(row["rollup"].get("LUT6_2", 0))
        out.append(
            RefResult(
                f"wp02_{family}_lut6_reference",
                lut6 == exp_lut6 and lut62 == exp_lut62,
                "measured_eda",
                f"WP02 RC synth_matrix {family}: LUT6={lut6} LUT6_2={lut62} "
                f"(expected init_s 1042 / logic 1044, zero LUT6_2)",
                None if lut6 == exp_lut6 else {"row": row},
            )
        )
        out.append(
            RefResult(
                f"wp02_{family}_no_bram",
                int(row["rollup"].get("ramb_total", 0)) == 0,
                "measured_eda",
                f"{family} ramb_total={row['rollup'].get('ramb_total')}",
            )
        )
    return out