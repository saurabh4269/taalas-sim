"""Decode LUT INIT values into a flat ternary image digest (weights.hex format)."""

from __future__ import annotations

import hashlib
import json
import re
from pathlib import Path
from typing import Any

LUT_RE = re.compile(r"INIT\(64'h([0-9a-fA-F]{16})\)")
_INIT_JSON_RE = re.compile(r"64'?h([0-9a-fA-F]{16})", re.I)


def decode_lut_init(init: int) -> list[int]:
    out: list[int] = []
    for k in range(32):
        bit0 = (init >> k) & 1
        bit1 = (init >> (32 + k)) & 1
        out.append(bit0 | (bit1 << 1))
    return out


def inits_from_lut_sv(path: Path) -> list[int]:
    text = path.read_text()
    inits = [int(m, 16) for m in LUT_RE.findall(text)]
    if not inits:
        raise SystemExit(f"no LUT INIT in {path}")
    return inits


def _parse_init_value(raw: object) -> int | None:
    if raw is None:
        return None
    if isinstance(raw, int):
        return raw & ((1 << 64) - 1)
    s = str(raw).strip()
    m = _INIT_JSON_RE.search(s)
    if m:
        return int(m.group(1), 16)
    # Yosys write_json stores INIT as a bit string (e.g. 64 chars of 0/1).
    # That string is also isdigit(), so it must be parsed as binary first.
    if s and set(s) <= {"0", "1"} and len(s) >= 16:
        return int(s, 2) & ((1 << max(len(s), 64)) - 1)
    if s.isdigit():
        return int(s)
    return None


def _is_weight_rom_module(name: str) -> bool:
    # The INIT gate must ignore LUT6 cells from chip_core / IO. Only the
    # hardwired wmacro_* LUT6_2 INIT bits are the weight image.
    return name == "weight_rom" or name.startswith("wmacro_")


_ROM_LUT_CELL_RE = re.compile(r"(?:^|\.)(u\d{2})$")
_MACRO_PATH_RE = re.compile(r"(?:wmacro_|\.u_)(\d{3})")
_P_STORAGE_MOD_MARKERS = ("weight_init_p_read_p", "weight_init_s_read_p", "weight_lut_read_p")
_P_STORAGE_CELL_P = re.compile(r"^u_p(\d+)_g(\d+)$")
_P_STORAGE_CELL_S = re.compile(r"^u_s(\d+)_g(\d+)_p([01])$")


def _rom_sort_key(mod_name: str, cell_name: str) -> tuple[int, int, str, str]:
    macro = 9999
    lut = 99
    ctx = f"{mod_name}.{cell_name}"
    m = _MACRO_PATH_RE.search(ctx)
    if m:
        macro = int(m.group(1))
    if _is_weight_rom_module(mod_name) and mod_name.startswith("wmacro_"):
        macro = int(mod_name.split("_", 1)[1])
    m = _ROM_LUT_CELL_RE.search(cell_name) or _ROM_LUT_CELL_RE.search(ctx)
    if m:
        lut = int(m.group(1).lstrip("u"))
    return (macro, lut, mod_name, cell_name)


def _is_p_storage_init_cell(mod_name: str, cell_name: str, ctype: str) -> bool:
    if "LUT6" not in ctype:
        return False
    mod_s = str(mod_name)
    if not any(m in mod_s for m in _P_STORAGE_MOD_MARKERS):
        return False
    cell_s = str(cell_name)
    return bool(_P_STORAGE_CELL_P.match(cell_s) or _P_STORAGE_CELL_S.match(cell_s))


def _p_storage_sort_key(mod_name: str, cell_name: str) -> tuple[int, int, int, str, str]:
    """Word-major macro order: group (32/64-word chunk), lane, plane (INIT-S)."""
    cell_s = str(cell_name)
    m = _P_STORAGE_CELL_P.match(cell_s)
    if m:
        lane, group = int(m.group(1)), int(m.group(2))
        return (group, lane, 0, str(mod_name), cell_s)
    m = _P_STORAGE_CELL_S.match(cell_s)
    if m:
        lane, group, plane = int(m.group(1)), int(m.group(2)), int(m.group(3))
        return (group, lane, plane, str(mod_name), cell_s)
    return (9999, 9999, 9, str(mod_name), cell_s)


def _is_weight_rom_lut_cell(mod_name: str, cell_name: str, ctype: str) -> bool:
    if _is_p_storage_init_cell(mod_name, cell_name, ctype):
        return False
    if "LUT6_2" not in ctype:
        return False
    if _is_weight_rom_module(mod_name):
        return _ROM_LUT_CELL_RE.search(cell_name) is not None
    ctx = f"{mod_name}.{cell_name}"
    if "weight_rom" not in ctx and "wmacro_" not in ctx and ".u_" not in ctx:
        return False
    return _ROM_LUT_CELL_RE.search(cell_name) is not None or _ROM_LUT_CELL_RE.search(ctx) is not None


def _collect_rom_inits(doc: dict) -> list[tuple[tuple[int, int, str, str], int]]:
    found: list[tuple[tuple[int, int, str, str], int]] = []
    for mod_name, mod in doc.get("modules", {}).items():
        mod_s = str(mod_name)
        for cell_name, cell in mod.get("cells", {}).items():
            cell_s = str(cell_name)
            ctype = str(cell.get("type", ""))
            if not _is_weight_rom_lut_cell(mod_s, cell_s, ctype):
                continue
            params = cell.get("parameters") or cell.get("attributes") or {}
            init = _parse_init_value(params.get("INIT"))
            if init is None:
                continue
            found.append((_rom_sort_key(mod_s, cell_s), init))
    return found


def _collect_p_storage_inits(doc: dict) -> list[tuple[tuple[int, int, int, str, str], int, str]]:
    found: list[tuple[tuple[int, int, int, str, str], int, str]] = []
    for mod_name, mod in doc.get("modules", {}).items():
        mod_s = str(mod_name)
        for cell_name, cell in mod.get("cells", {}).items():
            cell_s = str(cell_name)
            ctype = str(cell.get("type", ""))
            if not _is_p_storage_init_cell(mod_s, cell_s, ctype):
                continue
            params = cell.get("parameters") or cell.get("attributes") or {}
            init = _parse_init_value(params.get("INIT"))
            if init is None:
                continue
            found.append((_p_storage_sort_key(mod_s, cell_s), init, ctype))
    return found


def decode_init_s_planes(init0: int, init1: int) -> list[int]:
    return [((init0 >> t) & 1) | (((init1 >> t) & 1) << 1) for t in range(64)]


def flat_trits_from_p_storage_netlist(path: Path, storage_style: str, *, p: int, n_trits: int) -> list[int]:
    doc = json.loads(path.read_text())
    found = _collect_p_storage_inits(doc)
    if not found:
        raise SystemExit(f"no P-storage LUT INIT parameters in {path}")
    found.sort(key=lambda triple: triple[0])
    flat = [0] * n_trits
    from fpga.p_storage.layout import word_depth

    dw = word_depth(n_trits, p)
    if storage_style in ("init_p", "lut"):
        for key, init, ctype in found:
            if "LUT6_2" not in ctype:
                raise SystemExit(f"expected LUT6_2 for {storage_style}, saw {ctype} in {path}")
            group, lane = key[0], key[1]
            for t, code in enumerate(decode_lut_init(init)):
                w = group * 32 + t
                if w < dw:
                    idx = w * p + lane
                    if idx < n_trits:
                        flat[idx] = code
        return flat
    if storage_style == "init_s":
        by_group: dict[tuple[int, int], dict[int, int]] = {}
        for key, init, ctype in found:
            if "LUT6" not in ctype or "LUT6_2" in ctype:
                raise SystemExit(f"expected LUT6 planes for init_s, saw {ctype} in {path}")
            group, lane, plane = key[0], key[1], key[2]
            by_group.setdefault((group, lane), {})[plane] = init
        for pair_key in sorted(by_group.keys()):
            planes = by_group[pair_key]
            if set(planes.keys()) != {0, 1}:
                raise SystemExit(f"missing INIT-S plane pair for group/lane {pair_key} in {path}")
            group, lane = pair_key
            for t, code in enumerate(decode_init_s_planes(planes[0], planes[1])):
                w = group * 64 + t
                if w < dw:
                    idx = w * p + lane
                    if idx < n_trits:
                        flat[idx] = code
        return flat
    raise SystemExit(f"unsupported P-storage style for INIT decode: {storage_style!r}")


def inits_from_p_storage_json(path: Path) -> list[int]:
    doc = json.loads(path.read_text())
    found = _collect_p_storage_inits(doc)
    if not found:
        raise SystemExit(f"no P-storage LUT INIT parameters in {path}")
    found.sort(key=lambda triple: triple[0])
    return [init for _, init, _ctype in found]


def inits_from_nextpnr_json(path: Path) -> list[int]:
    doc = json.loads(path.read_text())
    found = _collect_rom_inits(doc)
    if not found:
        raise SystemExit(f"no LUT INIT parameters in {path}")
    found.sort(key=lambda pair: pair[0])
    return [init for _, init in found]


def flat_trits_from_inits(inits: list[int]) -> list[int]:
    flat: list[int] = []
    for init in inits:
        flat.extend(decode_lut_init(init))
    return flat


def digest_flat_trits(flat: list[int]) -> str:
    lines = [f"{t:x}\n".encode() for t in flat]
    return hashlib.sha256(b"".join(lines)).hexdigest()


def digest_weights_hex(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def digest_weights_hex_lines(path: Path, n_lines: int) -> str:
    lines = path.read_text().splitlines()[:n_lines]
    if len(lines) < n_lines:
        raise SystemExit(f"{path}: need {n_lines} lines, got {len(lines)}")
    payload = "".join(f"{ln.rstrip()}\n" for ln in lines)
    return hashlib.sha256(payload.encode()).hexdigest()


def assert_p_storage_netlist_matches_weights(
    *,
    netlist_json: Path,
    weights_hex: Path,
    n_trits: int,
    storage_style: str,
    read_parallelism_p: int,
    label: str = "P-storage INIT gate",
) -> dict[str, Any]:
    """Macro-slice digest: decoded LUT INITs must match the first n_trits of weights.hex."""
    flat = flat_trits_from_p_storage_netlist(
        netlist_json, storage_style, p=read_parallelism_p, n_trits=n_trits
    )
    n_leaves = len(inits_from_p_storage_json(netlist_json))
    if len(flat) < n_trits:
        raise SystemExit(
            f"{label}: decoded {len(flat)} trits from {n_leaves} INIT leaves "
            f"but need {n_trits} (netlist {netlist_json})"
        )
    flat = flat[:n_trits]
    got = digest_flat_trits(flat)
    want = digest_weights_hex_lines(weights_hex, n_trits)
    if got != want:
        raise SystemExit(
            f"{label}: decoded digest {got[:16]}… != weights.hex[{n_trits}] "
            f"{want[:16]}… ({n_leaves} INIT leaves, {netlist_json})"
        )
    return {
        "decoded_digest": got,
        "weights_hex_prefix_digest": want,
        "lut_cells": n_leaves,
        "n_trits": n_trits,
        "source": str(netlist_json),
    }


def decode_digest_from_lut_sv(path: Path) -> tuple[str, int]:
    inits = inits_from_lut_sv(path)
    flat = flat_trits_from_inits(inits)
    return digest_flat_trits(flat), len(inits)


def decode_digest_from_json(path: Path) -> tuple[str, int]:
    inits = inits_from_nextpnr_json(path)
    flat = flat_trits_from_inits(inits)
    return digest_flat_trits(flat), len(inits)


def intended_weights_digest(manifest: Path | None = None, weights_hex: Path | None = None) -> str:
    root = Path(__file__).resolve().parents[1]
    manifest = manifest or root / "fpga" / "test_vectors" / "manifest.json"
    weights_hex = weights_hex or root / "fpga" / "gen" / "weights.hex"
    if manifest.is_file():
        doc = json.loads(manifest.read_text())
        want = doc.get("weights_hex_sha256") or doc.get("primary_weights_hex_sha256")
        if want:
            return want
    if not weights_hex.is_file():
        raise SystemExit(f"missing intended weights image {weights_hex}")
    return digest_weights_hex(weights_hex)


def assert_decoded_matches_intended(
    *,
    lut_sv: Path | None = None,
    netlist_json: Path | None = None,
    intended: str | None = None,
    label: str = "INIT decode",
) -> dict:
    if intended is None:
        intended = intended_weights_digest()
    if netlist_json is not None:
        got, n = decode_digest_from_json(netlist_json)
        source = str(netlist_json)
    elif lut_sv is not None:
        got, n = decode_digest_from_lut_sv(lut_sv)
        source = str(lut_sv)
    else:
        raise SystemExit(f"{label}: need --json or --lut")
    if got != intended:
        raise SystemExit(
            f"{label}: decoded weight digest {got[:16]}… != intended {intended[:16]}… "
            f"(source {source}, {n} LUT cells). "
            "The live FBG676 route may still carry pre-TinyStories INIT (e.g. 250efb0f… image); "
            "regenerate netlist from current checkpoint before bitstream."
        )
    return {"decoded_digest": got, "intended_digest": intended, "lut_cells": n, "source": source}