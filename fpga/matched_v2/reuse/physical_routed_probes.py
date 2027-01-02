#!/usr/bin/env python3
"""Walking-one INIT probes: Yosys → nextpnr → FASM (independent of parent INIT and encoder)."""

from __future__ import annotations

import json
import os
import re
import subprocess
import tempfile
from pathlib import Path
from typing import Any

from fpga.matched_v2.reuse.bram_fasm_decode import (
    _init_row_ybits_from_linear,
    _initp_row_ybits_from_linear,
    bram_ramb36_loc_for_tile,
)
from fpga.matched_v2.reuse.bram_prjxray_map import _fasm_init_keys, _zipped_y0_y1_bits
from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm
from fpga.matched_v2.reuse.ram_post_route import _yosys_slice_init_params
from fpga.matched_v2.reuse.wp03_runner import toolchain_env

ROOT = Path(__file__).resolve().parents[3]
PROBE_RTL = Path(__file__).resolve().parent / "probe_rtl"
XDC_OOC = ROOT / "fpga" / "constraints" / "p_storage_ooc.xdc"
FREQ_MHZ = 100.0
_SEED = 7


def _yosys_bin() -> str:
    y = os.environ.get("YOSYS_NIX", "/home/ubuntu/taalas-ws/yosys-nix")
    exe = Path(y) / "bin" / "yosys"
    if exe.is_file():
        return str(exe)
    import shutil

    w = shutil.which("yosys")
    if w:
        return w
    raise FileNotFoundError("yosys not found")


def _linear_onehot_for_init_row(*, idx: int, y_index: int, parity: bool) -> dict[int, int]:
    linear: dict[int, int] = {i: 0 for i in range(128 * 32 * 9)}
    if parity:
        mem_i = 255 - y_index
        linear[(idx * 256 + mem_i) * 9 + 8] = 1
    else:
        rev_k = 255 - y_index
        byte_i = rev_k // 8
        b_in_byte = rev_k % 8
        base = (idx * 32 + byte_i) * 9 + b_in_byte
        linear[base] = 1
    return linear


def _verilog_init_params(params: dict[str, str]) -> str:
    lines: list[str] = []
    for key in sorted(params):
        val = params[key].replace("'", "'")  # noqa: RUF001
        if not re.match(r"INITP?_[0-9A-F]{2}", key, re.I):
            continue
        if "'" in val:
            lines.append(f"        .{key}({val})")
        else:
            lines.append(f"        .{key}(256'b{val})")
    return ",\n".join(lines)


def _ramb_site_from_parent(parent_doc: dict[str, Any], *, cell_substr: str = "u_store.mem") -> str | None:
    for _mod, cn, cell in _iter_cells(parent_doc):
        if cell_substr not in cn:
            continue
        if "RAMB36" not in str(cell.get("type", "")):
            continue
        attrs = cell.get("attributes") or {}
        for k in ("NEXTPNR_BEL", "BEL", "bel"):
            raw = attrs.get(k)
            if isinstance(raw, str) and raw.strip():
                return raw.strip()
    return None


def _iter_cells(doc: dict[str, Any]):
    for mod_name, mod in (doc.get("modules") or {}).items():
        if mod_name in ("$abstract",):
            continue
        for cell_name, cell in (mod.get("cells") or {}).items():
            yield mod_name, cell_name, cell


def _route_probe_netlist(
    *,
    verilog: str,
    top: str,
    work: Path,
    loc: str | None,
    env: dict[str, str],
) -> tuple[Path, Path]:
    work.mkdir(parents=True, exist_ok=True)
    vpath = work / "probe.v"
    vpath.write_text(verilog)
    ypath = work / "synth.ys"
    if str(ROOT) not in __import__("sys").path:
        __import__("sys").path.insert(0, str(ROOT))
    from fpga.p_storage.write_synth_ys import _xilinx_lib_read_verilog

    xlib = _xilinx_lib_read_verilog()
    nlist = (work / "netlist.json").resolve()
    ypath.write_text(
        f"""{xlib}
read_verilog {vpath.resolve().as_posix()}
hierarchy -top {top}
synth_xilinx -flatten -abc9 -family xc7 -top {top}
write_json {nlist.as_posix()}
"""
    )
    subprocess.run(
        [_yosys_bin(), "-q", ypath.name],
        cwd=str(work.resolve()),
        check=True,
        env=env,
    )
    xdc = work / "probe.xdc"
    xdc_text = ""
    if XDC_OOC.is_file():
        for line in XDC_OOC.read_text().splitlines():
            if "stim" in line or "rst_n" in line:
                continue
            if "probe[" in line or "clk" in line or "create_clock" in line:
                xdc_text += line + "\n"
    if "create_clock" not in xdc_text:
        xdc_text += "create_clock -period 10 [get_ports clk]\n"
    if loc:
        cell = "u_ram" if "RAMB" in loc.upper() else "u_lut"
        site = loc.split("/", 1)[0] if "/" in loc else loc
        xdc_text += f"\nset_property LOC {site} [get_cells {cell}]\n"
    xdc.write_text(xdc_text)
    chipdb = env.get("CHIPDB", "")
    if not chipdb or not Path(chipdb).is_file():
        raise FileNotFoundError("CHIPDB not set in toolchain env")
    w = work.resolve()
    cmd = [
        "nextpnr-xilinx",
        "--xdc",
        str((w / "probe.xdc").resolve()),
        "--freq",
        str(FREQ_MHZ),
        "--timing-allow-fail",
        "--placer",
        "static",
        "--router",
        "router2",
        "--seed",
        str(_SEED),
        "--chipdb",
        chipdb,
        "--json",
        str((w / "netlist.json").resolve()),
        "--write",
        str((w / "routed.json").resolve()),
        "--fasm",
        str((w / "routed.fasm").resolve()),
    ]
    log = w / "nextpnr.log"
    proc = subprocess.run(cmd, cwd=str(w), capture_output=True, text=True, env=env)
    log.write_text(proc.stdout + proc.stderr)
    if proc.returncode != 0:
        raise RuntimeError(f"nextpnr probe failed: {(proc.stderr or '')[-2000:]}")
    return work / "routed.fasm", work / "routed.json"


def _ramb36_default_params(*, read_width: int, ram_mode: str = "SDP") -> dict[str, str]:
    return {
        "READ_WIDTH_A": str(int(read_width)),
        "READ_WIDTH_B": "0",
        "WRITE_WIDTH_A": "0",
        "WRITE_WIDTH_B": "0",
        "RAM_MODE": ram_mode,
        "WRITE_MODE_A": "READ_FIRST",
        "WRITE_MODE_B": "READ_FIRST",
    }


def route_bram_y_onehot_probe(
    *,
    idx: int,
    y_index: int,
    parity: bool,
    read_width: int,
    loc: str | None,
    work: Path,
    env: dict[str, str] | None = None,
    ramb_params: dict[str, str] | None = None,
) -> dict[str, Any]:
    """Route RAMB36 with a single Yosys INIT row bit set; return FASM segment ones."""
    linear = _linear_onehot_for_init_row(idx=idx, y_index=y_index, parity=parity)
    params = _yosys_slice_init_params(linear)
    for pidx in range(16):
        key = f"INITP_{pidx:02X}"
        bits = [str(int(linear.get((pidx * 256 + i) * 9 + 8, 0))) for i in range(256)]
        params.setdefault(key, "".join(bits)[::-1])
    init_block = _verilog_init_params(params)
    rp = {**_ramb36_default_params(read_width=read_width), **(ramb_params or {})}
    rw = int(rp.get("READ_WIDTH_A", read_width))
    ram_mode = rp.get("RAM_MODE", "SDP")
    wa = rp.get("WRITE_WIDTH_A", "0")
    wb = rp.get("WRITE_WIDTH_B", "0")
    rwb = rp.get("READ_WIDTH_B", "0")
    wma = rp.get("WRITE_MODE_A", "READ_FIRST")
    wmb = rp.get("WRITE_MODE_B", "READ_FIRST")
    verilog = f"""module bram_probe_onehot (
    input wire clk,
    output wire [7:0] probe
);
    wire [31:0] doa;
    assign probe = doa[7:0];
    (* KEEP *)
    RAMB36E1 #(
        .READ_WIDTH_A({rw}),
        .WRITE_WIDTH_A({wa}),
        .READ_WIDTH_B({rwb}),
        .WRITE_WIDTH_B({wb}),
        .WRITE_MODE_A("{wma}"),
        .WRITE_MODE_B("{wmb}"),
        .RAM_MODE("{ram_mode}"),
{init_block}
    ) u_ram (
        .CLKARDCLK(clk),
        .CLKBWRCLK(clk),
        .ENARDEN(1'b1),
        .ENBWREN(1'b1),
        .REGCEAREGCE(1'b0),
        .REGCEB(1'b0),
        .RSTRAMARSTRAM(1'b0),
        .RSTRAMB(1'b0),
        .RSTREGARSTREG(1'b0),
        .RSTREGB(1'b0),
        .WEA(4'b0),
        .WEBWE(8'b0),
        .ADDRARDADDR(16'd0),
        .ADDRBWRADDR(16'd0),
        .DIADI(32'd0),
        .DIBDI(32'd0),
        .DIPADIP(4'd0),
        .DIPBDIP(4'd0),
        .DOADO(doa),
        .DOBDO(),
        .DOPADOP(),
        .DOPBDOP(),
        .CASCADEINA(1'b0),
        .CASCADEINB(1'b0),
        .CASCADEOUTA(),
        .CASCADEOUTB(),
        .INJECTDBITERR(1'b0),
        .INJECTSBITERR(1'b0),
        .ECCPARITY(),
        .RDADDRECC(),
        .SBITERR(),
        .DBITERR()
    );
endmodule
"""
    fasm_p, _ = _route_probe_netlist(
        verilog=verilog, top="bram_probe_onehot", work=work, loc=loc, env=env or toolchain_env()
    )
    return {"fasm_path": str(fasm_p), "idx": idx, "y_index": y_index, "parity": parity}


def _f_seg_from_fasm(fasm_path: Path, *, tile: str, key: str) -> str:
    pmap = coefficient_map_from_fasm(fasm_path)
    parity = key.startswith("INITP")
    if parity:
        pidx = int(key.split("_", 1)[1], 16)
        fasm_row = pidx // 2
        seg_start = 0 if (pidx % 2) == 0 else 256
    else:
        idx = int(key.split("_", 1)[1], 16)
        fasm_row = idx // 2
        seg_start = 0 if (idx % 2) == 0 else 256
    keys = _fasm_init_keys(pmap, tile)
    zipped = _zipped_y0_y1_bits(pmap, keys, init_row=fasm_row, parity=parity)
    return "".join(str(b) for b in zipped[seg_start : seg_start + 256][::-1])


def _bram_tile_from_probe_fasm(fasm_path: Path, *, key: str = "INIT_00") -> str:
    pmap = coefficient_map_from_fasm(fasm_path)
    tiles = sorted({lhs.split(".", 1)[0] for lhs in pmap if key.replace("P", "P") in lhs and "BRAM" in lhs})
    if not tiles:
        tiles = sorted({lhs.split(".", 1)[0] for lhs in pmap if "INIT" in lhs and "BRAM" in lhs})
    if not tiles:
        raise ValueError(f"no BRAM tile in probe fasm {fasm_path}")
    return tiles[0]


def build_bram_perm_from_routed_probes(
    *,
    tile: str,
    parent_doc: dict[str, Any],
    pmap: dict[str, str],
    read_width: int,
    depth_words: int,
    store_width: int,
    work: Path,
    key: str = "INIT_00",
    sample_step: int = 1,
    y_start: int | None = None,
    y_end: int | None = None,
    probe_workers: int | None = None,
    env: dict[str, str] | None = None,
    ramb_params: dict[str, str] | None = None,
) -> dict[str, Any]:
    """Full 256-entry perm from routed walking-one Y probes (INIT_xx key)."""
    env = env or toolchain_env()
    loc = bram_ramb36_loc_for_tile(parent_doc, pmap, tile)
    parity = key.startswith("INITP")
    idx = int(key.split("_", 1)[1], 16)
    fasm_row = idx // 2
    seg_start = 0 if (idx % 2) == 0 else 256
    perm: list[int | None] = [None] * 256
    failures: list[dict[str, Any]] = []
    indices = list(range(0, 256, max(1, sample_step)))
    if y_start is not None or y_end is not None:
        lo = 0 if y_start is None else int(y_start)
        hi = 256 if y_end is None else int(y_end)
        indices = [i for i in indices if lo <= i < hi]
    tile_holder: list[str] = [tile]
    if probe_workers is None:
        probe_workers = int(os.environ.get("P64_PROBE_WORKERS", "2"))
    probe_workers = max(1, min(int(probe_workers), len(indices) if indices else 1))

    def _one_probe(y_index: int) -> tuple[int, int | None, dict[str, Any] | None]:
        last_exc: str | None = None
        for attempt in range(3):
            base = work / f"probe_{key}_{y_index:03d}"
            probe_work = base if attempt == 0 else base / f"try_{attempt}"
            try:
                fasm_path = probe_work / "routed.fasm"
                if not fasm_path.is_file():
                    route_bram_y_onehot_probe(
                        idx=idx,
                        y_index=y_index,
                        parity=parity,
                        read_width=read_width,
                        loc=loc,
                        work=probe_work,
                        env=env,
                        ramb_params=ramb_params,
                    )
                if loc is None and tile_holder[0] == tile:
                    try:
                        tile_holder[0] = _bram_tile_from_probe_fasm(fasm_path, key=key)
                    except ValueError:
                        pass
                f_tile = tile if loc else tile_holder[0]
                f_seg = _f_seg_from_fasm(fasm_path, tile=f_tile, key=key)
                ones = [i for i, ch in enumerate(f_seg) if ch == "1"]
                if len(ones) != 1:
                    last_exc = f"fasm_not_onehot ones={len(ones)}"
                    continue
                return y_index, ones[0], None
            except Exception as exc:  # noqa: BLE001
                last_exc = str(exc)[:200]
        return y_index, None, {"y_index": y_index, "reason": last_exc or "probe_failed"}

    workers = min(probe_workers, max(1, len(indices)))
    if workers > 1 and len(indices) > 1:
        from concurrent.futures import ThreadPoolExecutor, as_completed

        with ThreadPoolExecutor(max_workers=workers) as pool:
            futs = [pool.submit(_one_probe, yi) for yi in indices]
            for fut in as_completed(futs):
                yi, fbit, fail = fut.result()
                if fail:
                    failures.append(fail)
                elif fbit is not None:
                    perm[yi] = fbit
    else:
        for y_index in indices:
            yi, fbit, fail = _one_probe(y_index)
            if fail:
                failures.append(fail)
            elif fbit is not None:
                perm[yi] = fbit
    if sample_step == 1 and any(v is None for v in perm):
        missing = sum(1 for v in perm if v is None)
        for _ in range(2):
            for yi in [i for i, v in enumerate(perm) if v is None]:
                _yi, fbit, fail = _one_probe(yi)
                if fbit is not None:
                    perm[yi] = fbit
                elif fail:
                    failures.append(fail)
        missing = sum(1 for v in perm if v is None)
        if missing:
            pass  # receipt records n_failures; do not abort the full arbiter sweep
    return {
        "perm": [int(v) if v is not None else -1 for v in perm],
        "fasm_row": fasm_row,
        "seg_start": seg_start,
        "parity": parity,
        "method": "routed_walking_one_yosys_y",
        "tile": tile,
        "loc": loc,
        "routed_fasm_tile": tile_holder[0],
        "n_probes": len(indices),
        "n_failures": len(failures),
        "failure_sample": failures[:8],
        "sample_step": sample_step,
        "y_start": y_start,
        "y_end": y_end,
        "probe_workers": probe_workers,
    }


def build_bram_calibration_routed_or_synthetic(
    pmap: dict[str, str],
    *,
    parent_doc: dict[str, Any],
    tile: str,
    depth_words: int,
    read_width: int,
    store_width: int,
    work: Path,
    env: dict[str, str] | None = None,
) -> dict[str, Any]:
    """Primary map from routed INIT_00 full walk; other keys from synthetic (validated on sample)."""
    from fpga.matched_v2.reuse.bram_independent_perm import (
        _perm_from_onehot_fasm_probes,
        build_independent_bram_calibration,
    )

    env = env or toolchain_env()
    keys = _fasm_init_keys(pmap, tile)
    routed_init00 = build_bram_perm_from_routed_probes(
        tile=tile,
        parent_doc=parent_doc,
        pmap=pmap,
        read_width=read_width,
        depth_words=depth_words,
        store_width=store_width,
        work=work / "routed_perm_INIT_00",
        key="INIT_00",
        sample_step=1,
        env=env,
    )
    synth_cal = build_independent_bram_calibration(
        pmap,
        tile=tile,
        depth_words=depth_words,
        read_width=read_width,
        store_width=store_width,
        map_source="fasm_onehot_probes_zero_baseline_prjxray_zip",
    )
    synth_perm = synth_cal["perms"]["INIT_00"]["perm"]
    routed_perm = routed_init00["perm"]
    mism = [i for i, (a, b) in enumerate(zip(routed_perm, synth_perm)) if a != b and a >= 0]
    if mism:
        routed_init00["synthetic_mismatch_count"] = len(mism)
        routed_init00["synthetic_mismatch_sample"] = mism[:16]
    else:
        routed_init00["synthetic_agrees_full_INIT_00"] = True
    perms: dict[str, Any] = {
        "INIT_00": {
            "perm": routed_perm,
            "fasm_row": routed_init00["fasm_row"],
            "seg_start": routed_init00["seg_start"],
            "parity": False,
        }
    }
    for idx in range(1, 128):
        k = f"INIT_{idx:02X}"
        spec = _perm_from_onehot_fasm_probes(
            pmap, keys, tile=tile, key=k, depth_words=depth_words, read_width=read_width, store_width=store_width
        )
        if spec:
            perms[k] = spec
    for pidx in range(16):
        k = f"INITP_{pidx:02X}"
        spec = _perm_from_onehot_fasm_probes(
            pmap, keys, tile=tile, key=k, depth_words=depth_words, read_width=read_width, store_width=store_width
        )
        if spec:
            perms[k] = spec
    return {
        **synth_cal,
        "label": "independent_physical",
        "method": "routed_walking_one_INIT_00_plus_zero_baseline_other_keys",
        "map_source": "routed_walking_one_yosys_y_INIT00",
        "routed_init00_report": routed_init00,
        "perms": perms,
    }


def route_lut_init_onehot_probe(
    *,
    init64: int,
    bel: str,
    work: Path,
    env: dict[str, str] | None = None,
) -> Path:
    verilog = f"""module lut_probe_onehot (
    input wire [5:0] i,
    output wire o
);
    (* KEEP *)
    LUT6 #(.INIT(64'h{init64:016x})) u_lut (
        .I0(i[0]), .I1(i[1]), .I2(i[2]), .I3(i[3]), .I4(i[4]), .I5(i[5]), .O(o)
    );
endmodule
"""
    env = env or toolchain_env()
    loc = bel if bel else None
    fasm, _ = _route_probe_netlist(
        verilog=verilog,
        top="lut_probe_onehot",
        work=work,
        loc=loc,
        env=env,
    )
    return fasm


def validate_init_p_pin_perm_routed_sample(
    parent_doc: dict[str, Any],
    parent_fasm: Path,
    *,
    template_entry: dict[str, Any],
    work: Path,
    n_logical_samples: int = 6,
    env: dict[str, str] | None = None,
) -> dict[str, Any]:
    """Walking-one logical INIT routes vs pin_perm predicted FASM (independent of parent INIT)."""
    from fpga.matched_v2.reuse.init_p_lut_pin_perm import (
        pin_map_from_attributes,
        yosys_half_to_fasm_half,
    )
    from fpga.matched_v2.reuse.init_p_prjxray_calib import lhs_for_cell_bel, build_pin_perm_calib

    env = env or toolchain_env()
    fasm_map = coefficient_map_from_fasm(parent_fasm)
    pin_calib, pin_rep = build_pin_perm_calib(parent_doc, fasm_map)
    if pin_calib is None:
        return {"pass": False, "label": "measured_eda", "pin_rep": pin_rep}
    bel = template_entry.get("bel") or ""
    lhs = lhs_for_cell_bel(bel=bel, parent_fasm_map=fasm_map)
    cell = None
    for _m, cn, c in _iter_cells(parent_doc):
        if template_entry.get("cell") in cn:
            cell = c
            break
    if not cell or not bel:
        return {"pass": False, "reason": "no_bel"}
    m6 = pin_map_from_attributes(cell.get("attributes") or {})
    if not m6:
        return {"pass": False, "reason": "no_pin_map"}
    n_log = 1 << m6.n_logical_inputs
    sample_l = [min(i, n_log - 1) for i in [0, 1, 2, 3, n_log // 2, n_log - 1]][:n_logical_samples]
    mismatches = 0
    checks = 0
    from fpga.matched_v2.reuse.init_p_lut_pin_perm import fasm_half_to_yosys_half

    for l_addr in sample_l:
        y6_logical = 1 << l_addr
        init64_logical = (y6_logical & ((1 << 32) - 1)) | ((y6_logical & ((1 << 32) - 1)) << 32)
        probe_work = work / f"lut_probe_{l_addr}"
        fasm_p = route_lut_init_onehot_probe(init64=init64_logical, bel=bel, work=probe_work, env=env)
        pmap = coefficient_map_from_fasm(fasm_p)
        if lhs and lhs in pmap:
            from fpga.matched_v2.reuse.fasm_physical_decode import _parse_fasm_literal

            fasm_val = _parse_fasm_literal(pmap[lhs]) & ((1 << 64) - 1)
            fasm_lo = fasm_val & ((1 << 32) - 1)
            back = fasm_half_to_yosys_half(fasm_lo, m6)
            checks += 1
            if back != y6_logical:
                mismatches += 1
    return {
        "label": "measured_eda",
        "pass": mismatches == 0 and checks > 0,
        "n_checks": checks,
        "n_mismatch": mismatches,
        "bel": bel,
        "lhs": lhs,
        "method": "routed_lut6_walking_one_logical_init",
    }