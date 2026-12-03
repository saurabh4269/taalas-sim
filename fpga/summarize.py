#!/usr/bin/env python3
"""results/fpga_<block>.json from runs/fpga/<block>_<dev>/ (nextpnr log+report, time files)."""
import json, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent

def tv(p, key):
    if not p.exists():
        return None
    line = next((l for l in p.read_text().splitlines() if key in l), None)
    return line.split("):")[-1].strip() if line and "Elapsed" in key else (line.split(":")[-1].strip() if line else None)

def main(block, dev):
    d = ROOT / "runs/fpga" / f"{block}_{dev}"
    log = (d / "nextpnr.log").read_text()
    rep = json.loads((d / "report.json").read_text())
    f = list(rep["fmax"].values())[0]
    lut = re.findall(r"Total LUT4s:\s+(\d+)/(\d+)", log)[-1]
    comb = re.findall(r"logic LUTs:\s+(\d+)/", log)[-1]
    carry = re.findall(r"carry LUTs:\s+(\d+)/", log)[-1]
    ff = re.findall(r"TRELLIS_FF:\s+(\d+)/\s*(\d+)", log)[-1]
    io = re.findall(r"TRELLIS_IO:\s+(\d+)/\s*(\d+)", log)[-1]
    out = {
        "block": block, "device": f"LFE5U-{dev.upper()} CABGA{256 if dev!='85k' else 381} speed 6",
        "flow": "yosys synth_ecp5 -> nextpnr-ecp5 0.8 -> ecppack (Project Trellis)",
        "lut4_total": int(lut[0]), "lut4_available": int(lut[1]),
        "lut4_utilization_pct": round(100 * int(lut[0]) / int(lut[1]), 1),
        "lut4_logic": int(comb), "lut4_carry": int(carry),
        "trellis_ff": int(ff[0]), "trellis_ff_available": int(ff[1]),
        "io_used": int(io[0]), "io_available": int(io[1]),
        "dp16kd_used": rep["utilization"]["DP16KD"]["used"],
        "target_mhz": f["constraint"], "fmax_mhz": round(f["achieved"], 2),
        "timing_met_at_target": f["achieved"] >= f["constraint"],
        "bitstream_bytes": int((d / f"{block}.bit").stat().st_size) if (d / f"{block}.bit").exists() else None,
        "yosys_wall": tv(d / "yosys.time", "Elapsed"), "yosys_peak_rss_kb": tv(d / "yosys.time", "Maximum resident set size"),
        "nextpnr_wall": tv(d / "nextpnr.time", "Elapsed"), "nextpnr_peak_rss_kb": tv(d / "nextpnr.time", "Maximum resident set size"),
        "note": "ROM is a constant LUT array (rom_lut); weights = real 64x32 chunk, rolled for larger grids. I/O unconstrained (no board).",
    }
    (ROOT / "results" / f"fpga_{block}.json").write_text(json.dumps(out, indent=2) + "\n")
    print(json.dumps(out))

main(sys.argv[1], sys.argv[2])
