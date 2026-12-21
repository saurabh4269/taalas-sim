#!/usr/bin/env python3
"""Post-synthesis OOC datapath gate (before place-and-route).

Rejects constant-folded handshakes, dead storage addresses, pruned MAC paths,
and INIT leaf miscounts on Yosys write_json netlists.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.init_decode import _is_p_storage_init_cell  # noqa: E402
from fpga.p_storage.emit import (  # noqa: E402
    STYLE_BRAM,
    STYLE_DIST,
    STYLE_INIT_P,
    STYLE_INIT_S,
    STYLE_LOGIC,
    STYLE_LUT,
)
from fpga.p_storage.explicit_init import (  # noqa: E402
    expected_init_p_leaves,
    expected_init_s_leaves,
    word_depth,
)

MACRO_TRITS = 2048
CONST_BITS = frozenset("01xz")

RAM_TYPES = frozenset(
    {
        "RAMB18E1",
        "RAMB36E1",
        "RAM32M",
        "RAM64M",
        "RAM32X1D",
        "RAM64X1D",
        "RAM128X1D",
        "RAM256X1S",
    }
)

_DIST_RAM_RE = re.compile(r"^(RAM32|RAM64|RAM128|RAM256|RAMD|RAMS)")

HANDSHAKE_PORTS = (
    "req_ready",
    "rsp_valid",
    "rsp_partial_op",
    "rsp_partial_ip",
)

STORAGE_ADDR_HINTS = re.compile(
    r"(base_addr|word_addr|rd_addr|addr|ADDR)",
    re.I,
)

@dataclass
class DatapathReport:
    ok: bool
    errors: list[str] = field(default_factory=list)
    weight_init_leaves: int = 0
    expected_weight_init_leaves: int | None = None
    lut6_total: int = 0
    lut6_2_total: int = 0
    mac_present: bool = False
    ramb18_total: int = 0
    ramb36_total: int = 0
    distributed_ram_total: int = 0

    def raise_on_error(self) -> None:
        if not self.ok:
            raise SystemExit("; ".join(self.errors))


def _bit_const(bit: object) -> str | None:
    if isinstance(bit, str) and len(bit) == 1 and bit in CONST_BITS:
        return bit
    return None


def _bits_all_same_const(bits: list[Any]) -> str | None:
    if not bits:
        return None
    val: str | None = None
    for b in bits:
        c = _bit_const(b)
        if c is None:
            return None
        if val is None:
            val = c
        elif val != c:
            return None
    return val


_INPUT_PORT_RE = re.compile(
    r"^(A|B|C|D|I|DI|S|CLK|CE|SR|RST|AR|R|EN|WE|ADDR|ADDR[AB]|ADDRD|"
    r"DIA|DIB|WEA|WEB|WA|HA|HB|ADDRA|ADDRB|ADDRC|ADDRD)\b",
    re.I,
)


def _is_output_port(ctype: str, port: str) -> bool:
    if _INPUT_PORT_RE.match(port):
        return False
    if ctype in ("GND", "GNDX") and port == "G":
        return True
    if ctype in ("VCC", "VCCX") and port == "P":
        return True
    if ctype.startswith("LUT") and port in ("O", "O5", "O6", "Z"):
        return True
    if ctype.startswith("FD") and port == "Q":
        return True
    if port in ("Y", "Q", "Z", "O", "O5", "O6", "F", "CO", "SUM", "G", "P", "X"):
        return True
    if port.startswith("DOUT") or port.startswith("DO"):
        return True
    return False


def _drivers_of(module: dict[str, Any], sig: object) -> list[tuple[str, dict[str, Any], str]]:
    out: list[tuple[str, dict[str, Any], str]] = []
    for cname, cell in module.get("cells", {}).items():
        ctype = str(cell.get("type", ""))
        conns = cell.get("connections") or {}
        for port, bits in conns.items():
            if not isinstance(bits, list):
                continue
            if not _is_output_port(ctype, port):
                continue
            for b in bits:
                if b == sig:
                    out.append((cname, cell, port))
    return out


def _signal_driven_const(
    module: dict[str, Any],
    sig: object,
    memo: dict[object, str | None],
    stack: set[object],
) -> str | None:
    direct = _bit_const(sig)
    if direct is not None:
        return direct
    if sig in memo:
        return memo[sig]
    if sig in stack:
        return None
    stack.add(sig)
    drivers = _drivers_of(module, sig)
    if not drivers:
        memo[sig] = None
        stack.discard(sig)
        return None
    vals: list[str] = []
    for _cname, cell, _port in drivers:
        ctype = str(cell.get("type", ""))
        if ctype in ("GND", "GNDX"):
            vals.append("0")
            continue
        if ctype in ("VCC", "VCCX"):
            vals.append("1")
            continue
        if ctype == "$const":
            conns = cell.get("connections") or {}
            bits = conns.get("Y") or conns.get("Q") or []
            vals.extend(c for c in (_bit_const(b) for b in bits) if c is not None)
            continue
        memo[sig] = None
        stack.discard(sig)
        return None
    result: str | None = None
    if vals and all(v == vals[0] for v in vals):
        result = vals[0]
    memo[sig] = result
    stack.discard(sig)
    return result


def _port_bits_const(module: dict[str, Any], bits: list[Any]) -> str | None:
    direct = _bits_all_same_const(bits)
    if direct is not None:
        return direct
    memo: dict[object, str | None] = {}
    resolved: list[str | None] = [
        _signal_driven_const(module, b, memo, set()) for b in bits if _bit_const(b) is None
    ]
    consts = [c for c in (_bit_const(b) for b in bits) if c is not None]
    consts += [v for v in resolved if v is not None]
    if not consts:
        return None
    if all(c == consts[0] for c in consts) and len(consts) == len(bits):
        return consts[0]
    return None


def _iter_weight_unit_modules(doc: dict[str, Any]) -> list[tuple[str, dict[str, Any]]]:
    found: list[tuple[str, dict[str, Any]]] = []
    for mod_name, mod in doc.get("modules", {}).items():
        if mod_name == "weight_unit_p" or mod_name.endswith("weight_unit_p"):
            found.append((mod_name, mod))
    return found


def _iter_unit_instances(doc: dict[str, Any]) -> list[tuple[str, str, dict[str, Any]]]:
    inst: list[tuple[str, str, dict[str, Any]]] = []
    for mod_name, mod in doc.get("modules", {}).items():
        for cname, cell in mod.get("cells", {}).items():
            ctype = str(cell.get("type", ""))
            if "weight_unit_p" in ctype:
                inst.append((mod_name, cname, cell))
    return inst


def _check_handshake_ports(doc: dict[str, Any], errors: list[str]) -> None:
    wmods = _iter_weight_unit_modules(doc)
    if wmods:
        for mod_name, mod in wmods:
            ports = mod.get("ports") or {}
            for pname in HANDSHAKE_PORTS:
                if pname not in ports:
                    continue
                bits = ports[pname].get("bits") or []
                cval = _port_bits_const(mod, bits)
                if cval is not None and cval in "01x":
                    errors.append(
                        f"{mod_name}.{pname} tied to constant {cval!r} (datapath pruned or folded)"
                    )
        return
    for parent, cname, cell in _iter_unit_instances(doc):
        conns = cell.get("connections") or {}
        parent_mod = doc["modules"][parent]
        for pname in HANDSHAKE_PORTS:
            if pname not in conns:
                continue
            bits = conns[pname]
            if not isinstance(bits, list):
                continue
            cval = _bits_all_same_const(bits)
            if cval is not None and cval in "01x":
                errors.append(
                    f"{parent}.{cname}.{pname} tied to constant {cval!r} (datapath pruned or folded)"
                )
            else:
                consts: list[str] = []
                for b in bits:
                    cv = _bit_const(b)
                    if cv is not None:
                        consts.append(cv)
                    else:
                        cv2 = _signal_driven_const(parent_mod, b, {}, set())
                        if cv2 is not None:
                            consts.append(cv2)
                if consts and len(consts) == len(bits) and all(x == consts[0] for x in consts):
                    if consts[0] in "01x":
                        errors.append(
                            f"{parent}.{cname}.{pname} tied to constant {consts[0]!r}"
                        )


def _check_ram_addresses(doc: dict[str, Any], errors: list[str]) -> None:
    for mod_name, mod in doc.get("modules", {}).items():
        for cname, cell in mod.get("cells", {}).items():
            ctype = str(cell.get("type", ""))
            if ctype not in RAM_TYPES:
                continue
            conns = cell.get("connections") or {}
            addr_ports: list[tuple[str, list[Any]]] = []
            for port, bits in conns.items():
                if not isinstance(bits, list) or not bits:
                    continue
                if not STORAGE_ADDR_HINTS.search(port):
                    continue
                addr_ports.append((port, bits))
            if not addr_ports:
                continue
            live = False
            for port, bits in addr_ports:
                cval = _port_bits_const(mod, bits)
                if cval is None or cval not in "01x":
                    live = True
                    break
            if not live:
                ports_s = ", ".join(p for p, _ in addr_ports)
                errors.append(
                    f"{mod_name}.{cname} all address ports constant (storage read dead; {ports_s})"
                )


def _mac_module_present(doc: dict[str, Any]) -> bool:
    for mod_name, mod in doc.get("modules", {}).items():
        if "ternary_mac" in mod_name:
            return True
        for cell in mod.get("cells", {}).values():
            if "ternary_mac" in str(cell.get("type", "")):
                return True
    return False


def _check_mac_datapath(doc: dict[str, Any], errors: list[str]) -> None:
    if not _mac_module_present(doc):
        errors.append("ternary_mac_p missing from netlist (MAC datapath pruned)")
        return
    for mod_name, mod in _iter_weight_unit_modules(doc):
        ports = mod.get("ports") or {}
        for pname in ("rsp_partial_op", "rsp_partial_ip", "rsp_valid"):
            if pname not in ports:
                continue
            bits = ports[pname].get("bits") or []
            cval = _port_bits_const(mod, bits)
            if cval is not None and cval in "01x":
                errors.append(f"{mod_name}.{pname} constant {cval!r} (MAC output dead)")


def count_ram_primitives(doc: dict[str, Any]) -> tuple[int, int, int]:
    ramb18 = ramb36 = dist = 0
    for mod in doc.get("modules", {}).values():
        for cell in mod.get("cells", {}).values():
            ctype = str(cell.get("type", ""))
            if ctype == "RAMB18E1":
                ramb18 += 1
            elif ctype == "RAMB36E1":
                ramb36 += 1
            elif _DIST_RAM_RE.match(ctype):
                dist += 1
    return ramb18, ramb36, dist


def count_lut_totals(doc: dict[str, Any]) -> tuple[int, int]:
    lut6 = lut6_2 = 0
    for mod in doc.get("modules", {}).values():
        for cell in mod.get("cells", {}).values():
            ctype = str(cell.get("type", ""))
            if ctype == "LUT6":
                lut6 += 1
            elif ctype == "LUT6_2":
                lut6_2 += 1
    return lut6, lut6_2


def count_weight_init_leaves(doc: dict[str, Any], style: str) -> int:
    style = STYLE_INIT_P if style in (STYLE_INIT_P, STYLE_LUT) else style
    if style not in (STYLE_INIT_P, STYLE_INIT_S, STYLE_LUT):
        return 0
    n = 0
    for mod_name, mod in doc.get("modules", {}).items():
        mod_s = str(mod_name)
        for cell_name, cell in mod.get("cells", {}).items():
            ctype = str(cell.get("type", ""))
            if _is_p_storage_init_cell(mod_s, str(cell_name), ctype):
                n += 1
    return n


def expected_weight_leaves(style: str, p: int, n_trits: int) -> int | None:
    dw = word_depth(n_trits, p)
    if style in (STYLE_INIT_P, STYLE_LUT):
        return expected_init_p_leaves(p, dw)
    if style == STYLE_INIT_S:
        return expected_init_s_leaves(p, dw)
    return None


def analyze_ooc_datapath(
    doc: dict[str, Any],
    *,
    style: str,
    p: int,
    n_trits: int = MACRO_TRITS,
) -> DatapathReport:
    errors: list[str] = []
    _check_handshake_ports(doc, errors)
    _check_ram_addresses(doc, errors)
    _check_mac_datapath(doc, errors)

    weight_init = count_weight_init_leaves(doc, style)
    expected = expected_weight_leaves(style, p, n_trits)
    if expected is not None and weight_init != expected:
        lut6, lut6_2 = count_lut_totals(doc)
        errors.append(
            f"weight_init_leaves={weight_init} != expected {expected} "
            f"(total LUT6={lut6}, LUT6_2={lut6_2}; count named INIT leaves only)"
        )

    ramb18, ramb36, dist_ram = count_ram_primitives(doc)
    if style == STYLE_BRAM and ramb18 + ramb36 == 0:
        errors.append(
            "bram style has RAMB18E1+RAMB36E1=0 (block RAM not realized; LUT fallback)"
        )
    if style == STYLE_DIST and dist_ram == 0:
        errors.append(
            "dist style has 0 Xilinx distributed-RAM primitives (LUTRAM fallback)"
        )
    if style == STYLE_LOGIC and ramb18 + ramb36 + dist_ram > 0:
        errors.append(
            f"logic_inferred style has RAM primitives "
            f"(RAMB18={ramb18}, RAMB36={ramb36}, dist={dist_ram})"
        )

    lut6, lut6_2 = count_lut_totals(doc)
    return DatapathReport(
        ok=not errors,
        errors=errors,
        weight_init_leaves=weight_init,
        expected_weight_init_leaves=expected,
        lut6_total=lut6,
        lut6_2_total=lut6_2,
        mac_present=_mac_module_present(doc),
        ramb18_total=ramb18,
        ramb36_total=ramb36,
        distributed_ram_total=dist_ram,
    )


def verify_netlist_file(
    path: Path,
    *,
    style: str,
    p: int,
    n_trits: int = MACRO_TRITS,
) -> DatapathReport:
    doc = json.loads(path.read_text())
    report = analyze_ooc_datapath(doc, style=style, p=p, n_trits=n_trits)
    report.raise_on_error()
    return report


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--style", required=True)
    ap.add_argument("--p", type=int, default=8)
    ap.add_argument("--netlist", type=Path, required=True)
    ap.add_argument("--n-trits", type=int, default=MACRO_TRITS)
    args = ap.parse_args()
    report = verify_netlist_file(
        args.netlist, style=args.style, p=args.p, n_trits=args.n_trits
    )
    exp = report.expected_weight_init_leaves
    exp_s = str(exp) if exp is not None else "n/a"
    print(
        f"datapath gate ok: weight_init_leaves={report.weight_init_leaves} "
        f"(expected {exp_s}), LUT6={report.lut6_total} LUT6_2={report.lut6_2_total} "
        f"RAMB18={report.ramb18_total} RAMB36={report.ramb36_total} "
        f"dist_ram={report.distributed_ram_total} ({args.netlist})"
    )


if __name__ == "__main__":
    main()