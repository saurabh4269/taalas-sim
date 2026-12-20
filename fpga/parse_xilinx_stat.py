#!/usr/bin/env python3
"""Summarize a Yosys synth_xilinx log.

Yosys 0.33 prints `Number of cells:` and then `NAME count`.
Yosys 0.62 prints count columns and then the cell name, and never prints
`Number of cells:`. A parser that only accepts the 0.33 line leaves every
total at 0 and `fits_lut` null. This reads, in order:

1. `stat.json` from `stat -json` (design.num_cells_by_type; counts may be
   ints or {"count": "..."} objects)
2. the last legacy `Number of cells` block
3. the 0.62 column table, last occurrence of each cell (the design rollup
   is printed last)
"""
import json
import re
import sys
from pathlib import Path

CELL_RE = re.compile(
    r"^(?:LUT[1-6](?:_2)?|FD[A-Z0-9]+|RAMB(?:18|36)E1|DSP48E1|"
    r"RAM(?:32|64|128|256|512)X1[DS]|RAM32M|RAM64M|"
    r"SRL(?:16E|C32E)|CARRY4|MUXF[78]|BUFG|INV|IBUF|OBUF|OBUFT|IOBUF)$"
)
LUT_CELLS = ("LUT1", "LUT2", "LUT3", "LUT4", "LUT5", "LUT6", "LUT6_2")
NOTE = (
    "LUT6_2 is one LUT6 site (O5 and O6). 20480 of them are the weight ROM, "
    "32 ternary weights each. MUXF7/MUXF8 are slice muxes, not extra LUT sites, "
    "and they constrain packing. This is not a placed design and not an fmax."
)


def _keep(name, count):
    return CELL_RE.match(name) is not None and count >= 0


def cells_from_legacy(text):
    blocks = []
    cur = None
    for line in text.splitlines():
        if re.search(r"Number of cells:\s+\d+", line):
            cur = {}
            blocks.append(cur)
            continue
        if cur is None:
            continue
        m = re.match(r"\s{2,}(\S+)\s+(\d+)\s*$", line)
        if m and _keep(m.group(1), int(m.group(2))):
            cur[m.group(1)] = int(m.group(2))
        elif line.strip() and not line[:1].isspace():
            cur = None
    for block in reversed(blocks):
        if block:
            return block, "text-0.33"
    return {}, None


def cells_from_columns(text):
    """Count is the first integer. Later numeric columns are skipped."""
    found = {}
    for line in text.splitlines():
        m = re.match(r"^\s+(\d+)\b(.*)$", line)
        if not m:
            continue
        count = int(m.group(1))
        parts = m.group(2).split()
        while parts and re.fullmatch(r"\d+(?:\.\d+)?|-", parts[0]):
            parts.pop(0)
        if len(parts) == 1 and _keep(parts[0], count):
            found[parts[0]] = count
    if found:
        return found, "text-0.62"
    return {}, None


def _as_count(value):
    if isinstance(value, bool):
        return None
    if isinstance(value, int):
        return value
    if isinstance(value, float):
        return int(value)
    if isinstance(value, str):
        try:
            return int(float(value))
        except ValueError:
            return None
    if isinstance(value, dict):
        raw = value.get("count", value.get("local_count"))
        return _as_count(raw)
    return None


def _flatten(raw):
    cells = {}
    if not isinstance(raw, dict):
        return cells
    for name, value in raw.items():
        count = _as_count(value)
        if count is None or not _keep(name, count):
            continue
        cells[name] = count
    return cells


def cells_from_json(obj):
    if not isinstance(obj, dict):
        return {}, None
    design = obj.get("design")
    if isinstance(design, dict):
        cells = _flatten(design.get("num_cells_by_type"))
        if cells:
            return cells, "stat-json"
    best, best_n = {}, -1
    modules = obj.get("modules")
    if isinstance(modules, dict):
        for mod in modules.values():
            if not isinstance(mod, dict):
                continue
            cells = _flatten(mod.get("num_cells_by_type"))
            n = sum(cells.values())
            if n > best_n:
                best, best_n = cells, n
    if best:
        return best, "stat-json"
    return {}, None


def yosys_version(text):
    found = re.findall(r"Yosys (\d+\.\d+)", text)
    return found[-1] if found else "unknown"


def _json_matches_log(out):
    """stat.json is written just before yosys closes yosys.log. A file left
    over from an older run is hours older and must not override the log."""
    stat_json = out / "stat.json"
    log = out / "yosys.log"
    if not stat_json.is_file() or not log.is_file():
        return False
    delta = log.stat().st_mtime - stat_json.stat().st_mtime
    return -60 <= delta <= 7200


def check_netlist(path):
    """A Yosys write_json that dies mid-buffer still exits 0. Reject that file."""
    p = Path(path)
    if not p.is_file():
        return False, f"{p} is missing"
    size = p.stat().st_size
    if size < 2:
        return False, f"{p} is empty ({size} bytes)"
    with p.open("rb") as f:
        if f.read(1) != b"{":
            return False, f"{p} does not start with '{{'"
        f.seek(max(0, size - 4096))
        tail = f.read().rstrip()
    if not tail.endswith(b"}"):
        end = tail[-24:]
        return False, (
            f"{p} is truncated ({size} bytes, ends with {end!r}, "
            "not a closing brace)"
        )
    try:
        with p.open() as f:
            json.load(f)
    except json.JSONDecodeError as exc:
        return False, f"{p} is not valid JSON ({exc})"
    return True, f"{p} ok ({size} bytes)"


def load_cells(out):
    out = Path(out)
    stat_json = out / "stat.json"
    if stat_json.is_file() and stat_json.stat().st_size > 0 and _json_matches_log(out):
        try:
            obj = json.loads(stat_json.read_text(errors="replace"))
        except json.JSONDecodeError:
            obj = None
        cells, how = cells_from_json(obj)
        if cells:
            return cells, how
    log = (out / "yosys.log").read_text(errors="replace")
    cells, how = cells_from_legacy(log)
    if cells:
        return cells, how
    return cells_from_columns(log)


def summarize(out, dest, top_hint=None, pad_hint=None):
    out = Path(out)
    log_path = out / "yosys.log"
    if not log_path.is_file():
        raise SystemExit(f"no {log_path} to summarize")
    log = log_path.read_text(errors="replace")
    cells, how = load_cells(out)
    ver = yosys_version(log)
    if top_hint:
        top = top_hint
    elif "chip_top_fpga_io" in log:
        top = "chip_top_fpga_io"
    else:
        top = "chip_top_fpga"
    if pad_hint == "iopad":
        noiopad = False
    elif pad_hint == "noiopad":
        noiopad = True
    else:
        noiopad = top != "chip_top_fpga_io"
    lut = sum(cells.get(n, 0) for n in LUT_CELLS)
    if lut == 0:
        raise SystemExit(
            "stat parser found no LUT cells "
            f"(source {how or 'none'}, yosys {ver}). "
            "Refusing to write a zero summary."
        )
    ff = sum(v for k, v in cells.items() if k.startswith("FD"))
    bram36 = cells.get("RAMB36E1", 0)
    bram18 = cells.get("RAMB18E1", 0)
    time_txt = (out / "yosys.time").read_text(errors="replace") if (out / "yosys.time").is_file() else ""
    wall = rss = None
    mw = re.search(r"Elapsed \(wall clock\) time \(.*\):\s+(\S+)", time_txt)
    mr = re.search(r"Maximum resident set size \(kbytes\):\s*(\d+)", time_txt)
    if mw:
        wall = mw.group(1)
    if mr:
        rss = int(mr.group(1))
    published = ver == "0.33" and top == "chip_top_fpga" and noiopad
    if published:
        flow = "yosys 0.33 synth_xilinx -family xc7 -noiopad (synthesis only, no bitstream, no fmax)"
    else:
        flag = " -noiopad" if noiopad else ""
        flow = (
            f"yosys {ver} synth_xilinx -family xc7{flag} top {top} "
            "(IO buffers on; synthesis for place-and-route; no fmax until nextpnr finishes)"
            if not noiopad
            else f"yosys {ver} synth_xilinx -family xc7 -noiopad top {top} "
            "(synthesis only, no bitstream, no fmax)"
        )
    row = {
        "device": "xc7a200t",
        "device_lut": 134600,
        "device_ff": 269200,
        "device_bram36": 365,
        "device_dsp": 740,
        "device_capacity": "XC7A200T datasheet counts, not a measurement of this run",
        "flow": flow,
        "yosys_wall": wall,
        "yosys_peak_rss_kb": rss,
        "cells_total": sum(cells.values()),
        "lut_sites": lut,
        "lut6_2": cells.get("LUT6_2", 0),
        "ff": ff,
        "bram36": bram36,
        "bram18": bram18,
        "bram36_equiv": bram36 + bram18 / 2,
        "dsp": cells.get("DSP48E1", 0),
        "carry4": cells.get("CARRY4", 0),
        "muxf7": cells.get("MUXF7", 0),
        "muxf8": cells.get("MUXF8", 0),
        "cells": cells,
        "fits_lut": lut <= 134600,
        "note": NOTE,
    }
    if not published:
        row["yosys"] = ver
        row["top"] = top
        row["iopad"] = not noiopad
        row["parse"] = how
    dest = Path(dest)
    dest.write_text(json.dumps(row, indent=2) + "\n")
    print(json.dumps({
        "lut_sites": row["lut_sites"],
        "lut6_2": row["lut6_2"],
        "ff": row["ff"],
        "bram36_equiv": row["bram36_equiv"],
        "fits_lut": row["fits_lut"],
        "parse": how,
        "yosys": ver,
        "top": top,
    }, indent=2))
    return row


def _self_test():
    legacy = """
   Number of cells:                  3
     LUT2                            1
     FDRE                            4
=== other ===
   Number of cells:                  9
     LUT6                            10
     LUT6_2                          2
     FDRE                            7
     RAMB36E1                        3
     RAMB18E1                        1
End of script.
Yosys 0.33 (git sha1 abc)
"""
    cells, how = cells_from_legacy(legacy)
    assert how == "text-0.33", how
    assert cells["LUT6"] == 10 and cells["LUT6_2"] == 2 and cells["FDRE"] == 7, cells
    assert "LUT2" not in cells

    # Yosys 0.62 print_log_line, no "Number of cells". An earlier module
    # section must not win over the later design rollup.
    columns = """
=== wmacro_000 ===

       1   LUT6_2

=== design hierarchy ===

      10   LUT6
       2   LUT6_2
       7   FDRE
       3   RAMB36E1
       1   RAMB18E1
       4   DSP48E1
     100   cells

Yosys 0.62 (git sha1 def)
"""
    empty, _ = cells_from_legacy(columns)
    assert empty == {}, empty
    cells, how = cells_from_columns(columns)
    assert how == "text-0.62", how
    assert cells == {
        "LUT6": 10, "LUT6_2": 2, "FDRE": 7,
        "RAMB36E1": 3, "RAMB18E1": 1, "DSP48E1": 4,
    }, cells
    # Two count columns: global then local. The first number is the count.
    wide = "    60593    60593  LUT6\n       4     1.5  FDRE\n"
    cells, _ = cells_from_columns(wide)
    assert cells["LUT6"] == 60593 and cells["FDRE"] == 4, cells

    obj = {
        "design": {
            "num_cells_by_type": {
                "LUT6": {"count": "10", "area": "0", "local_count": "10", "local_area": "0"},
                "LUT6_2": 2,
                "wmacro_000": 1,
                "FDRE": "7",
            }
        }
    }
    cells, how = cells_from_json(obj)
    assert how == "stat-json"
    assert cells == {"LUT6": 10, "LUT6_2": 2, "FDRE": 7}, cells

    log = Path("runs/fpga/full/yosys.log")
    if not log.is_file():
        log = Path(__file__).resolve().parents[1] / "runs/fpga/full/yosys.log"
    if log.is_file():
        text = log.read_text(errors="replace")
        cells, how = cells_from_legacy(text)
        assert how == "text-0.33", how
        lut = sum(cells.get(n, 0) for n in LUT_CELLS)
        ff = sum(v for k, v in cells.items() if k.startswith("FD"))
        assert lut == 124966, lut
        assert cells.get("LUT6_2") == 20480
        assert ff == 53720, ff
        assert cells.get("RAMB36E1") == 164 and cells.get("RAMB18E1") == 13
        assert yosys_version(text) == "0.33"
        published = Path(__file__).resolve().parents[1] / "results/fpga_full_synth.json"
        if published.is_file():
            got = summarize(log.parent, Path("/tmp/fpga_full_synth_check.json"))
            want = json.loads(published.read_text())
            assert got == want, "0.33 summary drifted from results/fpga_full_synth.json"

    ok_path = Path("/tmp/netlist_ok.json")
    bad_path = Path("/tmp/netlist_bad.json")
    ok_path.write_text('{"modules": {"t": {}}}\n')
    # Same shape as the 00:30 IST chip.json: cut off inside a string, size a
    # multiple of the 4096-byte stdio buffer only when the writer stops there.
    bad_path.write_text('{"modules": {"t": {"attributes": {"src": "lut_map.v:1')
    ok, msg = check_netlist(ok_path)
    assert ok, msg
    ok, msg = check_netlist(bad_path)
    assert not ok and "truncated" in msg, msg
    ok, msg = check_netlist(Path("/tmp/netlist_missing.json"))
    assert not ok and "missing" in msg, msg
    pack_log = Path("/tmp/pack_util_sample.log")
    pack_out = Path("/tmp/pack_util_sample.json")
    pack_log.write_text(
        "Info: split 4 LUT6_2 cell(s) into LUT5/LUT6 pairs\n"
        "Info:    Duplicated 2 shared LUTs driving carry S inputs.\n"
        "Info: Device utilisation:\n"
        "Info: \t       SLICE_LUTX:     100/  200    50%\n"
    )
    assert parse_pack_log(pack_log, pack_out) == 0
    got = json.loads(pack_out.read_text())
    assert got["slice_lutx_used"] == 100 and got["under_100"] is True
    assert got["lut6_2_split"] == 4 and got["carry_luts_duplicated"] == 2
    pack_log.write_text("Info: \t       SLICE_LUTX:  281221/134600   208%\n")
    assert parse_pack_log(pack_log, pack_out) == 3
    pack_log.write_text("no utilisation here\n")
    assert parse_pack_log(pack_log, pack_out) == 1
    print("parse_xilinx_stat self-test ok")


_SLICE_LUTX = re.compile(r"SLICE_LUTX:\s*(\d+)\s*/\s*(\d+)")
_LUT6_2_SPLIT = re.compile(r"split (\d+) LUT6_2")
_CARRY_DUP = re.compile(r"Duplicated (\d+) shared LUTs driving carry S")


def parse_pack_log(log_path, dest):
    """Read nextpnr's utilisation. Return 0 under the part, 3 at/over, 1 if missing."""
    text = Path(log_path).read_text(errors="replace")
    last = None
    for last in _SLICE_LUTX.finditer(text):
        pass
    if last is None:
        print(f"no SLICE_LUTX line in {log_path}")
        return 1
    used = int(last.group(1))
    avail = int(last.group(2))
    splits = [int(m.group(1)) for m in _LUT6_2_SPLIT.finditer(text)]
    dups = [int(m.group(1)) for m in _CARRY_DUP.finditer(text)]
    pct = round(100.0 * used / avail, 1) if avail else None
    under = used < avail
    doc = {
        "tool": "nextpnr-xilinx",
        "source": str(log_path),
        "slice_lutx_used": used,
        "slice_lutx_avail": avail,
        "slice_lutx_pct": pct,
        "under_100": under,
        "lut6_2_split": splits[-1] if splits else None,
        "carry_luts_duplicated": dups[-1] if dups else None,
        "note": "Pack only. Place only when slice_lutx_used is under slice_lutx_avail.",
    }
    Path(dest).write_text(json.dumps(doc, indent=2) + "\n")
    print(
        f"SLICE_LUTX {used} / {avail} ({pct}%). "
        + ("under 100%; do not place in this command" if under else "not under 100%; do not place")
    )
    return 0 if under else 3


def main(argv):
    if len(argv) >= 2 and argv[1] == "--self-test":
        _self_test()
        return 0
    if len(argv) >= 4 and argv[1] == "--pack-log":
        return parse_pack_log(argv[2], argv[3])
    if len(argv) >= 3 and argv[1] == "--check-netlist":
        ok, msg = check_netlist(argv[2])
        print(msg)
        return 0 if ok else 1
    if len(argv) < 3:
        raise SystemExit("usage: parse_xilinx_stat.py OUT DEST [top] [iopad|noiopad]")
    top = argv[3] if len(argv) > 3 and argv[3] not in ("-", "") else None
    pad = argv[4] if len(argv) > 4 and argv[4] not in ("-", "") else None
    summarize(argv[1], argv[2], top, pad)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
