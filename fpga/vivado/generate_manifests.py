#!/usr/bin/env python3
"""CLI to write S0 Vivado manifests and workload inventories."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.vivado.s0_manifest import (  # noqa: E402
    iter_e12_native_configs,
    iter_e22_configs,
    iter_e24_configs,
    manifest_bringup_smoke,
    manifest_integrated_nexys,
    manifest_p_storage_ooc,
    write_inventory,
)


def _write_json(path: Path, doc: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc, indent=2) + "\n")


def main() -> None:
    ap = argparse.ArgumentParser(description="S0 Vivado manifest generator")
    sub = ap.add_subparsers(dest="cmd", required=True)

    p_int = sub.add_parser("write-integrated", help="integrated Nexys manifest")
    p_int.add_argument("out")

    p_br = sub.add_parser("write-bringup", help="Nexys bring-up smoke manifest")
    p_br.add_argument("out")

    p_ooc = sub.add_parser("write-ooc", help="P-storage OOC manifest")
    p_ooc.add_argument("--storage", required=True)
    p_ooc.add_argument("--p", type=int, required=True)
    p_ooc.add_argument("--image", default="T16", help="S0 image id (T2, T16, …)")
    p_ooc.add_argument("--partition", default=None, help="override S0 partition (default auto)")
    p_ooc.add_argument("out")

    sub.add_parser("inventory", help="write E12/E22/E24 inventory JSON to stdout")

    p_idx = sub.add_parser("write-e12-index", help="write configuration index (no secrets)")
    p_idx.add_argument("out")

    p_e22 = sub.add_parser("write-e22-index", help="E22 device-transfer index")
    p_e22.add_argument("out")

    p_e24 = sub.add_parser("write-e24-index", help="E24 model-transfer index")
    p_e24.add_argument("out")

    args = ap.parse_args()

    if args.cmd == "write-integrated":
        _write_json(Path(args.out), manifest_integrated_nexys())
    elif args.cmd == "write-bringup":
        _write_json(Path(args.out), manifest_bringup_smoke())
    elif args.cmd == "write-ooc":
        _write_json(
            Path(args.out),
            manifest_p_storage_ooc(
                args.storage,
                args.p,
                image_id=args.image.strip().upper(),
                partition=args.partition,
            ),
        )
    elif args.cmd == "inventory":
        from fpga.vivado import s0_manifest as sm

        inv = {
            "schema_version": "taalas-experiment-v2",
            "inventory_kind": "vivado_e12_e22_e24",
            "evidence_label": "projected",
            "e12": sm.e12_inventory_counts(),
            "e22_count": len(list(sm.iter_e22_configs())),
            "e24_count": len(list(sm.iter_e24_configs())),
            "generated_at_utc": sm._utc_now(),
        }
        print(json.dumps(inv, indent=2))
    elif args.cmd == "write-e12-index":
        rows = [
            {
                "configuration_id": c.configuration_id,
                "bucket": c.bucket,
                "experiment_id": c.experiment_id,
                "image_id": c.image_id,
                "storage_realization": c.storage_realization,
                "p": c.p,
                "partition": c.partition,
                "execution_gated": c.partition in ("holdout_tool", "holdout_device", "holdout_model")
                or c.partition.startswith("holdout"),
            }
            for c in iter_e12_native_configs()
        ]
        _write_json(
            Path(args.out),
            {
                "schema_version": "taalas-experiment-v2",
                "index_kind": "e12_native_configurations",
                "evidence_label": "projected",
                "count": len(rows),
                "configurations": rows,
            },
        )
    elif args.cmd == "write-e22-index":
        rows = list(iter_e22_configs())
        _write_json(
            Path(args.out),
            {
                "schema_version": "taalas-experiment-v2",
                "index_kind": "e22_device_transfer",
                "evidence_label": "projected",
                "count": len(rows),
                "configurations": rows,
            },
        )
    elif args.cmd == "write-e24-index":
        rows = list(iter_e24_configs())
        _write_json(
            Path(args.out),
            {
                "schema_version": "taalas-experiment-v2",
                "index_kind": "e24_model_transfer",
                "evidence_label": "projected",
                "count": len(rows),
                "configurations": rows,
            },
        )


if __name__ == "__main__":
    main()