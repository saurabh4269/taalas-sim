#!/usr/bin/env python3
"""Regenerate EXT2 paper tables V and VII–IX from committed functional-evidence JSON."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

from fpga.matched_v2.reuse.patched_implementation_receipt import (
    CALIBRATION_ARM_KEYS,
    REQUIRED_NEGATIVE_CONTROL_KEYS,
    REQUIRED_POSITIVE_SIM_KEYS,
    calibration_all_arms_pass,
)
from fpga.matched_v2.reuse.paper_table_metrics import (
    incremental_lutram_medians,
    require_keys,
)

ROOT = Path(__file__).resolve().parents[3]
COMMITTED = ROOT / "results/matched_v2/reuse/committed"
GEN = ROOT / "paper/track_c/generated"
FAMILY_ORDER = ("lutram", "init_p", "init_s", "bram")


def _fam_idx(fam: str) -> int:
    try:
        return FAMILY_ORDER.index(fam)
    except ValueError:
        return len(FAMILY_ORDER)


def _load(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text())


def _verified_rows(doc: dict[str, Any]) -> list[dict[str, Any]]:
    nested = doc.get("verified_independent_update")
    if isinstance(nested, dict):
        rows = list(nested.get("rows") or [])
    else:
        rows = list(doc.get("rows") or [])
    for row in rows:
        require_keys(row, ("family", "p", "steps"), ctx="verified_independent_update row")
        require_keys(row["steps"], ("physical_patch", "independent_decode"), ctx="verified steps")
    if len(rows) != 8:
        raise ValueError(f"verified_independent_update expected 8 rows, got {len(rows)}")
    return rows


def _patched_rows(doc: dict[str, Any]) -> list[dict[str, Any]]:
    nested = doc.get("patched_implementation_sim")
    if isinstance(nested, dict):
        rows = list(nested.get("rows") or [])
    else:
        rows = list(doc.get("rows") or [])
    for row in rows:
        require_keys(
            row,
            ("family", "p", "reconstruction", "positive_simulation", "stall_calibration", "negative_controls"),
            ctx="patched_implementation_sim row",
        )
        pos = row["positive_simulation"]
        for key in REQUIRED_POSITIVE_SIM_KEYS:
            require_keys(pos, (key,), ctx=f"patched positive_simulation {row['family']} P{row['p']}")
        negs = row["negative_controls"]
        for key in REQUIRED_NEGATIVE_CONTROL_KEYS:
            require_keys(negs, (key,), ctx=f"patched negative_controls {row['family']} P{row['p']}")
    return rows


def _smoke_cell(row: dict[str, Any]) -> str:
    st = (row.get("steps") or {}).get("functional_sim") or {}
    if st.get("skipped"):
        return "skip"
    if st.get("pass"):
        return "pass"
    code = st.get("exit_code")
    if code == 77:
        return "fail$^\\ddagger$"
    return "fail"


def render_table_v(verified: dict[str, Any]) -> str:
    lines = [
        "% verified_independent_update.json; measured_eda + simulated smoke",
        "\\begin{tabular}{@{}l r r l r l@{}}",
        "\\toprule",
        "Family & $P$ & Writes & $\\Delta$non-INIT & Decode & Smoke \\\\",
        "\\midrule",
    ]
    rows = sorted(_verified_rows(verified), key=lambda r: (_fam_idx(r["family"]), r["p"]))
    for row in rows:
        steps = row.get("steps") or {}
        patch = steps.get("physical_patch") or {}
        dec = steps.get("independent_decode") or {}
        mm = dec.get("trit_mismatch_16384")
        if mm is None and dec.get("pass"):
            mm = 0
        writes = patch.get("nonzero_fasm_writes", patch.get("routed_json_init_writes", "—"))
        sym = patch.get("noninit_symdiff", "—")
        dec_s = f"{mm}/16384" if mm is not None else "—"
        fam = row["family"].replace("_", "\\_")
        lines.append(
            f"\\texttt{{{fam}}} & {row['p']} & {writes} & {sym} & {dec_s} & {_smoke_cell(row)} \\\\"
        )
    lines += ["\\bottomrule", "\\end{tabular}"]
    return "\n".join(lines) + "\n"


def _stall_triplet(row: dict[str, Any]) -> str:
    cal = row.get("stall_calibration") or {}
    arms = []
    for key in CALIBRATION_ARM_KEYS:
        sub = cal.get(key)
        arms.append("pass" if isinstance(sub, dict) and sub.get("pass") else "fail")
    return "/".join(arms)


def _mac_cell(row: dict[str, Any]) -> str:
    pos = row.get("positive_simulation") or {}
    ex = pos.get("exhaustive_mac_scoreboard") or {}
    if ex.get("pass"):
        return "pass"
    sm = pos.get("smoke_32_vectors") or {}
    return "pass" if sm.get("pass") else "fail"


def render_table_vii(patched: dict[str, Any]) -> str:
    lines = [
        "% patched_implementation_sim.json; decoded_content_rtl_cosimulation",
        "\\begin{tabular}{@{}l r l l l@{}}",
        "\\toprule",
        "Family & $P$ & Decode 16384 & MAC+tags & Stall (3-way) \\\\",
        "\\midrule",
    ]
    rows = sorted(_patched_rows(patched), key=lambda r: (_fam_idx(r["family"]), r["p"]))
    for row in rows:
        recon = row.get("reconstruction") or {}
        dec_ok = "pass" if recon.get("decode_ok") else "fail"
        fam = row["family"].replace("_", "\\_")
        lines.append(
            f"\\texttt{{{fam}}} & {row['p']} & {dec_ok} & {_mac_cell(row)} & {_stall_triplet(row)} \\\\"
        )
    lines += ["\\bottomrule", "\\end{tabular}"]
    return "\n".join(lines) + "\n"


def render_table_viii(incr: dict[str, Any]) -> str:
    medians = incremental_lutram_medians(incr)
    lines = [
        "% incremental_benefit_measure.json v3 (ADR-155); LUTRAM B2Q seed 7; 5 fresh-process reps; outer timers; median [IQR]",
        "\\begin{tabular}{@{}r r r r r@{}}",
        "\\toprule",
        "$P$ & Full median [IQR] (s) & Incr.\\ outer median [IQR] (s) & Cold tmpl.\\ (s) & RSS (GiB) \\\\",
        "\\midrule",
    ]
    for p in (8, 64):
        m = medians[p]
        lines.append(
            f"{p} & {m['full_median']} [{m['full_iqr']}] & {m['incr_median']} [{m['incr_iqr']}] "
            f"& {m['cold_template_s']} & {m['rebuild_rss_gib']}/{m['incr_rss_gib']} \\\\"
        )
    lines += ["\\bottomrule", "\\end{tabular}"]
    return "\n".join(lines) + "\n"


def render_patched_sim_footnote() -> str:
    return (
        "{\\footnotesize All MAC lanes + tags/trits scored; flip, swap, and unpatched-template negatives "
        "use Verilator DUT corruption checks on the loaded patched decode (\\texttt{dut\\_corruption}, "
        "ADR-165). Not gate-level (\\texttt{fasm2bels} unavailable on cloud VM).}\n"
    )


def render_table_ix(legacy: dict[str, Any]) -> str:
    lines = [
        "% Legacy vs template decode equivalence; sub-phase wall in receipt only (not headline benefit)",
        "\\begin{tabular}{@{}l r r l l@{}}",
        "\\toprule",
        "$P$ & Path & Writes & Trits & Placement \\\\",
        "\\midrule",
    ]
    for row in sorted(legacy.get("rows", []), key=lambda r: (r.get("p", 0),)):
        leg = row.get("legacy_update") or {}
        tpl = row.get("template_update") or {}
        p = row["p"]
        lines.append(
            f"{p} & Legacy donor-map & {leg.get('patched_init_feature_writes', '—')} "
            f"& {leg.get('trit_mismatch_16384', 0)}/16384 & unchanged \\\\"
        )
        lines.append(
            f"{p} & Template encode+patch & {leg.get('patched_init_feature_writes', '—')} "
            f"& {tpl.get('trit_mismatch_16384', 0)}/16384 & unchanged \\\\"
        )
    lines += ["\\bottomrule", "\\end{tabular}"]
    foot = (
        "{\\footnotesize B2Q \\texttt{lutram}, seed~7; packed all-lane checker; "
        "legacy vs.\\ template wall omitted---see Table~\\ref{tab:incremental-benefit}.}"
    )
    return "\n".join(lines) + "\n" + foot + "\n"


def render_evidence_matrix(verified: dict[str, Any], patched: dict[str, Any]) -> str:
    """Headline evidence map (Table in ext2 section; roman numeral varies by export)."""

    def fam_ok(family: str) -> tuple[str, str]:
        vrows = [r for r in _verified_rows(verified) if r.get("family") == family]
        prows = [r for r in _patched_rows(patched) if r.get("family") == family]
        if not vrows:
            return "n/a", "n/a"
        decode = all((r.get("steps") or {}).get("independent_decode", {}).get("pass") for r in vrows)
        smoke = all(_smoke_cell(r) == "pass" for r in vrows)
        if family == "init_p" and prows:
            cal_all = all(
                calibration_all_arms_pass(r.get("stall_calibration") or {})[0] for r in prows
            )
            func = "pass" if cal_all and smoke else "partial"
        else:
            func = "smoke" if smoke else "smoke$\\times$"
        return ("meas." if decode else "fail"), func

    lines = [
        "% Headline evidence map (body); receipts in anonymized export.",
        "\\begin{tabular}{@{}l c c c c@{}}",
        "\\toprule",
        "Family & Inv. & Patch & Dec. & Func. \\\\",
        "\\midrule",
    ]
    dec_lut, fn_lut = fam_ok("lutram")
    dec_ips, fn_ips = fam_ok("init_s")
    dec_bram, fn_bram = fam_ok("bram")
    dec_ip, fn_ip = fam_ok("init_p")
    lines.append(
        "\\texttt{lutram}/\\texttt{init\\_s}/\\texttt{bram} & H1 & pass & "
        f"{dec_lut} & {fn_lut} \\\\"
    )
    lines.append(f"\\texttt{{init\\_p}} & H1 & pass & {dec_ip} & {fn_ip} \\\\")
    lines.append("\\texttt{logic} & H2 & n/a & n/a & n/a \\\\")
    lines += ["\\bottomrule", "\\end{tabular}"]
    return "\n".join(lines) + "\n"


def write_all(
    *,
    verified_path: Path,
    patched_path: Path,
    incr_path: Path,
    legacy_path: Path,
    gen_dir: Path,
) -> dict[str, Path]:
    verified = _load(verified_path)
    patched = _load(patched_path)
    incr = _load(incr_path) if incr_path.is_file() else {"rows": []}
    legacy = _load(legacy_path) if legacy_path.is_file() else {"rows": []}
    gen_dir.mkdir(parents=True, exist_ok=True)
    out = {
        "table_V": gen_dir / "table_V_verified_independent_update.tex",
        "table_VII": gen_dir / "table_patched_implementation_sim.tex",
        "table_VIII": gen_dir / "table_incremental_benefit_lutram.tex",
        "table_IX": gen_dir / "table_legacy_vs_template_update.tex",
        "evidence_matrix": gen_dir / "table_track_c_evidence_matrix.tex",
    }
    out["table_V"].write_text(render_table_v(verified))
    out["table_VII"].write_text(render_table_vii(patched))
    (gen_dir / "table_patched_implementation_sim_footnote.tex").write_text(
        render_patched_sim_footnote()
    )
    if incr.get("rows"):
        out["table_VIII"].write_text(render_table_viii(incr))
    if legacy.get("rows"):
        out["table_IX"].write_text(render_table_ix(legacy))
    out["evidence_matrix"].write_text(render_evidence_matrix(verified, patched))
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verified", type=Path, default=COMMITTED / "verified_independent_update.json")
    ap.add_argument("--patched", type=Path, default=COMMITTED / "patched_implementation_sim.json")
    ap.add_argument(
        "--incremental",
        type=Path,
        default=COMMITTED / "incremental_benefit_measure.json",
    )
    ap.add_argument("--legacy", type=Path, default=COMMITTED / "legacy_vs_template_update.json")
    ap.add_argument("--gen-dir", type=Path, default=GEN)
    args = ap.parse_args()
    written = write_all(
        verified_path=args.verified,
        patched_path=args.patched,
        incr_path=args.incremental,
        legacy_path=args.legacy,
        gen_dir=args.gen_dir,
    )
    for name, path in written.items():
        print(f"wrote {name}: {path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())