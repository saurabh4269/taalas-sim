"""Pull routing progress, legality and timing evidence out of a nextpnr log.

Fields the log does not contain stay null. This does not invent them.
"""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any

ITER = re.compile(
    r"iter(?:ation)?\s+(\d+).*?([0-9]+(?:\.[0-9]+)?)\s*s",
    re.IGNORECASE,
)
ITER_BARE = re.compile(r"(?:Router\d*|router).*iter(?:ation)?\s+(\d+)", re.IGNORECASE)
OVER = re.compile(r"([0-9][0-9,]*)\s+(?:wires?\s+)?overused", re.IGNORECASE)
CLASS = re.compile(r"(?:net[- ]class|wire[- ]type)\s*[:=]?\s*(\S+).*?([0-9][0-9,]*)", re.IGNORECASE)
FROM_TO = re.compile(r"From\s+(\S+)\s+to\s+(\S+)", re.IGNORECASE)

# Router2 progress: iter=9 wires=62845 overused=0 overuse=0 archfail=0
ROUTER2 = re.compile(
    r"iter=(\d+)\s+wires=(\d+)\s+overused=(\d+)\s+overuse=(\d+)\s+archfail=(\d+)",
    re.IGNORECASE,
)
ROUTING_COMPLETE = re.compile(r"Routing complete\.", re.IGNORECASE)
POST_ROUTE_LEGAL = re.compile(r"Running post-routing legalisation", re.IGNORECASE)
PROGRAM_OK = re.compile(r"Program finished normally\.", re.IGNORECASE)
CLK_FMAX = re.compile(
    r"Max frequency for clock '([^']+)':\s*([\d.]+)\s*MHz\s*\((PASS|FAIL)\s+at\s+([\d.inf]+)\s*MHz\)",
    re.IGNORECASE,
)
BARE_FMAX = re.compile(r"Max frequency:\s*([\d.]+)\s*MHz(?:\s*\((PASS|FAIL))?", re.IGNORECASE)
PLACEMENT_ONLY = re.compile(r"--no-route|placing only|STAGE=place", re.IGNORECASE)
ROUTER_LINE = re.compile(r"Running router(\d*)", re.IGNORECASE)


def _int(text: str) -> int:
    return int(text.replace(",", ""))


def parse(text: str) -> dict:
    iterations = []
    pending_iter = None
    pending_seconds = None
    for line in text.splitlines():
        timed = ITER.search(line)
        bare = ITER_BARE.search(line)
        if timed:
            pending_iter = int(timed.group(1))
            pending_seconds = float(timed.group(2))
        elif bare:
            pending_iter = int(bare.group(1))
            pending_seconds = None
        over = OVER.search(line)
        if over and pending_iter is not None:
            iterations.append(
                {
                    "iteration": pending_iter,
                    "seconds": pending_seconds,
                    "overused_wires": _int(over.group(1)),
                }
            )
            pending_iter = None
            pending_seconds = None
    classes = []
    for match in CLASS.finditer(text):
        classes.append({"net_class": match.group(1).strip(",:"), "count": _int(match.group(2))})
    ends = FROM_TO.search(text)
    return {
        "iterations": iterations,
        "net_class": classes or None,
        "critical_path_from": ends.group(1) if ends else None,
        "critical_path_to": ends.group(2) if ends else None,
        "note": "null fields were not in the log",
    }


def _clock_reports(text: str, *, target_mhz: float | None = None) -> list[dict[str, Any]]:
    reports: list[dict[str, Any]] = []
    for m in CLK_FMAX.finditer(text):
        constraint_raw = m.group(4)
        constraint_mhz = None if constraint_raw.lower() == "inf" else float(constraint_raw)
        timing_met = m.group(3).upper() == "PASS"
        reported = float(m.group(2))
        if constraint_mhz is None and target_mhz is not None:
            # Seconds-scale XDC used to yield FAIL at inf MHz; recover using manifest target.
            constraint_mhz = float(target_mhz)
            if m.group(3).upper() == "FAIL":
                timing_met = reported >= constraint_mhz
            elif m.group(3).upper() == "PASS":
                timing_met = True
        elif constraint_mhz is None and m.group(3).upper() == "FAIL":
            timing_met = None
        reports.append(
            {
                "clock_id": m.group(1),
                "reported_fmax_mhz": float(m.group(2)),
                "timing_met": timing_met,
                "constraint_mhz": constraint_mhz,
                "report_kind": "per_clock",
            }
        )
    if not reports:
        for m in BARE_FMAX.finditer(text):
            reports.append(
                {
                    "clock_id": None,
                    "reported_fmax_mhz": float(m.group(1)),
                    "timing_met": (m.group(2) or "").upper() == "PASS" if m.group(2) else None,
                    "constraint_mhz": None,
                    "report_kind": "bare",
                }
            )
    return reports


def analyze_nextpnr_log(
    text: str,
    *,
    target_mhz: float | None = None,
    routed_json_path: Path | None = None,
    exit_code: int | None = None,
) -> dict[str, Any]:
    """Classify route completion, legality and timing from log + artifacts."""
    router2_iters = []
    last_r2 = None
    for m in ROUTER2.finditer(text):
        row = {
            "iteration": int(m.group(1)),
            "wires": int(m.group(2)),
            "overused": int(m.group(3)),
            "overuse": int(m.group(4)),
            "archfail": int(m.group(5)),
        }
        router2_iters.append(row)
        last_r2 = row

    route_completed = bool(
        PROGRAM_OK.search(text)
        and (ROUTING_COMPLETE.search(text) or POST_ROUTE_LEGAL.search(text))
    )
    # Placement-only runs may still say "Program finished normally" without route.
    if PLACEMENT_ONLY.search(text) and not ROUTING_COMPLETE.search(text):
        route_completed = False

    running_router = bool(ROUTER_LINE.search(text))
    if running_router and not route_completed and last_r2 is None:
        route_completed = False

    wire_overuse = None
    arch_failures = None
    if last_r2 is not None:
        wire_overuse = last_r2["overuse"]
        arch_failures = last_r2["archfail"]
    elif route_completed:
        # Fall back to overused-wire iteration table.
        iters = parse(text)["iterations"]
        if iters:
            wire_overuse = iters[-1]["overused_wires"]

    route_legal: bool | None = None
    if route_completed:
        if wire_overuse is not None and arch_failures is not None:
            route_legal = wire_overuse == 0 and arch_failures == 0
        elif wire_overuse is not None:
            route_legal = wire_overuse == 0

    clocks = _clock_reports(text, target_mhz=target_mhz)
    preroute_fmax = clocks[0]["reported_fmax_mhz"] if clocks else None
    routed_fmax = clocks[-1]["reported_fmax_mhz"] if clocks else None
    timing_met: bool | None = None
    if route_completed and clocks:
        # Use the last report (typically post-route).
        last = clocks[-1]
        if last.get("timing_met") is not None:
            timing_met = bool(last["timing_met"])
        elif target_mhz is not None and last.get("reported_fmax_mhz") is not None:
            timing_met = last["reported_fmax_mhz"] >= target_mhz

    routed_json_present = routed_json_path is not None and Path(routed_json_path).is_file()
    if route_completed and not routed_json_present:
        route_completed = False
        route_legal = None
    if (
        not route_completed
        and PROGRAM_OK.search(text)
        and routed_json_present
        and POST_ROUTE_LEGAL.search(text)
    ):
        route_completed = True

    failure_class: str | None = None
    if not route_completed:
        if ROUTING_COMPLETE.search(text) and not PROGRAM_OK.search(text):
            failure_class = "route_interrupted"
        elif running_router or router2_iters:
            failure_class = "route_interrupted"
        elif PLACEMENT_ONLY.search(text):
            failure_class = "placement_only"
        elif exit_code not in (None, 0):
            failure_class = "routing_failure"
    elif route_legal is False:
        failure_class = "illegal_route"
    elif timing_met is False:
        failure_class = "timing_miss"
    elif timing_met is None and route_completed:
        failure_class = "timing_unverified"

    return {
        "route_completed": route_completed,
        "route_legal": route_legal,
        "timing_met": timing_met if route_completed else None,
        "timing_constraint_mhz": target_mhz,
        "preroute_fmax_mhz": preroute_fmax,
        "routed_fmax_mhz": routed_fmax if route_completed else None,
        "timing_evidence": "nextpnr_timed" if route_completed and clocks else "unverified",
        "wire_overuse": wire_overuse,
        "architecture_failures": arch_failures,
        "router2_final": last_r2,
        "router2_iterations": router2_iters or None,
        "clocks": clocks or None,
        "failure_class": failure_class,
        "raw_exit_code": exit_code,
        "routed_json_present": routed_json_present,
        "placement_only": bool(PLACEMENT_ONLY.search(text) and not ROUTING_COMPLETE.search(text)),
    }


def load_routed_overutilized(path: Path) -> int | None:
    try:
        obj = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return None
    val = obj.get("overutilized")
    if val is None:
        return None
    try:
        return int(val)
    except (TypeError, ValueError):
        return None


def analyze_nextpnr_files(
    log_path: Path,
    *,
    target_mhz: float | None = None,
    routed_json: Path | None = None,
    exit_code: int | None = None,
) -> dict[str, Any]:
    text = Path(log_path).read_text(encoding="utf-8", errors="replace")
    out = analyze_nextpnr_log(
        text,
        target_mhz=target_mhz,
        routed_json_path=routed_json,
        exit_code=exit_code,
    )
    if routed_json and out.get("wire_overuse") is None:
        ou = load_routed_overutilized(routed_json)
        if ou is not None:
            out["wire_overuse"] = ou
            if out.get("route_completed"):
                out["route_legal"] = ou == 0
    return out