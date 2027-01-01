#!/usr/bin/env python3
"""Require B2Q target receipts to match cohort chipdb + XDC pins and nextpnr device."""

from __future__ import annotations

import hashlib
import json
import re
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
REFERENCE_CORE_ROOT = ROOT / "results/matched_v2/core"
REFERENCE_IMAGE = "T16"
XDC_REPO_REL = "fpga/constraints/p_storage_ooc.xdc"
REQUIRED_CHIPDB_NAME_200T = "xc7a200tsbg484.bin"
REQUIRED_CHIPDB_NAME_100T = "xc7a100tcsg324.bin"
FORBIDDEN_CHIPDB_MARKERS = ("xc7a200tfbg676", "chipdb-xc7a200t.bin", "fbg676")
NEXTPNR_DEVICE_LINE_RE = re.compile(
    r"Info:\s+Using uarch\s+'[^']+'\s+for device\s+'([^']+)'",
    re.MULTILINE,
)

SCORED_200T_B2Q_PROFILE: dict[str, Any] = {
    "profile_id": "xc7a200t_scored_b2q",
    "chipdb_sha256": "3de06982745b44f6ece2aab03667239436392bbd3f292aeccd6e9355814b4224",
    "chipdb_path_suffix": REQUIRED_CHIPDB_NAME_200T,
    "nextpnr_device": "xc7a200tsbg484",
    "receipt_device_substr": "xc7a200t-sbg484",
}

REPLICATION_100T_B2Q_PROFILE: dict[str, Any] = {
    "profile_id": "xc7a100t_replication_b2q",
    "chipdb_sha256": "d7a971466674d07680e9cc9d476aa5e0b336f7aa9a2c81942a5ee565715beb00",
    "chipdb_path_suffix": REQUIRED_CHIPDB_NAME_100T,
    "nextpnr_device": "xc7a100tcsg324",
    "receipt_device_substr": "xc7a100t-csg324",
}

_CACHED_REFERENCE: dict[str, Any] | None = None


def device_profile_for_receipt(doc: dict[str, Any], receipt_path: Path | None = None) -> dict[str, Any]:
    dev = str(doc.get("device") or "")
    if "xc7a100t" in dev or "csg324" in dev:
        return REPLICATION_100T_B2Q_PROFILE
    path_s = str(receipt_path or "").replace("\\", "/")
    if "/device_replication/" in path_s or "b2q_target_100t" in path_s:
        return REPLICATION_100T_B2Q_PROFILE
    return SCORED_200T_B2Q_PROFILE


def _resolved(doc: dict[str, Any]) -> dict[str, Any]:
    rs = doc.get("resolved_sources")
    if isinstance(rs, dict):
        return rs
    inputs = doc.get("inputs") or {}
    rs2 = inputs.get("resolved_sources")
    return rs2 if isinstance(rs2, dict) else {}


def _file_sha(rs: dict[str, Any], rel_path: str) -> str | None:
    for row in rs.get("files") or []:
        if row.get("path") == rel_path and row.get("present", True):
            return row.get("sha256")
    return None


def _chipdb(rs: dict[str, Any]) -> tuple[str | None, str | None]:
    chip = (rs.get("tools") or {}).get("chipdb") or {}
    return chip.get("path"), chip.get("sha256")


def attempt_dir_from_receipt(doc: dict[str, Any], receipt_path: Path) -> Path | None:
    src = doc.get("source")
    if isinstance(src, str) and src:
        candidate = Path(src)
        if not candidate.is_absolute():
            candidate = (ROOT / candidate).resolve()
        else:
            candidate = candidate.resolve()
        parts = candidate.parts
        if "receipt_publish" in parts:
            idx = parts.index("receipt_publish")
            return Path(*parts[:idx])
        if candidate.is_file() and candidate.parent.name == "receipt_publish":
            return candidate.parent.parent
    # Published copy: mirror under results/matched_v2/prospective/runs/_attempts
    gen = doc.get("geometry_reuse_corrected_attempt_id") or doc.get("wp02_attempt_id")
    if isinstance(gen, str) and "geometry_reuse_corrected_v1_" in gen:
        p = int(doc.get("read_parallelism_p") or doc.get("p") or 0)
        seed = int((doc.get("seed") or {}).get("implementation") or 0)
        style = str(doc.get("storage_style") or "")
        fam = {
            "dist": "lutram",
            "logic_inferred": "logic",
        }.get(style, style.replace("_inferred", ""))
        bucket = ROOT / "results/matched_v2/prospective/runs/_attempts" / f"B2Q_OP_{fam}_P{p}__seed{seed}"
        attempt = bucket / gen
        if (attempt / "nextpnr.log").is_file():
            return attempt
    return None


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    digest.update(path.read_bytes())
    return digest.hexdigest()


def parse_nextpnr_log_device_from_text(text: str) -> str | None:
    m = NEXTPNR_DEVICE_LINE_RE.search(text[:4096])
    return m.group(1) if m else None


def committed_nextpnr_log_path(doc: dict[str, Any]) -> Path | None:
    tv = doc.get("toolchain_verification")
    if not isinstance(tv, dict):
        return None
    rel = tv.get("nextpnr_log_commit")
    if not isinstance(rel, str) or not rel:
        return None
    path = (ROOT / rel).resolve()
    return path if path.is_file() else None


def nextpnr_log_device_from_doc(doc: dict[str, Any]) -> str | None:
    """Deprecated alias: always resolves via on-disk log proof."""
    return resolve_nextpnr_log_device(doc)


def inject_toolchain_verification(
    doc: dict[str, Any],
    *,
    attempt_dir: Path | None = None,
    receipt_path: Path | None = None,
) -> tuple[dict[str, Any], str | None]:
    """Stamp ``toolchain_verification`` only by reading a real ``nextpnr.log`` file."""
    adir = attempt_dir
    if adir is None and receipt_path is not None:
        adir = attempt_dir_from_receipt(doc, receipt_path)
    if adir is None:
        return doc, "toolchain_verification: cannot resolve attempt_dir"
    log_path = adir / "nextpnr.log"
    if not log_path.is_file():
        return doc, "toolchain_verification: nextpnr.log missing (refusing inferred attestation)"
    dev = parse_nextpnr_log_device(adir)
    if not dev:
        return doc, "toolchain_verification: nextpnr.log missing device line"
    log_sha = sha256_file(log_path)
    tv = doc.get("toolchain_verification") if isinstance(doc.get("toolchain_verification"), dict) else {}
    out_tv = {
        "nextpnr_log_device": dev,
        "evidence": "nextpnr_log_parse",
        "nextpnr_log_sha256": log_sha,
        "attempt_dir": (
            str(adir.relative_to(ROOT))
            if str(adir).startswith(str(ROOT))
            else str(adir)
        ),
    }
    commit_rel = tv.get("nextpnr_log_commit")
    if isinstance(commit_rel, str) and commit_rel:
        committed = (ROOT / commit_rel).resolve()
        if committed.is_file() and sha256_file(committed) == log_sha:
            out_tv["nextpnr_log_commit"] = commit_rel
    out = dict(doc)
    out["toolchain_verification"] = out_tv
    return out, None


def resolve_nextpnr_log_device(
    doc: dict[str, Any],
    *,
    attempt_dir: Path | None = None,
    receipt_path: Path | None = None,
) -> str | None:
    """Device line must be parsed from a real log (attempt dir or sha-pinned commit)."""
    adir = attempt_dir
    if adir is None and receipt_path is not None:
        adir = attempt_dir_from_receipt(doc, receipt_path)
    candidates: list[Path] = []
    if adir is not None:
        attempt_log = adir / "nextpnr.log"
        if attempt_log.is_file():
            candidates.append(attempt_log)
    committed = committed_nextpnr_log_path(doc)
    if committed is not None and committed not in candidates:
        candidates.append(committed)
    if not candidates:
        return None
    tv = doc.get("toolchain_verification")
    expected_sha = (
        tv.get("nextpnr_log_sha256")
        if isinstance(tv, dict)
        else None
    )
    for log_path in candidates:
        actual_sha = sha256_file(log_path)
        is_committed = committed is not None and log_path.resolve() == committed.resolve()
        if is_committed:
            if not (isinstance(expected_sha, str) and actual_sha == expected_sha):
                continue
        elif isinstance(expected_sha, str) and len(expected_sha) == 64:
            if actual_sha != expected_sha:
                continue
        dev = parse_nextpnr_log_device_from_text(log_path.read_text(errors="replace"))
        if dev:
            return dev
    return None


def parse_nextpnr_log_device(attempt_dir: Path) -> str | None:
    log = attempt_dir / "nextpnr.log"
    if not log.is_file():
        return None
    return parse_nextpnr_log_device_from_text(log.read_text(errors="replace"))


def load_reference_toolchain_pins(
    core_root: Path | None = None,
    *,
    expected_count: int = 30,
) -> dict[str, Any]:
    """Aggregate chipdb + XDC SHA from all bound T16 reference receipts (200T scored)."""
    global _CACHED_REFERENCE
    if _CACHED_REFERENCE is not None and core_root is None:
        return dict(_CACHED_REFERENCE)

    from eval.matched_v2.prospective.geometry_reuse_protocol import WIDTHS_P_CORRECTED
    from eval.matched_v2.prospective.validate_core_receipts import canonical_publish_receipts

    root = core_root or REFERENCE_CORE_ROOT
    paths = [
        p
        for p in canonical_publish_receipts(ROOT)
        if p.is_relative_to(root)
    ]
    filtered: list[Path] = []
    for path in paths:
        try:
            doc = json.loads(path.read_text())
        except json.JSONDecodeError:
            continue
        p = doc.get("read_parallelism_p") or doc.get("p")
        if p is None or int(p) not in WIDTHS_P_CORRECTED:
            continue
        filtered.append(path)
    paths = sorted(filtered)
    if len(paths) != expected_count:
        raise SystemExit(
            f"expected {expected_count} T16 reference receipts under {root}, found {len(paths)}"
        )
    chip_paths: set[str] = set()
    chip_shas: set[str] = set()
    xdc_shas: set[str] = set()
    for path in paths:
        doc = json.loads(path.read_text())
        rs = _resolved(doc)
        cp, cs = _chipdb(rs)
        xs = _file_sha(rs, XDC_REPO_REL)
        if not cp or not cs or not xs:
            raise SystemExit(f"reference receipt missing chipdb or XDC pins: {path}")
        chip_paths.add(cp)
        chip_shas.add(cs)
        xdc_shas.add(xs)
    if len(chip_paths) != 1 or len(chip_shas) != 1 or len(xdc_shas) != 1:
        raise SystemExit(
            f"T16 reference toolchain not uniform: chip_paths={chip_paths} xdc={xdc_shas}"
        )
    chip_path = next(iter(chip_paths))
    if not chip_path.endswith(REQUIRED_CHIPDB_NAME_200T):
        raise SystemExit(
            f"reference chipdb path must end with {REQUIRED_CHIPDB_NAME_200T}: {chip_path}"
        )
    ref = {
        **SCORED_200T_B2Q_PROFILE,
        "chipdb_path": chip_path,
        "chipdb_sha256": next(iter(chip_shas)),
        "xdc_repo_rel": XDC_REPO_REL,
        "xdc_sha256": next(iter(xdc_shas)),
        "reference_receipt_count": len(paths),
        "openxc7_package": "sbg484_p_sweep",
    }
    if core_root is None:
        _CACHED_REFERENCE = ref
    return ref


def validate_target_toolchain_parity(
    doc: dict[str, Any],
    reference: dict[str, Any] | None = None,
    *,
    receipt_path: Path | None = None,
    attempt_dir: Path | None = None,
) -> list[str]:
    """Return issues when target resolved_sources / device pins fail cohort profile."""
    profile = device_profile_for_receipt(doc, receipt_path)
    ref = reference or (
        load_reference_toolchain_pins()
        if profile["profile_id"] == SCORED_200T_B2Q_PROFILE["profile_id"]
        else profile
    )
    issues: list[str] = []
    rs = _resolved(doc)
    if not rs:
        return ["missing resolved_sources"]
    cp, cs = _chipdb(rs)
    if not cp or not cs:
        issues.append("missing resolved_sources.tools.chipdb path or sha256")
    else:
        for marker in FORBIDDEN_CHIPDB_MARKERS:
            if marker in cp:
                issues.append(f"forbidden chipdb path contains {marker!r}")
        suffix = profile["chipdb_path_suffix"]
        if not cp.endswith(suffix):
            issues.append(f"chipdb path must end with {suffix}")
        expected_sha = profile["chipdb_sha256"]
        if cs != expected_sha:
            issues.append(f"chipdb sha256 {cs} != expected {expected_sha}")
    dev = str(doc.get("device") or "")
    if profile["receipt_device_substr"] not in dev:
        issues.append(
            f"receipt device {dev!r} missing {profile['receipt_device_substr']!r}"
        )
    if profile["profile_id"] == SCORED_200T_B2Q_PROFILE["profile_id"]:
        xs = _file_sha(rs, XDC_REPO_REL)
        xdc_expected = ref.get("xdc_sha256")
        if not xs:
            issues.append(f"missing {XDC_REPO_REL} sha256 in resolved_sources.files")
        elif xdc_expected and xs != xdc_expected:
            issues.append(f"{XDC_REPO_REL} sha256 {xs} != reference {xdc_expected}")
    log_dev = resolve_nextpnr_log_device(
        doc, attempt_dir=attempt_dir, receipt_path=receipt_path
    )
    if log_dev is None:
        issues.append(
            "nextpnr.log device check: no log device line and no "
            "toolchain_verification.nextpnr_log_device (nextpnr_log_parse)"
        )
    elif log_dev != profile["nextpnr_device"]:
        issues.append(
            f"nextpnr.log device {log_dev!r} != expected {profile['nextpnr_device']!r}"
        )
    return issues


def device_check_row(
    doc: dict[str, Any],
    receipt_path: Path,
) -> dict[str, Any]:
    """One-line audit record for device gate reporting."""
    profile = device_profile_for_receipt(doc, receipt_path)
    rs = _resolved(doc)
    cp, cs = _chipdb(rs)
    log_dev = resolve_nextpnr_log_device(doc, receipt_path=receipt_path)
    issues = validate_target_toolchain_parity(doc, receipt_path=receipt_path)
    p = int(doc.get("read_parallelism_p") or doc.get("p") or 0)
    seed = int((doc.get("seed") or {})["implementation"])
    return {
        "receipt": str(receipt_path.relative_to(ROOT)),
        "cell": f"P{p} {doc.get('storage_style')} s{seed}",
        "profile": profile["profile_id"],
        "chipdb_sha256": cs,
        "chipdb_path_tail": Path(cp).name if cp else None,
        "receipt_device": doc.get("device"),
        "nextpnr_log_device": log_dev,
        "expected_chipdb_sha256": profile["chipdb_sha256"],
        "expected_nextpnr_device": profile["nextpnr_device"],
        "ok": not issues,
        "issues": issues,
    }