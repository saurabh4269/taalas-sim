#!/usr/bin/env python3
"""S0 Vivado workload manifests (E12, E22, E24) and inventory generation."""

from __future__ import annotations

import hashlib
import json
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Iterable

from fpga.vivado.s0_filesets import (
    PRIMARY_PART,
    SECONDARY_PART_E22,
    STORAGE_TO_EMIT_STYLE,
    bringup_sources,
    integrated_nexys_sources,
    p_storage_ooc_sources,
    validate_fileset,
)

ROOT = Path(__file__).resolve().parents[2]
SCHEMA = "taalas-experiment-v2"
MANIFEST_KIND = "vivado_implementation"

VIVADO_STRATEGIES = (
    "vivado_default",
    "vivado_explore_place",
    "vivado_explore_place_route",
)

# E12 native configuration buckets (projected counts per S0 §6.12).
E12_BUCKETS: dict[str, int] = {
    "e01_aligned_o5": 120,
    "e01_shared_free": 8,
    "e05a_larger_depth_o5": 30,
    "e03_unaligned_o5": 15,
    "integrated_o4": 8,
    "integrated_candidate": 1,
}

E12_NON_SMOKE_CONFIGS = sum(E12_BUCKETS.values())
E12_SMOKE_CONFIGS = 3
E12_COMMON_NETLIST = 20
E12_PRIMARY_ATTEMPTS = E12_NON_SMOKE_CONFIGS * len(VIVADO_STRATEGIES) + E12_SMOKE_CONFIGS + E12_COMMON_NETLIST

E22_ATTEMPTS = 48
E24_ATTEMPTS = 144

IMAGES_E01 = ("T2", "T16", "T32")
WIDTHS_E01 = (1, 2, 4, 8, 16, 32, 64, 128)
STORAGE_O5 = ("INIT-P", "INIT-S", "LOGIC", "LUTRAM", "BRAM")

HOLDOUT_PARTITIONS = frozenset(
    {
        "holdout_width",
        "holdout_depth",
        "holdout_large_depth",
        "holdout_image",
        "holdout_schedule",
        "holdout_pressure",
        "holdout_system",
        "holdout_tool",
        "holdout_device",
        "holdout_model",
    }
)


def _utc_now() -> str:
    return datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")


def canonical_json(obj: Any) -> str:
    return json.dumps(obj, sort_keys=True, separators=(",", ":"))


def configuration_sha256(payload: dict[str, Any]) -> str:
    return hashlib.sha256(canonical_json(payload).encode()).hexdigest()


def _base_manifest(**overrides: Any) -> dict[str, Any]:
    doc = {
        "schema_version": SCHEMA,
        "manifest_kind": MANIFEST_KIND,
        "tool": "vivado",
        "evidence_label": "unverified",
        "measurement_kind": None,
        "partition": "development",
        "fit_eligible": False,
        "clock_cohort": "100mhz_ooc",
        "clock_period_ns": 10.0,
        "strategy_id": "vivado_default",
        "stages_required": [
            "synth",
            "impl",
            "open_implemented_design",
            "reports",
        ],
        "bitstream_allowed": False,
        "parent_hashes": {},
        "forbidden_sources": ["fpga/rtl/weight_rom_mem.sv"],
        "created_at_utc": _utc_now(),
    }
    doc.update(overrides)
    return doc


def manifest_integrated_nexys(*, partition: str = "development") -> dict[str, Any]:
    fs = integrated_nexys_sources()
    validate_fileset(fs)
    body = {
        **fs,
        "configuration_id": "integrated_nexys_video_init_lut",
        "experiment_id": "E12",
        "image_id": "integrated_full_p1",
        "storage_realization": "INIT-P",
        "schedule": "integrated",
        "partition": partition,
    }
    digest = configuration_sha256({k: body[k] for k in sorted(body) if k != "configuration_sha256"})
    return _base_manifest(
        **body,
        configuration_sha256=digest,
        workload_class="integrated",
    )


def manifest_bringup_smoke() -> dict[str, Any]:
    fs = bringup_sources()
    validate_fileset(fs)
    body = {**fs, "configuration_id": "smoke_nexys_bringup", "experiment_id": "E12", "image_id": "smoke_bringup"}
    digest = configuration_sha256(body)
    return _base_manifest(
        **body,
        configuration_sha256=digest,
        workload_class="smoke",
        clock_cohort="smoke_100mhz",
    )


def manifest_p_storage_ooc(
    storage: str,
    p: int,
    *,
    experiment_id: str = "E01",
    image_id: str = "T16",
    partition: str = "development",
    part: str = PRIMARY_PART,
) -> dict[str, Any]:
    style = STORAGE_TO_EMIT_STYLE.get(storage)
    if style is None or style == "free":
        raise ValueError(f"storage {storage!r} has no OOC emit mapping")
    fs = p_storage_ooc_sources(style, p, part=part)
    validate_fileset(fs)
    body = {
        **fs,
        "configuration_id": f"ooc_{image_id.lower()}_{storage.lower().replace('-', '')}_p{p}",
        "experiment_id": experiment_id,
        "image_id": image_id,
        "storage_realization": storage,
        "read_parallelism_p": p,
        "schedule": "OOC",
        "partition": partition,
    }
    if storage == "LOGIC":
        body["emit_style"] = "const"
    elif storage == "INIT-P":
        body["emit_style"] = "lut"
    digest = configuration_sha256(body)
    return _base_manifest(
        **body,
        configuration_sha256=digest,
        workload_class="ooc_storage",
    )


@dataclass(frozen=True)
class E12Config:
    bucket: str
    configuration_id: str
    experiment_id: str
    image_id: str
    storage_realization: str | None
    p: int | None
    partition: str


def iter_e12_native_configs() -> Iterable[E12Config]:
    """Non-smoke E12 configurations (182 projected)."""
    for image in IMAGES_E01:
        for p in WIDTHS_E01:
            for storage in STORAGE_O5:
                yield E12Config(
                    bucket="e01_aligned_o5",
                    configuration_id=f"e01_{image.lower()}_p{p}_{storage.lower().replace('-', '')}",
                    experiment_id="E01",
                    image_id=image,
                    storage_realization=storage,
                    p=p,
                    partition="calibration" if image in ("T2", "T16") and p in (1, 8, 32, 64, 128) else "holdout_depth",
                )
    for p in WIDTHS_E01:
        yield E12Config(
            bucket="e01_shared_free",
            configuration_id=f"e01_free_p{p}",
            experiment_id="E01",
            image_id="FREE",
            storage_realization="FREE",
            p=p,
            partition="calibration" if p in (1, 8, 32, 64, 128) else "holdout_width",
        )
    for image, widths in (("T131", (1, 32, 128)), ("T164", (1, 32, 128))):
        for p in widths:
            for storage in STORAGE_O5:
                yield E12Config(
                    bucket="e05a_larger_depth_o5",
                    configuration_id=f"e05a_{image.lower()}_p{p}_{storage.lower().replace('-', '')}",
                    experiment_id="E05",
                    image_id=image,
                    storage_realization=storage,
                    p=p,
                    partition="holdout_large_depth",
                )
    for p in (8, 32, 128):
        for storage in STORAGE_O5:
            yield E12Config(
                bucket="e03_unaligned_o5",
                configuration_id=f"e03_t16_unaligned_p{p}_{storage.lower().replace('-', '')}",
                experiment_id="E03",
                image_id="T16",
                storage_realization=storage,
                p=p,
                partition="holdout_schedule",
            )
    for spec in (
        ("integrated_p1_init_p", "INIT-P", 1),
        ("integrated_p1_bram", "BRAM", 1),
        ("integrated_p8_init_p", "INIT-P", 8),
        ("integrated_p8_bram", "BRAM", 8),
        ("integrated_p16_init_p", "INIT-P", 16),
        ("integrated_p16_bram", "BRAM", 16),
        ("integrated_pstar_init_p", "INIT-P", 32),
        ("integrated_pstar_bram", "BRAM", 32),
    ):
        cid, storage, p = spec
        yield E12Config(
            bucket="integrated_o4",
            configuration_id=cid,
            experiment_id="E12",
            image_id="integrated",
            storage_realization=storage,
            p=p,
            partition="holdout_system",
        )
    yield E12Config(
        bucket="integrated_candidate",
        configuration_id="integrated_selected_candidate",
        experiment_id="E12",
        image_id="integrated",
        storage_realization="INIT-P",
        p=32,
        partition="holdout_system",
    )


def e12_inventory_counts() -> dict[str, int]:
    by_bucket: dict[str, int] = {k: 0 for k in E12_BUCKETS}
    for cfg in iter_e12_native_configs():
        by_bucket[cfg.bucket] += 1
    return {
        **by_bucket,
        "non_smoke_total": sum(by_bucket.values()),
        "strategies": len(VIVADO_STRATEGIES),
        "primary_external_attempts_projected": E12_PRIMARY_ATTEMPTS,
        "smoke_configs": E12_SMOKE_CONFIGS,
        "common_mapped_netlist": E12_COMMON_NETLIST,
        "e22_attempts_projected": E22_ATTEMPTS,
        "e24_attempts_projected": E24_ATTEMPTS,
    }


def iter_e22_configs() -> Iterable[dict[str, str]]:
    storage_o4 = ("INIT-P", "LOGIC", "LUTRAM", "BRAM")
    for image in ("T2", "T16", "T32"):
        for p in (1, 8, 32, 128):
            for storage in storage_o4:
                yield {
                    "experiment_id": "E22",
                    "image_id": image,
                    "p": str(p),
                    "storage_realization": storage,
                    "part": SECONDARY_PART_E22,
                    "partition": "holdout_device",
                }


def iter_e24_configs() -> Iterable[dict[str, str]]:
    storage_o4 = ("INIT-P", "LOGIC", "LUTRAM", "BRAM")
    projections = ("layer0_q", "layer3_down")
    for dim in (64, 128, 192):
        for seed in (42, 43, 44):
            for p in (8, 32):
                for proj in projections:
                    for storage in storage_o4:
                        yield {
                            "experiment_id": "E24",
                            "model_dim": str(dim),
                            "training_seed": str(seed),
                            "p": str(p),
                            "projection": proj,
                            "storage_realization": storage,
                            "partition": "holdout_model",
                        }


def seal_allows_execution(manifest: dict[str, Any], *, open_flow_sealed: bool, tool_transfer_sealed: bool) -> bool:
    part = manifest.get("partition", "development")
    if part in ("development", "calibration") and part != "holdout_tool":
        if part == "calibration":
            return True
        return True
    if part in HOLDOUT_PARTITIONS:
        if manifest.get("experiment_id") == "E12" and not tool_transfer_sealed:
            return False
        if manifest.get("experiment_id") == "E22" and not tool_transfer_sealed:
            return False
        if manifest.get("experiment_id") == "E24" and not tool_transfer_sealed:
            return False
        if part.startswith("holdout_") and not open_flow_sealed:
            return False
    return True


def write_inventory(path: Path) -> dict[str, Any]:
    inv = {
        "schema_version": SCHEMA,
        "inventory_kind": "vivado_e12_e22_e24",
        "evidence_label": "projected",
        "e12": e12_inventory_counts(),
        "e22_count": len(list(iter_e22_configs())),
        "e24_count": len(list(iter_e24_configs())),
        "generated_at_utc": _utc_now(),
    }
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(inv, indent=2) + "\n")
    return inv


def load_manifest(path: Path) -> dict[str, Any]:
    doc = json.loads(path.read_text())
    if doc.get("schema_version") != SCHEMA:
        raise ValueError(f"{path}: schema_version must be {SCHEMA}")
    if doc.get("manifest_kind") != MANIFEST_KIND:
        raise ValueError(f"{path}: unexpected manifest_kind")
    validate_fileset(doc)
    return doc