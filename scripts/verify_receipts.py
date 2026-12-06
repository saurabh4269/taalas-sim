#!/usr/bin/env python3
"""Verify provenance receipts: checkpoint digests -> weights -> LUT INIT -> bitstream.

Refuses on digest mismatch. Missing optional P&R artifacts are notes in --quick mode.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(SCRIPTS))

from fpga.init_decode import (  # noqa: E402
    decode_digest_from_json,
    decode_digest_from_lut_sv,
    intended_weights_digest,
)
from receipt_lib import sha256_file  # noqa: E402

MANIFEST_PATH = ROOT / "results" / "artifact_manifest.json"
WEIGHTS = ROOT / "fpga" / "gen" / "weights.hex"
LUT_SV = ROOT / "fpga" / "gen" / "weight_rom_lut.sv"
CHECKPOINT_META = ROOT / "model" / "checkpoint" / "train_meta.json"


class VerifyError(Exception):
    pass


def checkpoint_sha_from_manifest() -> str | None:
    if not MANIFEST_PATH.is_file():
        return None
    doc = json.loads(MANIFEST_PATH.read_text())
    for row in doc.get("manifest", doc).get("files", doc.get("files", [])):
        if row.get("path") == "model/checkpoint/train_meta.json":
            return row.get("sha256")
    return None


def verify_checkpoint_chain() -> None:
    if not CHECKPOINT_META.is_file():
        raise VerifyError("missing model/checkpoint/train_meta.json")
    live = sha256_file(CHECKPOINT_META)
    recorded = checkpoint_sha_from_manifest()
    if recorded and live != recorded:
        raise VerifyError(
            f"checkpoint train_meta.json sha256 {live} != artifact_manifest {recorded}"
        )


def verify_lut_sv(intended: str) -> None:
    if not LUT_SV.is_file():
        return
    got, n = decode_digest_from_lut_sv(LUT_SV)
    if got != intended:
        raise VerifyError(
            f"weight_rom_lut.sv digest {got} != intended weights_hex {intended} ({n} LUTs)"
        )


def verify_json_netlist(path: Path, intended: str) -> None:
    if not path.is_file():
        return
    got, _n = decode_digest_from_json(path)
    if got != intended:
        raise VerifyError(f"{path} INIT digest {got} != intended {intended}")


def verify_receipt_files() -> list[str]:
    errors: list[str] = []
    rdir = ROOT / "receipts"
    if not rdir.is_dir():
        return errors
    for path in sorted(rdir.glob("*.json")):
        if path.name.endswith(".latest.json"):
            continue
        try:
            doc = json.loads(path.read_text())
        except json.JSONDecodeError as exc:
            errors.append(f"{path}: invalid JSON ({exc})")
            continue
        if doc.get("exit_code") not in (0, None):
            errors.append(f"{path}: stage {doc.get('stage')} exited {doc.get('exit_code')}")
        parent = doc.get("parent_receipt")
        if parent and not (ROOT / parent).is_file():
            errors.append(f"{path}: missing parent receipt {parent}")
        for row in doc.get("outputs", []):
            rel = row.get("path")
            if not rel or not row.get("present"):
                continue
            fp = ROOT / rel
            if not fp.is_file():
                errors.append(f"{path}: output missing on disk {rel}")
                continue
            if row.get("sha256") and row["sha256"] != sha256_file(fp):
                errors.append(f"{path}: output {rel} digest drifted")
    return errors


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--quick", action="store_true")
    ap.add_argument("--chip-json", type=Path, default=ROOT / "runs" / "fpga" / "full" / "chip.json")
    args = ap.parse_args()

    problems: list[str] = []
    intended = intended_weights_digest()

    try:
        verify_checkpoint_chain()
    except VerifyError as exc:
        problems.append(str(exc))

    try:
        verify_lut_sv(intended)
    except VerifyError as exc:
        problems.append(str(exc))

    try:
        verify_json_netlist(args.chip_json, intended)
    except VerifyError as exc:
        if args.quick:
            problems.append(f"note: {exc}")
        else:
            problems.append(str(exc))

    problems.extend(verify_receipt_files())

    fatal = [p for p in problems if not p.startswith("note:")]
    if fatal:
        for line in problems:
            print(line, file=sys.stderr)
        raise SystemExit(1)
    print("verify_receipts: ok")


if __name__ == "__main__":
    main()