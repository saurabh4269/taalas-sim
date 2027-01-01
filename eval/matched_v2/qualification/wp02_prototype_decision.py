#!/usr/bin/env python3
"""WP02 prototype decision evidence: 30 T16 bound routes + delta vs frozen family receipts."""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor, as_completed
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.runner.cell import STORAGE_FAMILIES  # noqa: E402
from fpga.matched_v2.runner.wp02_pin import (  # noqa: E402
    WP02_ACCEPTANCE_SHA,
    WP02_PROTOTYPE_RTL_SHA,
)

T16_SEEDS = (7, 13, 29)
T16_WIDTHS = (8, 64)

# Frozen 0a5d430 bound receipts (family acceptance PRs @ pinned agent commits).
FROZEN_FAMILY_REFS: dict[str, tuple[int, str]] = {
    "logic": (170, "refs/tmp/pr170"),
    "lutram": (167, "refs/tmp/pr167"),
    "init_s": (171, "refs/tmp/pr171"),
    "bram": (172, "refs/tmp/pr172"),
    "init_p": (173, "refs/tmp/pr173"),
}


def _metrics(doc: dict[str, Any]) -> dict[str, Any]:
    rb = (doc.get("resources") or {}).get("routed_physical_bels") or {}
    res = doc.get("resources") or {}
    fmax = res.get("routed_fmax_mhz")
    return {
        "slice_lutx": rb.get("slice_lutx"),
        "slice_ffx": rb.get("slice_ffx"),
        "ramb36_equiv": rb.get("ramb36_equiv") if rb.get("ramb36_equiv") is not None else res.get("ramb36_equiv"),
        "routed_fmax_mhz": fmax,
        "timing_evidence": res.get("routed_fmax_mhz_label") or doc.get("timing_evidence"),
    }


def _find_frozen_receipt(repo: Path, ref: str, family: str, p: int, seed: int) -> str | None:
    proc = subprocess.run(
        ["git", "ls-tree", "-name-only", "-r", ref],
        cwd=repo,
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        return None
    needle = f"core/{family}/P{p}/s{seed}/T16"
    for line in proc.stdout.splitlines():
        if needle not in line or not line.endswith(".json"):
            continue
        if "receipt_publish" not in line:
            continue
        if "bound" not in line.lower():
            continue
        return line
    return None


def rebuild_baseline_from_receipts(repo: Path, cells_root: Path) -> list[dict[str, Any]]:
    import re

    rx = re.compile(r"T16_OP_(?P<fam>\w+)_P(?P<p>\d+)__seed(?P<seed>\d+)")
    rows: list[dict[str, Any]] = []
    for rp in sorted(cells_root.glob("**/receipt_publish/*.json")):
        cell = next(p.name for p in rp.parents if p.name.startswith("T16_OP_"))
        m = rx.match(cell)
        if not m:
            continue
        fam, p, seed = m["fam"], int(m["p"]), int(m["seed"])
        doc = json.loads(rp.read_text())
        rows.append(
            {
                "key": f"{fam}|P{p}|s{seed}",
                "family": fam,
                "p": p,
                "seed": seed,
                "frozen_pr": FROZEN_FAMILY_REFS[fam][0],
                **_metrics(doc),
            }
        )
    return rows


def harvest_baseline(repo: Path) -> dict[str, Any]:
    rows: list[dict[str, Any]] = []
    for family in STORAGE_FAMILIES:
        pr_n, ref = FROZEN_FAMILY_REFS[family]
        for p in T16_WIDTHS:
            for seed in T16_SEEDS:
                key = f"{family}|P{p}|s{seed}"
                rel = _find_frozen_receipt(repo, ref, family, p, seed)
                if not rel:
                    rows.append(
                        {
                            "key": key,
                            "family": family,
                            "p": p,
                            "seed": seed,
                            "frozen_pr": pr_n,
                            "error": "no bound receipt_publish in PR ref",
                        }
                    )
                    continue
                proc = subprocess.run(
                    ["git", "show", f"{ref}:{rel}"],
                    cwd=repo,
                    capture_output=True,
                    text=True,
                    check=False,
                )
                if proc.returncode != 0:
                    rows.append(
                        {
                            "key": key,
                            "family": family,
                            "p": p,
                            "seed": seed,
                            "frozen_pr": pr_n,
                            "error": "missing frozen receipt",
                            "path": rel,
                        }
                    )
                    continue
                doc = json.loads(proc.stdout)
                m = _metrics(doc)
                rows.append(
                    {
                        "key": key,
                        "family": family,
                        "p": p,
                        "seed": seed,
                        "frozen_pr": pr_n,
                        "path": rel,
                        "wp02_acceptance_sha": doc.get("wp02_acceptance_sha"),
                        **m,
                    }
                )
    return {
        "label": "nextpnr_timed",
        "baseline_rtl": "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea",
        "family_prs": {k: v[0] for k, v in FROZEN_FAMILY_REFS.items()},
        "rows": rows,
    }


def _run_one(
    *,
    repo: str,
    family: str,
    p: int,
    seed: int,
    out_root: str,
    prototype: bool,
) -> dict[str, Any]:
    attempt = (
        f"proto_{family}_P{p}_s{seed}" if prototype else f"frozen_{family}_P{p}_s{seed}"
    )
    cmd = [
        sys.executable,
        "-m",
        "fpga.matched_v2.runner.cli",
        "run-single",
        "--source-sha",
        WP02_PROTOTYPE_RTL_SHA if prototype else WP02_ACCEPTANCE_SHA,
        "--image",
        "T16",
        "--family",
        family,
        "--p",
        str(p),
        "--seed",
        str(seed),
        "--attempt-id",
        attempt,
        "--out-root",
        out_root,
    ]
    if prototype:
        cmd.append("--prototype-rtl")
    proc = subprocess.run(cmd, cwd=repo, capture_output=True, text=True, check=False)
    cell_id = f"T16::OP_{family}_P{p}__seed{seed}"
    attempt_dir = Path(repo) / out_root / cell_id.replace("::", "__") / attempt
    receipt = None
    if proc.stdout.strip():
        try:
            outer = json.loads(proc.stdout)
            rp = outer.get("receipt_path")
            if rp:
                receipt = Path(rp)
        except json.JSONDecodeError:
            for line in proc.stdout.splitlines():
                if line.strip().endswith(".json"):
                    receipt = Path(line.strip())
    if receipt is None and attempt_dir.is_dir():
        pubs = sorted(attempt_dir.glob("receipt_publish/*.json"))
        if pubs:
            receipt = pubs[-1]
    doc = {}
    if receipt and receipt.is_file():
        doc = json.loads(receipt.read_text())
    from eval.matched_v2.prospective import source_closure as sc  # noqa: E402

    if doc and prototype:
        val_issues = sc.validate_bound_core_receipt(
            doc,
            acceptance_sha=WP02_PROTOTYPE_RTL_SHA,
            matched_weight_unit_sha256=sc.PROTOTYPE_MATCHED_WEIGHT_UNIT_SHA256,
        )
    elif doc:
        val_issues = sc.validate_bound_core_receipt(doc)
    else:
        val_issues = ["no receipt"]
    return {
        "family": family,
        "p": p,
        "seed": seed,
        "exit_code": proc.returncode,
        "attempt_dir": str(attempt_dir),
        "receipt": str(receipt) if receipt else None,
        "validate_issues": val_issues,
        **_metrics(doc),
    }


def _campaign(repo: Path, out_root: Path, jobs: int, *, prototype: bool) -> dict[str, Any]:
    tasks = [
        (family, p, seed)
        for family in STORAGE_FAMILIES
        for p in T16_WIDTHS
        for seed in T16_SEEDS
    ]
    rows: list[dict[str, Any]] = []
    with ProcessPoolExecutor(max_workers=jobs) as pool:
        futs = {
            pool.submit(
                _run_one,
                repo=str(repo),
                family=f,
                p=p,
                seed=s,
                out_root=str(out_root.relative_to(repo)),
                prototype=prototype,
            ): (f, p, s)
            for f, p, s in tasks
        }
        for fut in as_completed(futs):
            rows.append(fut.result())
    rows.sort(key=lambda r: (r["family"], r["p"], r["seed"]))
    label_sha = WP02_PROTOTYPE_RTL_SHA if prototype else WP02_ACCEPTANCE_SHA
    return {
        "label": "measured_eda",
        "timing_label": "nextpnr_timed",
        "rtl_sha": label_sha,
        "prototype": prototype,
        "out_root": str(out_root.relative_to(repo)),
        "rows": rows,
    }


def run_prototype_campaign(repo: Path, out_root: Path, jobs: int) -> dict[str, Any]:
    return _campaign(repo, out_root, jobs, prototype=True)


def run_frozen_baseline_campaign(repo: Path, out_root: Path, jobs: int) -> dict[str, Any]:
    return _campaign(repo, out_root, jobs, prototype=False)


def build_delta_table(baseline: dict[str, Any], proto: dict[str, Any]) -> dict[str, Any]:
    base_map = {
        (r["family"], r["p"], r["seed"]): r for r in baseline["rows"] if "slice_lutx" in r
    }
    deltas: list[dict[str, Any]] = []
    for row in proto["rows"]:
        key = (row["family"], row["p"], row["seed"])
        b = base_map.get(key)
        if not b:
            continue
        def d(a: Any, c: Any) -> Any:
            if isinstance(a, (int, float)) and isinstance(c, (int, float)):
                return round(c - a, 4) if isinstance(c, float) or isinstance(a, float) else c - a
            return None

        deltas.append(
            {
                "family": row["family"],
                "p": row["p"],
                "seed": row["seed"],
                "frozen_pr": b.get("frozen_pr"),
                "lutx_baseline": b.get("slice_lutx"),
                "lutx_prototype": row.get("slice_lutx"),
                "delta_lutx": d(b.get("slice_lutx"), row.get("slice_lutx")),
                "ffx_baseline": b.get("slice_ffx"),
                "ffx_prototype": row.get("slice_ffx"),
                "delta_ffx": d(b.get("slice_ffx"), row.get("slice_ffx")),
                "ramb_baseline": b.get("ramb36_equiv"),
                "ramb_prototype": row.get("ramb36_equiv"),
                "delta_ramb36_equiv": d(b.get("ramb36_equiv"), row.get("ramb36_equiv")),
                "fmax_baseline_mhz": b.get("routed_fmax_mhz"),
                "fmax_prototype_mhz": row.get("routed_fmax_mhz"),
                "delta_fmax_mhz": d(b.get("routed_fmax_mhz"), row.get("routed_fmax_mhz")),
                "validate_issues": row.get("validate_issues"),
                "run_exit": row.get("exit_code"),
            }
        )
    return {
        "label": "measured_eda / nextpnr_timed",
        "baseline_rtl": baseline.get("baseline_rtl"),
        "prototype_rtl_sha": proto.get("rtl_sha") or proto.get("prototype_rtl_sha"),
        "rows": deltas,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--fetch-refs", action="store_true")
    ap.add_argument("--harvest-only", action="store_true")
    ap.add_argument("--run-prototype", action="store_true")
    ap.add_argument("--run-baseline-frozen", action="store_true")
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument(
        "--out-dir",
        default="results/matched_v2/prototype_decision",
    )
    args = ap.parse_args()
    out_dir = ROOT / args.out_dir
    out_dir.mkdir(parents=True, exist_ok=True)

    if args.fetch_refs:
        for pr, _ in FROZEN_FAMILY_REFS.values():
            subprocess.run(
                ["git", "fetch", "origin", f"pull/{pr}/head:refs/tmp/pr{pr}"],
                cwd=ROOT,
                check=True,
            )

    baseline_path = out_dir / "frozen_baseline_t16_core.json"
    baseline_run_path = out_dir / "frozen_runner_baseline_t16_core.json"
    if args.fetch_refs:
        harvest = harvest_baseline(ROOT)
        harvest_path = out_dir / "frozen_pr_harvest_baseline.json"
        harvest_path.write_text(json.dumps(harvest, indent=2) + "\n")
    cells_base = out_dir / "baseline_cells"
    reb = rebuild_baseline_from_receipts(ROOT, cells_base) if cells_base.is_dir() else []
    if reb:
        baseline = {
            "label": "measured_eda / nextpnr_timed",
            "baseline_rtl": WP02_ACCEPTANCE_SHA,
            "rows": reb,
        }
        baseline_path.write_text(json.dumps(baseline, indent=2) + "\n")
    elif baseline_path.is_file():
        baseline = json.loads(baseline_path.read_text())
    else:
        baseline = harvest_baseline(ROOT)
        baseline_path.write_text(json.dumps(baseline, indent=2) + "\n")

    if args.harvest_only:
        print(json.dumps({"wrote": str(baseline_path)}, indent=2))
        return 0

    if args.run_baseline_frozen:
        base_run = run_frozen_baseline_campaign(ROOT, out_dir / "baseline_cells", args.jobs)
        baseline_run_path.write_text(json.dumps(base_run, indent=2) + "\n")
        reb_post = rebuild_baseline_from_receipts(ROOT, cells_base)
        if reb_post:
            baseline = {
                "label": "measured_eda / nextpnr_timed",
                "baseline_rtl": WP02_ACCEPTANCE_SHA,
                "rows": reb_post,
            }
            baseline_path.write_text(json.dumps(baseline, indent=2) + "\n")

    proto_path = out_dir / "prototype_bound_t16_core.json"
    if args.run_prototype:
        proto = run_prototype_campaign(ROOT, out_dir / "bound_cells", args.jobs)
        proto_path.write_text(json.dumps(proto, indent=2) + "\n")
    elif proto_path.is_file():
        proto = json.loads(proto_path.read_text())
    else:
        print("missing prototype results; pass --run-prototype", file=sys.stderr)
        return 2

    delta = build_delta_table(baseline, proto)
    delta_path = out_dir / "prototype_vs_frozen_delta.json"
    delta_path.write_text(json.dumps(delta, indent=2) + "\n")
    print(json.dumps({"baseline": str(baseline_path), "prototype": str(proto_path), "delta": str(delta_path)}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())