#!/usr/bin/env python3
"""Template extraction for benefit measure (mirrors verified-update fallbacks)."""

from __future__ import annotations

from pathlib import Path
from typing import Any

from fpga.matched_v2.reuse.verified_update_template import (
    extract_template,
    extract_template_cells_only,
    save_template,
)


def extract_and_save_template(
    parent_run: Path, *, family: str, out_path: Path
) -> tuple[dict[str, Any], dict[str, Any]]:
    meta: dict[str, Any] = {"lhs_map_deferred": False}
    use_routed_json_decode = False
    try:
        tpl = extract_template(parent_run, family=family)
    except ValueError as exc:
        if family in ("init_s", "bram"):
            tpl = extract_template_cells_only(parent_run, family=family)
            meta.update({"lhs_map_deferred": True, "note": str(exc), "use_routed_json_decode": True})
            save_template(tpl, out_path)
            meta["n_coeff_sites"] = tpl.get("n_coeff_sites")
            return tpl, meta
        if family != "init_p":
            raise
        from fpga.matched_v2.reuse.init_p_prjxray_calib import (
            calibrate_from_parent,
            extract_init_p_template_bel,
        )

        tpl = extract_init_p_template_bel(parent_run)
        init_p_cal6, init_p_cal5, cal_rep = calibrate_from_parent(parent_run)
        pin_ok = bool((cal_rep.get("pin_perm") or {}).get("pass"))
        bel_lhs_ok = (
            tpl["n_lhs_mapped"] > 0
            and init_p_cal6 is not None
            and init_p_cal5 is not None
            and pin_ok
        )
        if bel_lhs_ok:
            meta.update(
                {
                    "init_p_calib_lut6": init_p_cal6.method,
                    "init_p_calib_lut5": init_p_cal5.method,
                    "note": f"bel/lhs fallback: {exc}",
                }
            )
        else:
            tpl = extract_template_cells_only(parent_run, family=family)
            use_routed_json_decode = True
            meta.update({"lhs_map_deferred": True, "note": str(exc), "calibration": cal_rep})
    save_template(tpl, out_path)
    meta["use_routed_json_decode"] = use_routed_json_decode
    meta["n_coeff_sites"] = tpl.get("n_coeff_sites")
    return tpl, meta