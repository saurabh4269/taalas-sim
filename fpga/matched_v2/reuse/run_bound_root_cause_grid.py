#!/usr/bin/env python3
"""Root-cause grid on bound WP02 T16 parents (0a5d430) × cross-stream donors."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.bound_wp02_routes import (  # noqa: E402
    BOUND_ROOT,
    acceptance_sha,
    bound_t16_attempt_dir,
)
from fpga.matched_v2.reuse.root_cause_cross_stream import evaluate_family  # noqa: E402
from fpga.matched_v2.reuse.wp03_runner import (  # noqa: E402
    WP02_ACCEPTANCE_SHA,
    attempt_dir_for,
    run_wp03_single,
)
from fpga.matched_v2.generator.images import REARRANGED_SYNTHETIC_IMAGE_ID  # noqa: E402

RESULTS = ROOT / "results" / "matched_v2" / "reuse"
COMMITTED = RESULTS / "committed"

GRID_P = (8, 64)
GRID_SEEDS = (7, 13, 29)
GRID_FAMILIES = ("bram", "lutram", "init_p", "init_s", "logic")
GRID_TARGETS = ("B2Q", REARRANGED_SYNTHETIC_IMAGE_ID)


def _sha256_prefix(path: Path) -> str | None:
    if not path.is_file():
        return None
    return hashlib.sha256(path.read_bytes()).hexdigest()[:16]


def _compact_row(ev: dict[str, Any]) -> dict[str, Any]:
    pf = ev.get("placement_fasm") or {}
    phys = ev.get("physical_fasm_reuse") or {}
    synth = ev.get("synth_struct") or {}
    return {
        "p": ev.get("p"),
        "seed": ev.get("seed"),
        "family": ev.get("family"),
        "target": ev.get("target_image"),
        "status": ev.get("status"),
        "parent_missing": ev.get("parent_missing", False),
        "donor_missing": ev.get("donor_missing", False),
        "bel_jaccard": pf.get("bel_binding_jaccard"),
        "pip_jaccard": pf.get("pip_set_jaccard"),
        "noninit_fasm_symdiff_parent_vs_patched": phys.get("noninit_fasm_symdiff_parent_vs_patched"),
        "trit_mismatch_16384_fasm_decode": phys.get("trit_mismatch_16384_fasm_decode"),
        "synth_fingerprint_match_excl_init": synth.get("fingerprints_match_excl_init"),
        "synth_verdict": synth.get("verdict"),
        "in_place_reuse_ok": ev.get("in_place_reuse_ok"),
        "parent_run": ev.get("parent_run"),
        "donor_run": ev.get("donor_run"),
    }


def _ensure_parent(family: str, *, p: int, seed: int, bootstrap: bool) -> tuple[Path, bool]:
    adir = bound_t16_attempt_dir(family, p=p, seed=seed)
    if (adir / "routed.json").is_file():
        return adir, False
    if not bootstrap:
        return adir, True
    os.environ.pop("MATCHED_SYNTH_PROFILE", None)
    run_wp03_single(
        image_id="T16",
        family=family,
        out_root=BOUND_ROOT / family,
        attempt_id=f"bound_wp02_t16_{family}_s{seed}",
        candidate_label=f"WP02 bound T16 grid @ {WP02_ACCEPTANCE_SHA[:12]}",
        p=p,
        seed=seed,
        source_sha=WP02_ACCEPTANCE_SHA,
    )
    return adir, not (adir / "routed.json").is_file()


def _ensure_donor(
    family: str,
    target: str,
    *,
    p: int,
    seed: int,
    run_routes: bool,
) -> tuple[Path, bool]:
    slug = "rearranged_synthetic" if target == REARRANGED_SYNTHETIC_IMAGE_ID else target.lower()
    donor_root = RESULTS / "eda_stream_targets" / family
    attempt = f"ext2_target_{slug}_s{seed}"
    adir = attempt_dir_for(donor_root, target, family, attempt, p=p, seed=seed)
    if (adir / "routed.json").is_file():
        return adir, False
    if not run_routes:
        return adir, True
    os.environ.pop("MATCHED_SYNTH_PROFILE", None)
    run_wp03_single(
        image_id=target,
        family=family,
        out_root=donor_root,
        attempt_id=attempt,
        candidate_label=f"EXT2 grid donor {target} {family} P{p} s{seed}",
        p=p,
        seed=seed,
        source_sha=None,
    )
    return adir, not (adir / "routed.json").is_file()


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--bootstrap-missing-parents", action="store_true")
    ap.add_argument("--run-missing-donors", action="store_true")
    ap.add_argument("--ps", default="8,64", help="comma-separated P widths")
    ap.add_argument("--seeds", default="7,13,29")
    ap.add_argument(
        "--families",
        default="bram,lutram,init_p,init_s,logic",
    )
    ap.add_argument("--targets", default="B2Q,REARRANGED_SYNTHETIC")
    ap.add_argument("--out", type=Path, default=COMMITTED / "root_cause_bound_wp02_0a5d430_grid.json")
    args = ap.parse_args()

    ps = tuple(int(x) for x in args.ps.split(",") if x.strip())
    seeds = tuple(int(x) for x in args.seeds.split(",") if x.strip())
    families = tuple(x.strip() for x in args.families.split(",") if x.strip())
    targets = tuple(x.strip() for x in args.targets.split(",") if x.strip())

    chipdb = os.environ.get("CHIPDB", "")

    def _checkpoint(rows_so_far: list[dict[str, Any]]) -> None:
        doc = {
            "schema": "matched_v2_bound_root_cause_grid_v1",
            "label": "measured_eda",
            "acceptance_sha": acceptance_sha(),
            "parent_source": "bound_wp02_0a5d430",
            "device": "xc7a200tsbg484-1",
            "chipdb_path": chipdb or None,
            "chipdb_sha256_prefix": _sha256_prefix(Path(chipdb)) if chipdb else None,
            "synth_profile": "canonical",
            "target_images": list(targets),
            "ps": list(ps),
            "seeds": list(seeds),
            "families": list(families),
            "rows": rows_so_far,
            "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "grid_in_progress": True,
        }
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")

    rows: list[dict[str, Any]] = []
    for p in ps:
        for seed in seeds:
            for family in families:
                parent_run, parent_miss = _ensure_parent(
                    family, p=p, seed=seed, bootstrap=args.bootstrap_missing_parents
                )
                for target in targets:
                    donor_run, donor_miss = _ensure_donor(
                        family,
                        target,
                        p=p,
                        seed=seed,
                        run_routes=args.run_missing_donors,
                    )
                    if parent_miss or donor_miss:
                        rows.append(
                            _compact_row(
                                {
                                    "p": p,
                                    "seed": seed,
                                    "family": family,
                                    "target_image": target,
                                    "status": "failed",
                                    "parent_missing": parent_miss,
                                    "donor_missing": donor_miss,
                                    "parent_run": str(parent_run),
                                    "donor_run": str(donor_run),
                                }
                            )
                        )
                        _checkpoint(rows)
                        continue
                    ev = evaluate_family(
                        family=family,
                        target_image=target,
                        p=p,
                        seed=seed,
                        run_target_route=False,
                        parent_source="bound_wp02_0a5d430",
                    )
                    rows.append(_compact_row(ev))
                    _checkpoint(rows)
                    print(
                        f"grid row {len(rows)}: P{p} s{seed} {family} {target}",
                        flush=True,
                    )

    doc = {
        "schema": "matched_v2_bound_root_cause_grid_v1",
        "label": "measured_eda",
        "acceptance_sha": acceptance_sha(),
        "parent_source": "bound_wp02_0a5d430",
        "device": "xc7a200tsbg484-1",
        "chipdb_path": chipdb or None,
        "chipdb_sha256_prefix": _sha256_prefix(Path(chipdb)) if chipdb else None,
        "synth_profile": "canonical",
        "target_images": list(targets),
        "ps": list(ps),
        "seeds": list(seeds),
        "families": list(families),
        "rows": rows,
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "grid_in_progress": False,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(args.out), "n_rows": len(rows)}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())