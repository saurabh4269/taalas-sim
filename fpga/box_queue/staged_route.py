"""Prepare staged nextpnr route inputs from a validated placement parent (S0 §10.7)."""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path
from typing import Any


def _sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def drop_saved_router(obj: Any) -> None:
    if not isinstance(obj, dict):
        return
    settings = obj.get("settings")
    if isinstance(settings, dict):
        settings.pop("router", None)
    modules = obj.get("modules")
    if isinstance(modules, dict):
        for module in modules.values():
            drop_saved_router(module)


def prepare_route_input(
    placed_json: Path,
    route_json: Path,
    *,
    expect_bel: bool = True,
) -> dict[str, Any]:
    placed_json = Path(placed_json)
    route_json = Path(route_json)
    if not placed_json.is_file():
        raise FileNotFoundError(f"missing placement parent {placed_json}")
    with placed_json.open(encoding="utf-8") as f:
        design = json.load(f)
    if expect_bel:
        raw = placed_json.read_text(encoding="utf-8", errors="replace")
        if "NEXTPNR_BEL" not in raw:
            raise ValueError(f"{placed_json} has no NEXTPNR_BEL; not a placed netlist")
    drop_saved_router(design)
    route_json.parent.mkdir(parents=True, exist_ok=True)
    with route_json.open("w", encoding="utf-8") as f:
        json.dump(design, f)
        f.write("\n")
    return {
        "placement_parent": str(placed_json),
        "placement_parent_sha256": _sha256_file(placed_json),
        "route_input": str(route_json),
        "route_input_sha256": _sha256_file(route_json),
        "router_setting_stripped": True,
    }


def main(argv: list[str] | None = None) -> int:
    argv = argv if argv is not None else sys.argv[1:]
    if len(argv) != 2:
        print("usage: staged_route.py PLACED.json ROUTE_IN.json", file=sys.stderr)
        return 2
    meta = prepare_route_input(Path(argv[0]), Path(argv[1]))
    print(json.dumps(meta, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())