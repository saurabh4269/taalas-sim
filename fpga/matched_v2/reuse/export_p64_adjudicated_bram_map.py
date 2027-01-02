#!/usr/bin/env python3
"""Export single JSON of adjudicated (learned_greedy_subseq) BRAM perm map + SHA256."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.bound_wp02_routes import bound_t16_attempt_dir  # noqa: E402
from fpga.matched_v2.reuse.bram_fasm_decode import calibrate_bram_yosys_perms  # noqa: E402
from fpga.matched_v2.reuse.bram_p64_full_arbiter import representative_init_keys  # noqa: E402
from fpga.matched_v2.reuse.verified_update_template import extract_template  # noqa: E402

COMMITTED = ROOT / "results/matched_v2/reuse/committed"
DEFAULT_ARB = COMMITTED / "p64_routed_map_arbiter_full.json"


def build_map(*, arbiter_path: Path, seed: int) -> dict:
    arb = json.loads(arbiter_path.read_text())
    parent = bound_t16_attempt_dir("bram", p=64, seed=seed)
    tpl = extract_template(parent, family="bram")
    learned = calibrate_bram_yosys_perms(parent, tpl["entries"])
    perms_out: dict[str, dict] = {}
    for pk in arb.get("per_key") or []:
        tile, key = str(pk["tile"]), str(pk["key"])
        winner = pk.get("winner", "")
        lk = f"{tile}:{key}"
        spec = learned["perms"].get(lk) or learned["perms"].get(key)
        if not spec:
            continue
        perm = spec.get("perm") or []
        perms_out[lk] = {
            "tile": tile,
            "key": key,
            "map_source": "learned_greedy_subseq",
            "arbiter_winner": winner,
            "agree_learned": int((pk.get("probe_counts") or {}).get("agree_learned", 0)),
            "n_probes": int((pk.get("probe_counts") or {}).get("n_probes", pk.get("n_probes", 0))),
            "perm": perm,
            "method": spec.get("method") or learned.get("method"),
        }
    doc = {
        "schema": "p64_adjudicated_bram_map_v1",
        "label": "measured_eda",
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "p": 64,
        "seed": seed,
        "arbiter_receipt": str(arbiter_path.relative_to(ROOT)),
        "arbiter_verdict": arb.get("verdict"),
        "arbiter_complete": arb.get("arbiter_complete"),
        "parent_run": str(parent),
        "learned_calibration_schema": learned.get("schema"),
        "init_keys": representative_init_keys(),
        "consumption_note": (
            "Use this map (not lane self-inverse checks) when encoding/decoding BRAM "
            "INIT literals for independent physical verified update after arbiter closeout."
        ),
        "perms": perms_out,
    }
    return doc


def write_canonical(path: Path, doc: dict) -> str:
    path.parent.mkdir(parents=True, exist_ok=True)
    body = json.dumps(doc, indent=2, sort_keys=True) + "\n"
    path.write_text(body)
    return hashlib.sha256(body.encode()).hexdigest()


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--arbiter", type=Path, default=DEFAULT_ARB)
    ap.add_argument("--out", type=Path, default=COMMITTED / "p64_adjudicated_bram_map.json")
    ap.add_argument("--seed", type=int, default=7)
    args = ap.parse_args()
    doc = build_map(arbiter_path=args.arbiter, seed=args.seed)
    sha = write_canonical(args.out, doc)
    doc["sha256"] = sha
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(f"ADJUDICATED_MAP_SHA256={sha}")
    print(f"cases={len(doc['perms'])} out={args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())