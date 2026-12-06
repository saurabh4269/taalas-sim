"""Pull per-iteration time and overuse out of a nextpnr log.

Fields the log does not contain stay null. This does not invent them.
"""

from __future__ import annotations

import re

ITER = re.compile(
    r"iter(?:ation)?\s+(\d+).*?([0-9]+(?:\.[0-9]+)?)\s*s",
    re.IGNORECASE,
)
ITER_BARE = re.compile(r"(?:Router\d*|router).*iter(?:ation)?\s+(\d+)", re.IGNORECASE)
OVER = re.compile(r"([0-9][0-9,]*)\s+(?:wires?\s+)?overused", re.IGNORECASE)
CLASS = re.compile(r"(?:net[- ]class|wire[- ]type)\s*[:=]?\s*(\S+).*?([0-9][0-9,]*)", re.IGNORECASE)
FROM_TO = re.compile(r"From\s+(\S+)\s+to\s+(\S+)", re.IGNORECASE)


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
