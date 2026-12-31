#!/usr/bin/env python3
"""Independent FASM/route adjudication: categorize T16 vs PR16 diffs (agent D)."""

from __future__ import annotations

import json
import re
from collections import Counter, defaultdict
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Iterable

# Prjxray-style:  <site_or_wire> <feature>=<value>   OR   <tile>.<feature>=<value>
FASM_LINE = re.compile(
    r"^\s*(?P<site>\S+)\s+(?P<rest>.+)$"
)
ASSIGN = re.compile(r"^(?P<feature>.+?)=(?P<val>.+)$")

LUT_INIT = re.compile(r"\.(LUT\d?|RAMD).*\.INIT(\[|$)|\.INIT(\[|$)|\\INIT(\[|$)", re.I)
BRAM_INIT = re.compile(r"RAMB(18|36)|\.RAMB.*\.(INIT|INITP)|\\.INITP|\\.INIT(_|\[)", re.I)
PIP = re.compile(r"(\.PIP\.|_PIP\.|/PIP\.|\.WIRE\.)", re.I)
BEL_SITE = re.compile(r"^(SLICE_|RAMB|DSP|BUFG|IBUF|OBUF|CLK|HARD|tile_)", re.I)


@dataclass
class FasmFeature:
    site: str
    feature: str
    value: str

    @property
    def key(self) -> str:
        return f"{self.site} {self.feature}"

    def category(self) -> str:
        full = self.key
        f = full.upper()
        if LUT_INIT.search(full) or (".LUT" in f and "INIT" in f):
            return "lut_init"
        if BRAM_INIT.search(full) or "INITP" in f:
            return "bram_init_initp"
        if (
            PIP.search(full)
            or self.site.startswith("INT_")
            or ".INTER" in f
            or f.endswith(".USED")
            or "BEG" in f
            or "END" in f
        ):
            return "routing_pip"
        if BEL_SITE.search(self.site) or BEL_SITE.search(self.feature) or self.site.startswith("CLB"):
            return "site_bel_config"
        return "other"


def _split_fasm_key_value(line: str) -> tuple[str, str]:
    """Parse nextpnr-himbaechel (``tile.bel.feature = val``) and classic prjxray lines."""
    if " = " in line:
        key, val = line.split(" = ", 1)
        return key.strip(), val.strip()
    if "=" in line and not line.rstrip().endswith("="):
        key, _, val = line.partition("=")
        return key.strip(), val.strip()
    return line.strip(), ""


def _site_and_feature(full_key: str) -> tuple[str, str]:
    if "." not in full_key:
        return full_key, ""
    tile, feat = full_key.split(".", 1)
    return tile, feat


def parse_fasm_lines(text: str) -> list[FasmFeature]:
    out: list[FasmFeature] = []
    for raw in text.splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        if " = " in line:
            full_key, val = _split_fasm_key_value(line)
        elif " " in line and FASM_LINE.match(line):
            m = FASM_LINE.match(line)
            assert m is not None
            if m.group("rest").lstrip().startswith("="):
                full_key, val = _split_fasm_key_value(line)
            else:
                site = m.group("site")
                for tok in m.group("rest").split():
                    am = ASSIGN.match(tok)
                    if am:
                        out.append(
                            FasmFeature(
                                site=site,
                                feature=am.group("feature"),
                                value=am.group("val"),
                            )
                        )
                continue
        else:
            full_key, val = _split_fasm_key_value(line)
        if not full_key:
            continue
        site, feat = _site_and_feature(full_key)
        out.append(FasmFeature(site=site, feature=feat, value=val))
    return out


def bel_set_from_routed(path: Path) -> set[str]:
    doc = json.loads(path.read_text(encoding="utf-8", errors="replace"))
    out: set[str] = set()
    for mod in (doc.get("modules") or {}).values():
        cells = mod.get("cells") or {}
        if not isinstance(cells, dict):
            continue
        for cell in cells.values():
            if not isinstance(cell, dict):
                continue
            attrs = cell.get("attributes") or {}
            for k in ("NEXTPNR_BEL", "BEL", "bel"):
                raw = attrs.get(k)
                if isinstance(raw, dict) and "value" in raw:
                    raw = raw["value"]
                if raw:
                    out.add(str(raw).strip())
                    break
    return out


def pip_feature_set(features: Iterable[FasmFeature]) -> set[str]:
    return {f.key for f in features if f.category() == "routing_pip"}


def jaccard(a: set[str], b: set[str]) -> float:
    if not a and not b:
        return 1.0
    u = len(a | b) or 1
    return len(a & b) / u


def ext2_strip_line(line: str) -> str:
    """Replicate EXT2 fasm_mechanism.strip_content_fasm_features (for diagnosis)."""
    parts = line.strip().split()
    if not parts:
        return ""
    site = parts[0]
    kept: list[str] = []
    for tok in parts[1:]:
        t = tok.split("=")[0].upper()
        if t == "INIT" or t.startswith("INIT[") or t.startswith("INIT_") or t.startswith("INITP_"):
            continue
        kept.append(tok)
    return site + (" " + " ".join(kept) if kept else "")


def wp11_noninit_keys(path: Path) -> set[str]:
    """Replicate WP11 bel_placement_analysis.fasm_feature_keys non-init set."""
    init_re = re.compile(r"\.INIT\[|\.RAMB(18|36)|\.RAMD.*\.INIT|\.CFGM", re.IGNORECASE)
    non: set[str] = set()
    for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        key = line.split("=", 1)[0].strip() if "=" in line else line
        if not key:
            continue
        if init_re.search(key) or ".INIT" in key.upper():
            continue
        non.add(key)
    return non


@dataclass
class PairAdjudication:
    family: str
    device: str
    seed: int
    bel_jaccard: float
    pip_jaccard: float
    category_symdiff_counts: dict[str, int] = field(default_factory=dict)
    category_value_diff_counts: dict[str, int] = field(default_factory=dict)
    ext2_noninit_multiset_symdiff: int = 0
    wp11_noninit_key_symdiff: int = 0
    fmax_t16: float | None = None
    fmax_pr16: float | None = None
    fmax_identical: bool | None = None

    def to_dict(self) -> dict[str, Any]:
        return {
            "family": self.family,
            "device": self.device,
            "placement_seed": self.seed,
            "bel_binding_jaccard": round(self.bel_jaccard, 6),
            "pip_set_jaccard": round(self.pip_jaccard, 6),
            "fasm_category_symmetric_diff_features": self.category_symdiff_counts,
            "fasm_category_value_mismatch_on_shared_keys": self.category_value_diff_counts,
            "legacy_ext2_noninit_multiset_symdiff": self.ext2_noninit_multiset_symdiff,
            "legacy_wp11_noninit_key_symdiff": self.wp11_noninit_key_symdiff,
            "nextpnr_fmax_mhz_t16": self.fmax_t16,
            "nextpnr_fmax_mhz_pr16": self.fmax_pr16,
            "nextpnr_fmax_identical": self.fmax_identical,
        }


def compare_fasm_pair(
    fasm_a: Path,
    fasm_b: Path,
    *,
    family: str,
    device: str,
    seed: int,
    log_a: Path | None = None,
    log_b: Path | None = None,
) -> PairAdjudication:
    fa = parse_fasm_lines(fasm_a.read_text(encoding="utf-8", errors="replace"))
    fb = parse_fasm_lines(fasm_b.read_text(encoding="utf-8", errors="replace"))
    by_cat_a: dict[str, dict[str, str]] = defaultdict(dict)
    by_cat_b: dict[str, dict[str, str]] = defaultdict(dict)
    for f in fa:
        by_cat_a[f.category()][f.key] = f.value
    for f in fb:
        by_cat_b[f.category()][f.key] = f.value

    cat_sym: dict[str, int] = {}
    cat_val: dict[str, int] = {}
    for cat in sorted(set(by_cat_a) | set(by_cat_b)):
        ka, kb = set(by_cat_a[cat]), set(by_cat_b[cat])
        sym = len(ka ^ kb)
        shared = ka & kb
        val_diff = sum(1 for k in shared if by_cat_a[cat][k] != by_cat_b[cat][k])
        if sym:
            cat_sym[cat] = sym
        if val_diff:
            cat_val[cat] = val_diff

    # Legacy replicates
    la = [ext2_strip_line(x) for x in fasm_a.read_text(errors="replace").splitlines() if x.strip()]
    lb = [ext2_strip_line(x) for x in fasm_b.read_text(errors="replace").splitlines() if x.strip()]
    ext2_diff = len(set(sorted(la)) ^ set(sorted(lb)))
    wp11_diff = len(wp11_noninit_keys(fasm_a) ^ wp11_noninit_keys(fasm_b))

    pip_j = jaccard(pip_feature_set(fa), pip_feature_set(fb))

    fmax_re = re.compile(r"Max frequency for clock [^:]+:\s*([\d.]+)\s*MHz", re.I)

    def _fmax(log: Path | None) -> float | None:
        if not log or not log.is_file():
            return None
        hits = [float(m.group(1)) for m in fmax_re.finditer(log.read_text(errors="replace"))]
        return hits[-1] if hits else None

    ft, fp = _fmax(log_a), _fmax(log_b)
    feq = None
    if ft is not None and fp is not None:
        feq = abs(ft - fp) < 0.02

    return PairAdjudication(
        family=family,
        device=device,
        seed=seed,
        bel_jaccard=0.0,  # filled by caller with routed json
        pip_jaccard=pip_j,
        category_symdiff_counts=cat_sym,
        category_value_diff_counts=cat_val,
        ext2_noninit_multiset_symdiff=ext2_diff,
        wp11_noninit_key_symdiff=wp11_diff,
        fmax_t16=ft,
        fmax_pr16=fp,
        fmax_identical=feq,
    )


def adjudicate_run_pair(
    *,
    t16_dir: Path,
    pr16_dir: Path,
    family: str,
    device: str,
    seed: int,
) -> dict[str, Any]:
    rj_t, rj_p = t16_dir / "routed.json", pr16_dir / "routed.json"
    rf_t, rf_p = t16_dir / "routed.fasm", pr16_dir / "routed.fasm"
    if not rf_t.is_file() or not rf_p.is_file():
        return {"family": family, "device": device, "label": "unverified", "error": "missing routed.fasm"}
    adj = compare_fasm_pair(
        rf_t,
        rf_p,
        family=family,
        device=device,
        seed=seed,
        log_a=t16_dir / "nextpnr.log",
        log_b=pr16_dir / "nextpnr.log",
    )
    if rj_t.is_file() and rj_p.is_file():
        adj.bel_jaccard = jaccard(bel_set_from_routed(rj_t), bel_set_from_routed(rj_p))
    row = adj.to_dict()
    row["t16_dir"] = str(t16_dir)
    row["pr16_dir"] = str(pr16_dir)
    row["label"] = "measured_eda"
    row["placement_routing_identical_non_coefficient_fasm"] = (
        row["bel_binding_jaccard"] == 1.0
        and row["pip_set_jaccard"] == 1.0
        and row["fasm_category_symmetric_diff_features"].get("routing_pip", 0) == 0
        and row["fasm_category_symmetric_diff_features"].get("site_bel_config", 0) == 0
        and row["fasm_category_symmetric_diff_features"].get("other", 0) == 0
    )
    row["coefficient_fasm_only_differences"] = bool(
        row["placement_routing_identical_non_coefficient_fasm"]
        and (
            row["fasm_category_value_mismatch_on_shared_keys"].get("lut_init", 0) > 0
            or row["fasm_category_value_mismatch_on_shared_keys"].get("bram_init_initp", 0) > 0
        )
    )
    return row


def main() -> None:
    import argparse

    ap = argparse.ArgumentParser()
    ap.add_argument("--manifest", type=Path, required=True, help="JSON list of run pairs")
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    manifest = json.loads(args.manifest.read_text())
    rows = []
    for ent in manifest:
        rows.append(
            adjudicate_run_pair(
                t16_dir=Path(ent["t16_dir"]),
                pr16_dir=Path(ent["pr16_dir"]),
                family=ent["family"],
                device=ent["device"],
                seed=int(ent["seed"]),
            )
        )
    report = {
        "schema_version": "fasm-adjudication-v1",
        "rows": rows,
        "verdict_note": (
            "EXT2 under-strips prjxray lines where INIT is a suffix on the feature path "
            "(not a token prefix), inflating non-INIT multiset symdiff. WP11 compares only "
            "non-INIT feature *keys*, hiding value-only INIT routing identity when keys match."
        ),
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(report, indent=2) + "\n")
    print(args.out)


if __name__ == "__main__":
    main()