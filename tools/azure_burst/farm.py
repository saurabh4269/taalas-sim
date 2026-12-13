#!/usr/bin/env python3
"""Azure Spot build farm for taalas-sim open-flow (Yosys + nextpnr-xilinx) jobs.

Runs on the machine that has the `burst` CLI (Saurabh's Mac). Stdlib only.

  farm.py plan   JOBS.jsonl                      # show the batch packing (no VMs)
  farm.py run    JOBS.jsonl --bundle repo.tgz --state DIR [--max-vms 2]
  farm.py status JOBS.jsonl --state DIR
  farm.py pack   --state DIR OUT.tgz             # receipts + job logs, for copying to the box
  farm.py ingest OUT.tgz DEST                    # on the box: unpack under DEST (e.g. runs/azure_burst/<run>)

Job spec (one JSON object per line):
  {"id": "p_storage_P128_dist", "cmd": "bash fpga/p_storage/run_one.sh 128 dist",
   "mem_gib": 9, "est_min": 6, "outputs": ["runs/fpga/p_storage_P128_dist"], "label": "nextpnr-timed"}
"cmd" runs with bash -lc in the unpacked bundle root under fpga/box_queue/run_memcap.sh (9 GiB default).

Spot only: every VM is created with `--spot -r centralindia`; there is no normal-price fallback.
Idempotent: a job with a final receipt in STATE/receipts/ is never run again. A job lost to Spot eviction,
the VM TTL or a VM/infra error gets an attempt record with failure_class in INFRA_CLASSES, is never counted as
a result, and is retried (up to --max-attempts).
"""
from __future__ import annotations

import argparse
import json
import math
import os
import shlex
import subprocess
import sys
import tarfile
import threading
import time
from dataclasses import dataclass, field
from pathlib import Path

HERE = Path(__file__).resolve().parent
REGION = "centralindia"           # the only region with Spot quota (32 vCPU)
SPOT_VCPU_QUOTA = 32
SIZES = {"d16": (16, 64), "d32": (32, 128), "d8": (8, 32)}  # alias -> (vCPU, GiB)
INFRA_CLASSES = {"spot_eviction", "ttl_preempt", "infra_error"}
STARTUP_MIN = 6                   # measured burst VM boot + upload is ~2-3 min; keep margin
TTL_MAX = 480


@dataclass
class Job:
    id: str
    cmd: str
    mem_gib: float = 9.0
    est_min: float = 15.0
    outputs: list = field(default_factory=list)
    label: str = "nextpnr-timed"

    @staticmethod
    def from_dict(d: dict) -> "Job":
        if not d.get("id") or not d.get("cmd"):
            raise ValueError(f"job needs id and cmd: {d}")
        if "/" in d["id"] or d["id"].startswith("."):
            raise ValueError(f"bad job id {d['id']!r}")
        return Job(d["id"], d["cmd"], float(d.get("mem_gib", 9)), float(d.get("est_min", 15)),
                   list(d.get("outputs", [])), d.get("label", "nextpnr-timed"))


def load_jobs(path: str) -> list[Job]:
    jobs, seen = [], set()
    for ln in Path(path).read_text().splitlines():
        if ln.strip() and not ln.lstrip().startswith("#"):
            j = Job.from_dict(json.loads(ln))
            if j.id in seen:
                raise ValueError(f"duplicate job id {j.id}")
            seen.add(j.id)
            jobs.append(j)
    return jobs


def slots_for(size: str, job_mem_gib: float, reserve_gib: float = 6.0) -> int:
    """Memory-safe concurrency: every job may reach its cap at once; keep reserve_gib for the OS/page cache.
    Also at most one job per 2 vCPU (nextpnr-xilinx used ~1.4 cores per job on the box)."""
    vcpu, gib = SIZES[size]
    return max(1, min(int((gib - reserve_gib) // job_mem_gib), vcpu // 2))


def lpt_makespan(durations: list[float], slots: int) -> float:
    loads = [0.0] * slots
    for d in sorted(durations, reverse=True):
        i = loads.index(min(loads))
        loads[i] += d
    return max(loads) if loads else 0.0


def pack_batches(jobs: list[Job], size: str, ttl: int, max_batch_min: float, reserve_gib: float = 6.0):
    """Greedy first-fit-decreasing into batches whose LPT makespan fits the TTL budget and max_batch_min
    (smaller batches lose less work to an eviction). Jobs that cannot fit any batch are returned separately."""
    budget = min(ttl - STARTUP_MIN - 15, max_batch_min)
    mem = max([j.mem_gib for j in jobs] or [9.0])
    slots = slots_for(size, mem, reserve_gib)
    too_big = [j for j in jobs if j.est_min > budget]
    batches: list[list[Job]] = []
    for j in sorted((j for j in jobs if j.est_min <= budget), key=lambda j: -j.est_min):
        for b in batches:
            if lpt_makespan([x.est_min for x in b] + [j.est_min], slots) <= budget:
                b.append(j)
                break
        else:
            batches.append([j])
    return batches, too_big, slots


# ---------- state (idempotent, append-only) ----------

def _atomic_write(p: Path, obj) -> None:
    p.parent.mkdir(parents=True, exist_ok=True)
    tmp = p.with_suffix(p.suffix + f".tmp{os.getpid()}")
    tmp.write_text(json.dumps(obj, indent=1, sort_keys=True) + "\n")
    os.replace(tmp, p)


def final_receipt(state: Path, job_id: str):
    p = state / "receipts" / f"{job_id}.json"
    return json.loads(p.read_text()) if p.exists() else None


def attempts(state: Path, job_id: str) -> int:
    d = state / "attempts"
    return len(list(d.glob(f"{job_id}.*.json"))) if d.exists() else 0


def record(state: Path, job: Job, rec: dict) -> None:
    """Store one attempt; promote it to the final receipt only if it is not an infra loss."""
    n = attempts(state, job.id) + 1
    rec = dict(rec, job_id=job.id, attempt=n)
    infra = rec.get("failure_class") in INFRA_CLASSES
    rec["counted_as_result"] = (not infra) and rec.get("exit_code") == 0
    if infra:
        rec["result_label"] = None
    _atomic_write(state / "attempts" / f"{job.id}.{n}.json", rec)
    if not infra and final_receipt(state, job.id) is None:
        _atomic_write(state / "receipts" / f"{job.id}.json", rec)


def pending(jobs: list[Job], state: Path, max_attempts: int) -> list[Job]:
    return [j for j in jobs if final_receipt(state, j.id) is None and attempts(state, j.id) < max_attempts]


# ---------- running ----------

def burst_cmd(size: str, ttl: int, bundle: str, batch_file: Path, out: Path, slots: int, image: str) -> list[str]:
    if ttl > TTL_MAX:
        raise ValueError("TTL above the burst ceiling")
    deadline = ttl - 12  # stop starting/kill jobs 12 min before the VM deletes itself
    remote = (f"python3 $IN/vm_worker.py --bundle $IN/{Path(bundle).name} --batch $IN/{batch_file.name} "
              f"--slots {slots} --deadline-min {deadline}")
    return ["burst", "run", "--spot", "-r", REGION, "-s", size, "-t", str(ttl), "--image", image,
            "-i", bundle, "-i", str(batch_file), "-i", str(HERE / "vm_worker.py"), "-o", str(out), "--", remote]


def run_batch(batch_id: str, jobs: list[Job], args, state: Path, slots: int) -> None:
    bdir = state / "batches" / batch_id
    bdir.mkdir(parents=True, exist_ok=True)
    bfile = bdir / "batch.jsonl"
    bfile.write_text("".join(json.dumps(j.__dict__) + "\n" for j in jobs))
    out = bdir / "out"
    cmd = burst_cmd(args.size, args.ttl, args.bundle, bfile, out, slots, args.image)
    assert "--spot" in cmd and cmd[cmd.index("-r") + 1] == REGION
    with open(bdir / "burst.log", "w") as lf:
        lf.write("$ " + shlex.join(cmd) + "\n"); lf.flush()
        rc = subprocess.call(cmd, stdout=lf, stderr=subprocess.STDOUT)
    log = (bdir / "burst.log").read_text(errors="replace")
    worker_done = (out / "worker_done.json").exists()
    for j in jobs:
        rp = out / "receipts" / f"{j.id}.json"
        if rp.exists():
            rec = json.loads(rp.read_text())
            rec["batch_id"] = batch_id
            rec["burst_rc"] = rc
        else:
            evicted = (not worker_done) and ("evict" in log.lower() or "preempt" in log.lower() or rc != 0)
            rec = {"batch_id": batch_id, "burst_rc": rc, "exit_code": None,
                   "failure_class": "spot_eviction" if evicted else "infra_error",
                   "note": "no receipt came back from the VM; not a result, will be retried"}
        record(state, j, rec)


def cmd_run(args) -> int:
    jobs = load_jobs(args.jobs)
    state = Path(args.state)
    state.mkdir(parents=True, exist_ok=True)
    vcpu = SIZES[args.size][0]
    max_vms = min(args.max_vms, SPOT_VCPU_QUOTA // vcpu, 3)
    lock = threading.Lock()
    running: list[threading.Thread] = []
    while True:
        todo = pending(jobs, state, args.max_attempts)
        busy = {jid for t in running if t.is_alive() for jid in t.name.split(",")[1:]}
        todo = [j for j in todo if j.id not in busy]
        running = [t for t in running if t.is_alive()]
        if not todo and not running:
            break
        if todo and len(running) < max_vms:
            batches, too_big, slots = pack_batches(todo, args.size, args.ttl, args.max_batch_min)
            for j in too_big:
                with lock:
                    record(state, j, {"exit_code": None, "failure_class": "not_farmable",
                                      "note": f"est_min {j.est_min} exceeds the TTL budget; run on the box"})
            if batches:
                b = batches[0]
                bid = time.strftime("%Y%m%d-%H%M%S") + f"-{len(b)}j"
                t = threading.Thread(target=run_batch, args=(bid, b, args, state, slots),
                                     name=",".join([bid] + [j.id for j in b]))
                t.start(); running.append(t)
                time.sleep(20)  # stagger VM creation
                continue
        time.sleep(15)
    return cmd_status(args)


def cmd_status(args) -> int:
    jobs = load_jobs(args.jobs)
    state = Path(args.state)
    c = {"final_ok": 0, "final_failed": 0, "pending": 0, "gave_up": 0}
    for j in jobs:
        r = final_receipt(state, j.id)
        if r:
            c["final_ok" if r.get("counted_as_result") else "final_failed"] += 1
        elif attempts(state, j.id) >= args.max_attempts:
            c["gave_up"] += 1
        else:
            c["pending"] += 1
    print(json.dumps(c))
    return 0


def cmd_plan(args) -> int:
    jobs = load_jobs(args.jobs)
    batches, too_big, slots = pack_batches(jobs, args.size, args.ttl, args.max_batch_min)
    vcpu = SIZES[args.size][0]
    vms = min(args.max_vms, SPOT_VCPU_QUOTA // vcpu)
    vm_min = sum(lpt_makespan([j.est_min for j in b], slots) + STARTUP_MIN for b in batches)
    print(json.dumps({"label": "projected", "jobs": len(jobs), "batches": len(batches), "slots_per_vm": slots,
                      "parallel_vms": vms, "vm_hours": round(vm_min / 60, 1),
                      "wall_hours": round(vm_min / 60 / vms, 1), "not_farmable": [j.id for j in too_big]}))
    return 0


def cmd_pack(args) -> int:
    state = Path(args.state)
    with tarfile.open(args.out, "w:gz") as tf:
        for sub in ("receipts", "attempts"):
            if (state / sub).exists():
                tf.add(state / sub, arcname=sub)
        for b in sorted((state / "batches").glob("*")) if (state / "batches").exists() else []:
            tf.add(b / "batch.jsonl", arcname=f"batches/{b.name}/batch.jsonl")
            if (b / "out").exists():
                tf.add(b / "out", arcname=f"batches/{b.name}/out")
    print(args.out)
    return 0


def cmd_ingest(args) -> int:
    dest = Path(args.dest)
    dest.mkdir(parents=True, exist_ok=True)
    with tarfile.open(args.tgz) as tf:
        for m in tf.getmembers():
            if m.name.startswith("/") or ".." in Path(m.name).parts or m.issym() or m.islnk():
                raise SystemExit(f"refusing unsafe member {m.name}")
        tf.extractall(dest)
    print(dest)
    return 0


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sp = ap.add_subparsers(dest="cmd", required=True)

    def common(p):
        p.add_argument("jobs")
        p.add_argument("--size", default="d16", choices=sorted(SIZES))
        p.add_argument("--ttl", type=int, default=240)
        p.add_argument("--max-batch-min", type=float, default=150,
                       help="cap on a batch's projected makespan; bounds work lost to one eviction")
        p.add_argument("--max-vms", type=int, default=2)
        p.add_argument("--max-attempts", type=int, default=3)
        p.add_argument("--state", default="farm-state")
        p.add_argument("--image", default="openxc7")
    p = sp.add_parser("plan"); common(p); p.set_defaults(f=cmd_plan)
    p = sp.add_parser("run"); common(p); p.add_argument("--bundle", required=True); p.set_defaults(f=cmd_run)
    p = sp.add_parser("status"); common(p); p.set_defaults(f=cmd_status)
    p = sp.add_parser("pack"); p.add_argument("--state", required=True); p.add_argument("out"); p.set_defaults(f=cmd_pack)
    p = sp.add_parser("ingest"); p.add_argument("tgz"); p.add_argument("dest"); p.set_defaults(f=cmd_ingest)
    a = ap.parse_args(argv)
    if getattr(a, "ttl", 0) > TTL_MAX:
        ap.error("--ttl above 480")
    return a.f(a)


if __name__ == "__main__":
    sys.exit(main())
