#!/usr/bin/env python3
"""S0 planned matrix and partition vocabulary (§7.1, §7.4) — configuration generation only."""

from __future__ import annotations

import json
from dataclasses import asdict, dataclass
from typing import Any, Iterator

from eval.receipts import PARTITIONS

WIDTHS_PILOT = (1, 8, 32, 64, 128)
WIDTHS_PRIMARY = (1, 2, 4, 8, 16, 32, 64, 128)
WIDTHS_CALIBRATION = (1, 8, 32, 64, 128)
WIDTHS_HOLDOUT = (2, 4, 16)
IMPLEMENTATION_SEEDS = (1, 2, 3)
STORAGE_O5 = ("init_p", "init_s", "logic", "lutram", "bram")
STORAGE_C6 = STORAGE_O5 + ("free",)
P_SWEEP_LEGACY_STYLES = ("lut", "dist", "bram", "const")

STYLE_TO_MATRIX_FAMILY: dict[str, str] = {
    "lut": "init_p",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic_inferred": "logic",
    "logic": "logic",
    "dist": "lutram",
    "bram": "bram",
    "free": "free",
    "const": "logic",
}


def s0_configuration_id(*, image_id: str, style: str, p: int) -> str:
    iid = image_id.strip().upper()
    fam = STYLE_TO_MATRIX_FAMILY.get(style.strip().lower(), style.strip().lower())
    if iid == "PR16":
        st = style.strip().lower()
        return f"PR16_OP_{st}_P{p}"
    if iid in ("T2", "T16", "T32"):
        return f"{iid}_OP_{fam}_P{p}"
    return f"p_sweep_ooc_P{p}_{style}"


def resolve_partition(*, image_id: str, p: int, explicit: str | None = None) -> str:
    if explicit:
        return explicit
    iid = image_id.strip().upper()
    if iid == "PR16":
        return "holdout_content"
    if iid == "T32":
        return "holdout_size"
    if iid in ("T2", "T16"):
        if p in WIDTHS_HOLDOUT:
            return "holdout_width"
        if p in WIDTHS_CALIBRATION:
            return "calibration"
    return "development"


def matrix_fit_eligible(*, image_id: str, partition: str, p: int) -> bool:
    iid = image_id.strip().upper()
    if partition in ("holdout_size", "holdout_content"):
        return False
    if iid in ("T2", "T16"):
        if partition == "holdout_width" and p in WIDTHS_HOLDOUT:
            return False
        if partition == "calibration" and p in WIDTHS_CALIBRATION:
            return True
    return True


@dataclass(frozen=True)
class MatrixConfiguration:
    study: str
    image_id: str
    read_parallelism_p: int
    storage_family: str
    schedule: str
    partition: str
    clock_cohort: str
    experiment_id: str
    configuration_id: str
    fit_eligible: bool

    def to_dict(self) -> dict[str, Any]:
        return asdict(self)


def _legacy_p_sweep_configurations() -> Iterator[MatrixConfiguration]:
    for p in WIDTHS_PILOT:
        for style in P_SWEEP_LEGACY_STYLES:
            cid = f"p_sweep_ooc_P{p}_{style}"
            yield MatrixConfiguration(
                study="legacy_p_sweep_ooc",
                image_id="M0",
                read_parallelism_p=p,
                storage_family=style,
                schedule="OP",
                partition="historical",
                clock_cohort="OOC_100MHz",
                experiment_id="E01",
                configuration_id=cid,
                fit_eligible=False,
            )


def _pilot_configurations() -> Iterator[MatrixConfiguration]:
    for p in WIDTHS_PILOT:
        for fam in STORAGE_C6:
            cid = f"PILOT7_OP_{fam}_P{p}"
            yield MatrixConfiguration(
                study="engineering_pilot",
                image_id="PILOT7",
                read_parallelism_p=p,
                storage_family=fam,
                schedule="OP",
                partition="development",
                clock_cohort="OOC_100MHz",
                experiment_id="E01",
                configuration_id=cid,
                fit_eligible=False,
            )


def _calibration_configurations() -> Iterator[MatrixConfiguration]:
    for image in ("T2", "T16"):
        for p in WIDTHS_CALIBRATION:
            for fam in STORAGE_O5:
                cid = f"{image}_OP_{fam}_P{p}"
                yield MatrixConfiguration(
                    study="primary_calibration",
                    image_id=image,
                    read_parallelism_p=p,
                    storage_family=fam,
                    schedule="OP",
                    partition="calibration",
                    clock_cohort="OOC_100MHz",
                    experiment_id="E01",
                    configuration_id=cid,
                    fit_eligible=True,
                )


def _holdout_width_configurations() -> Iterator[MatrixConfiguration]:
    for image in ("T2", "T16"):
        for p in WIDTHS_HOLDOUT:
            for fam in STORAGE_O5:
                cid = f"{image}_OP_{fam}_P{p}"
                yield MatrixConfiguration(
                    study="holdout_width",
                    image_id=image,
                    read_parallelism_p=p,
                    storage_family=fam,
                    schedule="OP",
                    partition="holdout_width",
                    clock_cohort="OOC_100MHz",
                    experiment_id="E01",
                    configuration_id=cid,
                    fit_eligible=False,
                )


def planned_matrix(*, include_legacy: bool = True) -> list[dict[str, Any]]:
    configs: list[MatrixConfiguration] = []
    if include_legacy:
        configs.extend(_legacy_p_sweep_configurations())
    configs.extend(_pilot_configurations())
    configs.extend(_calibration_configurations())
    configs.extend(_holdout_width_configurations())
    return [c.to_dict() for c in configs]


def partition_manifest() -> dict[str, Any]:
    from fpga.p_storage.memory import (
        PILOT7_N,
        T16_IMAGE_ID,
        T16_N,
        T32_IMAGE_ID,
        T32_N,
        T2_IMAGE_ID,
        T2_N,
        PRIMARY_WEIGHTS_HEX_SHA256,
        pilot7_digest,
        t16_digest,
        t16_trits,
        t32_digest,
        t32_trits,
        t2_digest,
        t2_trits,
    )

    return {
        "schema_version": "s0-partition-manifest-v1",
        "partitions": list(PARTITIONS),
        "implementation_seeds": list(IMPLEMENTATION_SEEDS),
        "pilot7": {
            "image_id": "PILOT7",
            "n_trits": PILOT7_N,
            "generation_seed": 7,
            "sha256": pilot7_digest(),
        },
        "t2": {
            "image_id": T2_IMAGE_ID,
            "n_trits": T2_N,
            "projection": "b0_k",
            "inputs": 16,
            "outputs": 128,
            "sha256": t2_digest(),
            "zero_fraction": t2_trits().count(0) / T2_N,
        },
        "t16": {
            "image_id": T16_IMAGE_ID,
            "n_trits": T16_N,
            "projection": "b0_q",
            "inputs": 128,
            "outputs": 128,
            "sha256": t16_digest(),
            "zero_fraction": t16_trits().count(0) / T16_N,
        },
        "t32": {
            "image_id": T32_IMAGE_ID,
            "n_trits": T32_N,
            "projection": "b1_gate",
            "inputs": 128,
            "outputs": 256,
            "controller_weights_hex_sha256": PRIMARY_WEIGHTS_HEX_SHA256,
            "sha256": t32_digest(),
            "zero_fraction": t32_trits().count(0) / T32_N,
        },
        "notes": "Projected configuration counts; not executed attempts.",
    }


def main() -> None:
    import argparse

    ap = argparse.ArgumentParser()
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--no-legacy", action="store_true")
    args = ap.parse_args()
    doc = {
        "partition_manifest": partition_manifest(),
        "configurations": planned_matrix(include_legacy=not args.no_legacy),
    }
    print(json.dumps(doc, indent=2))


if __name__ == "__main__":
    main()