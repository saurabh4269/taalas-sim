"""Clock period ↔ MHz and OOC constraint generation (S0 §10.7)."""

from __future__ import annotations

import re
from pathlib import Path


def target_mhz_from_period_ns(period_ns: float) -> float:
    if period_ns <= 0:
        raise ValueError(f"clock period must be finite and positive, got {period_ns!r}")
    return 1000.0 / float(period_ns)


def period_ns_from_target_mhz(target_mhz: float) -> float:
    if target_mhz <= 0:
        raise ValueError(f"target MHz must be finite and positive, got {target_mhz!r}")
    return 1000.0 / float(target_mhz)


_CLOCK_LINE = re.compile(
    r"^create_clock\s+-period\s+[\d.]+\s+(\[get_ports\s+[^\]]+\])\s*$",
    re.MULTILINE,
)

# Xilinx/SDC create_clock -period is in nanoseconds (not seconds).
_MIN_PERIOD_NS = 0.1


def format_period_ns_for_xdc(period_ns: float) -> str:
    if period_ns < _MIN_PERIOD_NS:
        raise ValueError(
            f"clock period {period_ns} ns is below {_MIN_PERIOD_NS} ns; "
            "refusing to emit seconds-scale or bogus XDC"
        )
    text = f"{float(period_ns):.3f}"
    if "." in text:
        text = text.rstrip("0").rstrip(".")
    return text


def period_ns_from_xdc_line(text: str) -> float | None:
    m = re.search(r"create_clock\s+-period\s+([\d.]+)", text)
    if not m:
        return None
    return float(m.group(1))


def write_ooc_xdc(
    *,
    template: Path,
    dest: Path,
    period_ns: float,
    clock_port: str = "clk",
) -> dict[str, float]:
    """Copy pin constraints from *template*; set clock period from manifest."""
    text = Path(template).read_text(encoding="utf-8")
    period_fmt = format_period_ns_for_xdc(period_ns)
    port_pat = rf"\[get_ports\s+{re.escape(clock_port)}\s*\]"
    new_line = f"create_clock -period {period_fmt} [get_ports {clock_port}]"
    if re.search(port_pat, text):
        text = re.sub(
            r"create_clock\s+-period\s+[\d.]+\s+\[get_ports\s+" + re.escape(clock_port) + r"\s*\]",
            new_line,
            text,
            count=1,
        )
    elif _CLOCK_LINE.search(text):
        text = _CLOCK_LINE.sub(new_line, text, count=1)
    else:
        raise ValueError(f"no create_clock for {clock_port!r} in {template}")
    dest = Path(dest)
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(text, encoding="utf-8")
    mhz = target_mhz_from_period_ns(period_ns)
    return {"period_ns": float(period_ns), "target_mhz": mhz}


def nextpnr_freq_arg(period_ns: float) -> str:
    """nextpnr-xilinx --freq expects megahertz (string)."""
    mhz = target_mhz_from_period_ns(period_ns)
    # Keep enough precision for 10 ns → 100 MHz exactly.
    if abs(mhz - round(mhz)) < 1e-9:
        return str(int(round(mhz)))
    return f"{mhz:.6f}".rstrip("0").rstrip(".")


def main() -> None:
    import argparse
    import json
    import sys

    ap = argparse.ArgumentParser()
    ap.add_argument("--template", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--period-ns", type=float, required=True)
    args = ap.parse_args()
    meta = write_ooc_xdc(template=args.template, dest=args.out, period_ns=args.period_ns)
    json.dump(meta, sys.stdout)
    sys.stdout.write("\n")


if __name__ == "__main__":
    main()