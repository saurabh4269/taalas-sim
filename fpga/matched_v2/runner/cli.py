#!/usr/bin/env python3
"""CLI: manifest generation, ledger, single-cell dispatch."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.receipt_check.validate_attempt import compare_input_fingerprints
from eval.matched_v2.receipt_check.validate_historical import ingest_historical_receipt
from fpga.matched_v2.runner.cell import MATRIX_SEEDS, CellSpec
from fpga.matched_v2.runner.ledger import Ledger
from fpga.matched_v2.runner.cell import CLOSURE_LEGACY, CLOSURE_MATCHED_V2, PLACEMENT_SEEDS_WP08
from fpga.matched_v2.runner.matrix import build_core_matrix, build_matrix, parse_seed_list, write_dispatch_manifest
from fpga.matched_v2.runner.run_cell import run_cell

DEFAULT_MANIFEST = ROOT / "results/matched_v2/runner_tests/dispatch_manifest.json"
DEFAULT_LEDGER = ROOT / "results/matched_v2/runner_tests/campaign_ledger.json"
DEFAULT_OUT = ROOT / "results/matched_v2/runner_tests/attempts"


def cmd_manifest(args: argparse.Namespace) -> None:
    seeds = MATRIX_SEEDS if not args.seeds else parse_seed_list(args.seeds)
    if args.seeds_wp08:
        seeds = PLACEMENT_SEEDS_WP08
    cells = build_matrix(seeds=seeds)
    if args.cells_json:
        cells = [CellSpec.from_dict(r) for r in json.loads(Path(args.cells_json).read_text())]
    sec = args.seconds_per_cell
    doc = write_dispatch_manifest(
        Path(args.out),
        cells=cells,
        seconds_per_cell=sec,
        vm_counts=tuple(args.vm_counts),
    )
    print(json.dumps({"wrote": str(args.out), "cell_count": doc["cell_count"]}, indent=2))


def cmd_ledger_init(args: argparse.Namespace) -> None:
    ledger = Ledger(Path(args.ledger))
    ledger.seed_planned(build_core_matrix())
    print(json.dumps(ledger.summary(), indent=2))


def cmd_run_dev_fixture(args: argparse.Namespace) -> None:
    """Acceptance: two independent directories, same scientific inputs."""
    cell = CellSpec.dev_fixture(closure=CLOSURE_LEGACY)
    sha = args.source_sha
    out = Path(args.out_root)
    ledger_path = Path(args.ledger) if args.ledger else None
    if ledger_path and args.init_ledger:
        Ledger(ledger_path).seed_planned([cell])

    ev_a = run_cell(
        repo_root=ROOT,
        cell=cell,
        output_root=out / "run_a",
        source_sha=sha,
        attempt_id="dev_fixture_run_a",
        ledger_path=ledger_path,
        skip_eda=args.skip_eda,
    )
    ev_b = run_cell(
        repo_root=ROOT,
        cell=cell,
        output_root=out / "run_b",
        source_sha=sha,
        attempt_id="dev_fixture_run_b",
        ledger_path=ledger_path,
        skip_eda=args.skip_eda,
    )
    dir_a = Path(ev_a["paths"]["attempt_dir"])
    dir_b = Path(ev_b["paths"]["attempt_dir"])
    repro = compare_input_fingerprints(dir_a, dir_b, cell)
    report = {
        "acceptance": "dev_fixture_two_directories",
        "reproducibility_checks": repro,
        "run_a_status": ev_a.get("terminal_status"),
        "run_b_status": ev_b.get("terminal_status"),
    }
    report_path = out / "dev_fixture_report.json"
    report_path.parent.mkdir(parents=True, exist_ok=True)
    report_path.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))


def cmd_run_single(args: argparse.Namespace) -> None:
    closure = CLOSURE_LEGACY if args.legacy else CLOSURE_MATCHED_V2
    cell = CellSpec(
        image_id=args.image,
        family=args.family,
        p=args.p,
        implementation_seed=args.seed,
        series=args.series,
        closure=closure,
        candidate_label=args.candidate_label,
        scheduled_codes_file=args.scheduled_codes_file,
        intervention_variant=args.intervention_variant,
    )
    ev = run_cell(
        repo_root=ROOT,
        cell=cell,
        output_root=Path(args.out_root),
        source_sha=args.source_sha,
        attempt_id=args.attempt_id,
        ledger_path=Path(args.ledger) if args.ledger else None,
        skip_eda=args.skip_eda,
    )
    print(json.dumps(ev, indent=2))


def cmd_historical(args: argparse.Namespace) -> None:
    out = Path(args.out_root)
    summaries = []
    for receipt in args.receipts:
        rp = Path(receipt)
        sub = out / rp.stem
        summaries.append(ingest_historical_receipt(rp, out_dir=sub))
    ledger_path = Path(args.ledger) if args.ledger else None
    if ledger_path:
        ledger = Ledger(ledger_path)
        for ev in summaries:
            cell = CellSpec.from_dict(ev["scientific_inputs"])
            from fpga.matched_v2.runner.ledger import LedgerState

            state = LedgerState.QUALIFIED if ev["terminal_status"] == "qualified" else LedgerState.FAILED
            if ev["terminal_status"] == "invalid":
                state = LedgerState.INVALID
            ledger.record(
                cell,
                state=state,
                attempt_id=str(ev["attempt_id"]),
                evidence_path=Path(ev.get("receipt_path", "")),
            )
    print(json.dumps({"ingested": len(summaries)}, indent=2))


def cmd_print_command(args: argparse.Namespace) -> None:
    cell = CellSpec.dev_fixture() if args.dev_fixture else CellSpec(
        image_id=args.image,
        family=args.family,
        p=args.p,
        implementation_seed=args.seed,
    )
    cmd = (
        f"python3 -m fpga.matched_v2.runner.cli run-single "
        f"--source-sha {args.source_sha} --image {cell.image_id} --family {cell.family} "
        f"--p {cell.p} --seed {cell.implementation_seed} --out-root {args.out_root}"
    )
    if args.dev_fixture:
        cmd = (
            f"python3 -m fpga.matched_v2.runner.cli run-dev-fixture "
            f"--source-sha {args.source_sha} --out-root {args.out_root}"
        )
    print(cmd)


def main() -> None:
    ap = argparse.ArgumentParser(prog="matched_v2.runner")
    sub = ap.add_subparsers(dest="cmd", required=True)

    m = sub.add_parser("write-manifest")
    m.add_argument("--out", default=str(DEFAULT_MANIFEST))
    m.add_argument("--cells-json", default=None)
    m.add_argument(
        "--seeds",
        default=None,
        help="Comma-separated implementation seeds (default 7,13,29)",
    )
    m.add_argument(
        "--seeds-wp08",
        action="store_true",
        help=f"Use WP08 ten-seed set {PLACEMENT_SEEDS_WP08}",
    )
    m.add_argument("--seconds-per-cell", type=float, default=43.0)
    m.add_argument("--vm-counts", nargs="+", type=int, default=[1, 5, 10, 15])
    m.set_defaults(func=cmd_manifest)

    li = sub.add_parser("ledger-init")
    li.add_argument("--ledger", default=str(DEFAULT_LEDGER))
    li.set_defaults(func=cmd_ledger_init)

    rd = sub.add_parser("run-dev-fixture")
    rd.add_argument("--source-sha", required=True)
    rd.add_argument("--out-root", default=str(DEFAULT_OUT / "dev_fixture"))
    rd.add_argument("--ledger", default=str(DEFAULT_LEDGER))
    rd.add_argument("--init-ledger", action="store_true")
    rd.add_argument("--skip-eda", action="store_true")
    rd.set_defaults(func=cmd_run_dev_fixture)

    rs = sub.add_parser("run-single")
    rs.add_argument("--source-sha", required=True)
    rs.add_argument("--image", required=True)
    rs.add_argument("--family", required=True)
    rs.add_argument("--p", type=int, required=True)
    rs.add_argument("--seed", type=int, required=True)
    rs.add_argument("--out-root", default=str(DEFAULT_OUT))
    rs.add_argument("--attempt-id", default=None)
    rs.add_argument("--ledger", default=None)
    rs.add_argument("--skip-eda", action="store_true")
    rs.add_argument("--legacy", action="store_true")
    rs.add_argument("--candidate-label", default=None)
    rs.add_argument(
        "--series",
        default="matched_v2_core",
        help="matched_v2_core | matched_v2_replication | matched_v2_intervention",
    )
    rs.add_argument("--scheduled-codes-file", type=Path, default=None)
    rs.add_argument("--intervention-variant", default=None)
    rs.set_defaults(func=cmd_run_single)

    rh = sub.add_parser("ingest-historical")
    rh.add_argument("receipts", nargs="+")
    rh.add_argument("--out-root", default=str(DEFAULT_OUT / "historical"))
    rh.add_argument("--ledger", default=None)
    rh.set_defaults(func=cmd_historical)

    pc = sub.add_parser("print-exact-command")
    pc.add_argument("--source-sha", required=True)
    pc.add_argument("--out-root", default=str(DEFAULT_OUT))
    pc.add_argument("--dev-fixture", action="store_true")
    pc.add_argument("--image", default="T16")
    pc.add_argument("--family", default="bram")
    pc.add_argument("--p", type=int, default=8)
    pc.add_argument("--seed", type=int, default=7)
    pc.set_defaults(func=cmd_print_command)

    args = ap.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()