"""Mapped-netlist Verilator cosim vs mathematical oracle (simulated post-synthesis)."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
from dataclasses import dataclass
from pathlib import Path

from eval.matched_v2.qualification.pins import (
    WP03_RUNNER_SHA,
    YOSYS_XILINX_CELLS_SIM,
)
from eval.matched_v2.qualification.source_sim import SCENARIOS, SimResult
from eval.matched_v2.qualification.write_unit_synth_ys import write_unit_synth_ys
from eval.matched_v2.qualification.wp03_synth import export_mapped_verilog, qual_tool_env, run_yosys_ooc
from eval.matched_v2.qualification.xilinx_sim_libs import (
    BRAM_SIM_MODEL_DOC,
    resolve_xilinx_cells,
)

ROOT = Path(__file__).resolve().parents[3]
QUAL = Path(__file__).resolve().parent
OBJ = ROOT / "runs" / "matched_v2" / "post_synth_cosim"

POST_SYNTH_LABEL = "simulated (post-synthesis)"

FAMILY_IX = {
    "lutram": 0,
    "bram": 1,
    "init_p": 2,
    "init_s": 3,
    "logic": 4,
}


@dataclass
class PostSynthCellResult:
    passed: bool
    label: str
    detail: str
    synth_v: str
    bram_sim_model: str
    scenarios: list[dict]
    latency: dict | None
    negative_control: dict | None
    counterexample: dict | None = None


def _ensure_synth_v(*, cell_dir: Path, wp03_sha: str = WP03_RUNNER_SHA) -> tuple[Path, str]:
    man_path = cell_dir / "synthesis_manifest.json"
    if not man_path.is_file():
        raise FileNotFoundError(man_path)
    synth_ys = cell_dir / "synth_unit.ys"
    ylog = cell_dir / "yosys_post_synth.log"
    netlist_json = cell_dir / "netlist.json"
    stamp = cell_dir / ".post_synth_synth_v.stamp"
    synth_v = cell_dir / "synth.v"
    key = json.dumps(
        {
            "manifest": json.loads(man_path.read_text()),
            "wp03": wp03_sha,
        },
        sort_keys=True,
    )
    if stamp.is_file() and synth_v.is_file() and stamp.read_text() == key:
        return synth_v, (ylog.read_text() if ylog.is_file() else "")[-500:]

    if shutil.which("yosys") is None:
        raise RuntimeError("yosys missing")

    write_unit_synth_ys(manifest=man_path, out_ys=synth_ys, worktree_sha=wp03_sha)
    yrc, ylog_text = run_yosys_ooc(synth_ys=synth_ys, log_path=ylog, netlist_json=netlist_json)
    if yrc != 0:
        raise RuntimeError(f"Yosys unit-top synth failed: {(ylog_text or '')[-2000:]}")
    if not synth_v.is_file():
        mapped = cell_dir / "mapped_unit.v"
        erc, elog = export_mapped_verilog(
            netlist_json=netlist_json, mapped_v=mapped, worktree_sha=wp03_sha
        )
        if erc != 0 or not mapped.is_file():
            raise RuntimeError(f"missing synth.v; export failed: {elog[-800:]}")
        shutil.copyfile(mapped, synth_v)
    stamp.write_text(key)
    return synth_v, ylog_text[-500:]


def _synth_v_for_verilator(
    *,
    cell_dir: Path,
    family: str,
    p: int,
    meta: dict,
    synth_v: Path,
) -> Path:
    if family != "bram":
        return synth_v
    from eval.matched_v2.qualification.bram_post_synth import prepare_bram_cosim_synth_v

    depth = int(meta["depth_words"])
    addr_w = int(meta["addr_w"])
    cosim_v = cell_dir / "synth_cosim.v"
    stamp = cell_dir / ".synth_cosim.stamp"
    key = f"{synth_v.resolve()}:{synth_v.stat().st_mtime_ns}:{p}:{depth}"
    if stamp.is_file() and cosim_v.is_file() and stamp.read_text().strip() == key:
        return cosim_v
    prepare_bram_cosim_synth_v(
        golden_synth_v=synth_v,
        out_synth_v=cosim_v,
        cell_dir=cell_dir,
        p=p,
        depth_words=depth,
        addr_w=addr_w,
    )
    stamp.write_text(key + "\n", encoding="utf-8")
    return cosim_v


def _verilator_build(
    *,
    cell_dir: Path,
    family: str,
    p: int,
    meta: dict,
    synth_v: Path,
    tb_sv: Path,
    top: str,
    extra_defines: list[str] | None = None,
) -> Path:
    if shutil.which("verilator") is None:
        raise RuntimeError("verilator missing")
    synth_v = _synth_v_for_verilator(
        cell_dir=cell_dir, family=family, p=p, meta=meta, synth_v=synth_v
    )
    cells_sim, cells_xtra = resolve_xilinx_cells()
    need_xtra = family in ("init_p", "init_s")
    tag = f"{meta.get('image','x')}_P{p}_{family}_{top}"
    digest8 = str(meta.get("word_digest", ""))[:8] or "na"
    mdir = OBJ / f"{tag}_{digest8}"
    if mdir.is_dir():
        shutil.rmtree(mdir)
    mdir.mkdir(parents=True, exist_ok=True)

    depth = int(meta["depth_words"])
    addr_w = int(meta["addr_w"])
    n_trits = int(meta["n_trits"])
    defs = list(extra_defines or [])
    gparams = [
        f"-GP={p}",
        f"-GDEPTH_WORDS={depth}",
        f"-GADDR_W={addr_w}",
    ]
    if top == "qualification_scenarios_tb":
        gparams.extend(
            [
                f"-GFAMILY={FAMILY_IX[family]}",
                f"-GN_TRITS={n_trits}",
                "-GTAG_W=16",
            ]
        )
    elif top == "post_synth_latency_tb":
        gparams.append(f"-GFAMILY={FAMILY_IX[family]}")

    verilator = [
        "verilator",
        "--cc",
        "--exe",
        "--build",
        "--timing",
        "-Wno-fatal",
        "-Wno-CMPCONST",
        "-Wno-WIDTHTRUNC",
        "-Wno-WIDTHEXPAND",
        "-Wno-UNOPTFLAT",
        "-Wno-DECLFILENAME",
        *defs,
        *gparams,
        "-CFLAGS",
        "-std=c++17",
        "-Mdir",
        str(mdir),
        "--top-module",
        top,
        str(cells_sim.resolve()),
    ]
    if need_xtra and cells_xtra is not None:
        verilator.append(str(cells_xtra.resolve()))
    verilator.append(str(synth_v.resolve()))
    verilator.append(str(tb_sv.resolve()))
    harness = QUAL / (
        "qual_harness.cpp" if top == "qualification_scenarios_tb" else "post_synth_latency_harness.cpp"
    )
    verilator.append(str(harness.resolve()))
    env = qual_tool_env()
    subprocess.run(
        verilator, cwd=cell_dir.resolve(), check=True, capture_output=True, text=True, env=env
    )
    built = mdir / f"V{top}"
    if not built.is_file():
        raise RuntimeError(f"verilator missing {built}")
    return built


def _run_scenario(
    *,
    cell_dir: Path,
    family: str,
    p: int,
    scenario: int,
    synth_v: Path,
    meta: dict,
) -> SimResult:
    scen_name = SCENARIOS.get(scenario, f"scenario_{scenario}")
    tb = QUAL / "post_synth_scenarios_tb.sv"
    try:
        built = _verilator_build(
            cell_dir=cell_dir,
            family=family,
            p=p,
            meta=meta,
            synth_v=synth_v,
            tb_sv=tb,
            top="qualification_scenarios_tb",
            extra_defines=[f"-GSCENARIO={scenario}"],
        )
    except (subprocess.CalledProcessError, RuntimeError) as exc:
        err = getattr(exc, "stderr", None) or getattr(exc, "stdout", None) or str(exc)
        if isinstance(exc, subprocess.CalledProcessError):
            err = (exc.stderr or exc.stdout or str(exc))[-2500:]
        return SimResult(
            scen_name,
            False,
            POST_SYNTH_LABEL,
            "verilator build/run failed",
            {"stderr_tail": str(err)[-2000:]},
        )
    proc = subprocess.run([str(built)], cwd=cell_dir, capture_output=True, text=True)
    ok = proc.returncode == 0 and "qual_tb: PASS" in (proc.stdout or "")
    detail = (proc.stdout or proc.stderr or "").strip()[-400:]
    return SimResult(
        scen_name,
        ok,
        POST_SYNTH_LABEL,
        detail if ok else f"FAIL rc={proc.returncode} {detail}",
        None if ok else {"stdout": proc.stdout, "stderr": proc.stderr},
    )


def _run_latency(
    *, cell_dir: Path, family: str, p: int, synth_v: Path, meta: dict, expected: int = 6
) -> dict:
    tb = QUAL / "post_synth_latency_tb.sv"
    try:
        built = _verilator_build(
            cell_dir=cell_dir,
            family=family,
            p=p,
            meta=meta,
            synth_v=synth_v,
            tb_sv=tb,
            top="post_synth_latency_tb",
            extra_defines=[f"-GEXPECT_LAT={expected}"],
        )
        proc = subprocess.run([str(built)], cwd=cell_dir, capture_output=True, text=True)
        ok = proc.returncode == 0
        return {
            "name": "post_synth_uniform_latency",
            "passed": ok,
            "label": POST_SYNTH_LABEL,
            "detail": (proc.stdout or proc.stderr or "")[-300:],
        }
    except Exception as exc:  # noqa: BLE001
        return {
            "name": "post_synth_uniform_latency",
            "passed": False,
            "label": POST_SYNTH_LABEL,
            "detail": str(exc)[-500:],
        }


def run_post_synth_suite(
    *,
    cell_dir: Path,
    family: str,
    p: int,
    full: bool,
    negative: bool = True,
    wp03_sha: str = WP03_RUNNER_SHA,
) -> PostSynthCellResult:
    cell_dir = cell_dir.resolve()
    meta = json.loads((cell_dir / "cell_meta.json").read_text())
    try:
        synth_v, _ = _ensure_synth_v(cell_dir=cell_dir, wp03_sha=wp03_sha)
    except RuntimeError as exc:
        return PostSynthCellResult(
            passed=False,
            label=POST_SYNTH_LABEL,
            detail=str(exc),
            synth_v="",
            bram_sim_model=BRAM_SIM_MODEL_DOC,
            scenarios=[],
            latency=None,
            negative_control=None,
            counterexample={"synth": str(exc)},
        )

    if full:
        scen_ids = sorted(SCENARIOS)
    else:
        scen_ids = [0, 2, 3] if p <= 16 else [0, 2]

    scen_results = [
        _run_scenario(
            cell_dir=cell_dir,
            family=family,
            p=p,
            scenario=s,
            synth_v=synth_v,
            meta=meta,
        )
        for s in scen_ids
    ]
    lat = _run_latency(cell_dir=cell_dir, family=family, p=p, synth_v=synth_v, meta=meta)
    neg_rec: dict | None = None
    if negative:
        from eval.matched_v2.qualification.negative_control import (
            corrupt_cell_storage,
            corrupt_mapped_netlist,
        )

        corrupt_root = OBJ / "negative_controls"
        corrupt_root.mkdir(parents=True, exist_ok=True)
        _LUT_NEG_TRY: dict[str, tuple[int, ...]] = {
            "init_p": (0, 8, 48, 120),
            "init_s": (0, 8, 48, 120),
            "logic": (48, 8, 120, 256, 0, 16, 32),
            "lutram": (0, 48, 120, 256, 512),
            "bram": (0,),
        }
        try:
            detected = False
            corruption: dict = {}
            if family == "lutram" and p >= 32:
                corrupt_dir = corrupt_root / f"{cell_dir.name}_corrupt"
                corruption = corrupt_cell_storage(src=cell_dir, dst=corrupt_dir, family=family, p=p)
                for f in ("synth_unit.ys", "synth.v", ".post_synth_synth_v.stamp"):
                    pth = corrupt_dir / f
                    if pth.is_file():
                        pth.unlink()
                synth_c, _ = _ensure_synth_v(cell_dir=corrupt_dir, wp03_sha=wp03_sha)
                bad = _run_scenario(
                    cell_dir=cell_dir,
                    family=family,
                    p=p,
                    scenario=0,
                    synth_v=synth_c,
                    meta=meta,
                )
                detected = not bad.passed
                corruption["mode"] = "resynth_word_hex_corrupt"
            else:
                for idx in _LUT_NEG_TRY.get(family, (48, 0)):
                    corrupt_synth = corrupt_root / f"{cell_dir.name}_corrupt_i{idx}.v"
                    corruption = corrupt_mapped_netlist(
                        golden_synth=synth_v,
                        out_synth=corrupt_synth,
                        lut_instance_index=idx,
                        prefer_ramb=family == "bram",
                    )
                    bad = _run_scenario(
                        cell_dir=cell_dir,
                        family=family,
                        p=p,
                        scenario=0,
                        synth_v=corrupt_synth,
                        meta=meta,
                    )
                    if not bad.passed:
                        detected = True
                        break
            neg_rec = {
                "name": "post_synth_negative_control",
                "passed": detected,
                "label": POST_SYNTH_LABEL,
                "detail": "corrupt storage must fail exhaustive scenario",
                "corruption": corruption,
                "exhaustive_errors_detected": detected,
            }
        except Exception as exc:  # noqa: BLE001
            neg_rec = {
                "name": "post_synth_negative_control",
                "passed": False,
                "label": POST_SYNTH_LABEL,
                "detail": str(exc)[-400:],
            }

    scen_ok = all(r.passed for r in scen_results)
    lat_ok = bool(lat.get("passed"))
    neg_ok = neg_rec is None or bool(neg_rec.get("passed"))
    passed = scen_ok and lat_ok and neg_ok
    return PostSynthCellResult(
        passed=passed,
        label=POST_SYNTH_LABEL,
        detail=f"scenarios={sum(1 for r in scen_results if r.passed)}/{len(scen_results)}",
        synth_v=str(synth_v),
        bram_sim_model=BRAM_SIM_MODEL_DOC if family == "bram" else "n/a",
        scenarios=[
            {"name": f"post_synth_{r.name}", "passed": r.passed, "label": r.label, "detail": r.detail}
            for r in scen_results
        ],
        latency=lat,
        negative_control=neg_rec,
        counterexample=None
        if passed
        else {
            "failed_scenarios": [r.name for r in scen_results if not r.passed],
            "latency": lat,
            "negative": neg_rec,
        },
    )