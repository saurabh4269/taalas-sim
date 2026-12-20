#!/usr/bin/env python3
"""Runs one farm batch on a Spot VM booted from the burst "openxc7" image. Stdlib only.

Unpacks the bundle into /work/repo, runs the batch's jobs --slots at a time, each under
fpga/box_queue/run_memcap.sh (9 GiB default), and writes one receipt per job to $OUT/receipts/<id>.json
plus the job's declared outputs and logs to $OUT/jobs/<id>/. At --deadline-min after start it kills what
is still running (failure_class ttl_preempt, never a result) so receipts get back before the VM TTL.
"""
import argparse, json, os, shutil, signal, socket, subprocess, sys, tarfile, time, urllib.request
from concurrent.futures import ThreadPoolExecutor

OUT = os.environ.get("OUT", "/work/out")
# Same store paths as env/openxc7.sh on the box and /etc/profile.d/burst-openxc7.sh in the image. Set here too:
# the first openxc7 image (20261213-0553) has a zero-byte profile file (written after the last disk flush).
NP = "/nix/store/im4fl89kifhj4kbf53dmq0m99k143l56-nextpnr-1.0.0"
DB = "/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0"
PX = "/nix/store/9d8r7i2cs9mwy2r97masmgm2yqsi2whv-prjxray-0.9.2"
FA = "/nix/store/4ycq35ighvm51pqjnf1lyy466pbdviyb-python3.12-fasm"
YO = "/nix/store/xngv22p0rslhvxkqq96cpcn4fv6ayfaz-yosys-0.71"
TOOL_ENV = {"NEXTPNR_XILINX_DIR": NP, "ARTIX7_CHIPDB": DB, "CHIPDB": DB + "/xc7a200tsbg484.bin",
            "PRJXRAY_DB_DIR": NP + "/share/nextpnr/external/prjxray-db", "PRJXRAY": PX, "FASM": FA, "YOSYS_NIX": YO}
os.environ.update(TOOL_ENV)
os.environ["PATH"] = ":".join([NP + "/bin", YO + "/bin", PX + "/bin", FA + "/bin", os.environ.get("PATH", "")])
REPO = "/work/repo"
T0 = time.time()


def imds():
    try:
        req = urllib.request.Request("http://169.254.169.254/metadata/instance/compute?api-version=2021-02-01",
                                     headers={"Metadata": "true"})
        c = json.load(urllib.request.urlopen(req, timeout=3))
        return {"vm_size": c.get("vmSize"), "region": c.get("location"), "priority": c.get("priority") or "Spot"}
    except Exception as e:  # noqa: BLE001
        return {"imds_error": str(e)[:200]}


def sh(cmd):
    try:
        return subprocess.run(["bash", "-lc", cmd], capture_output=True, text=True, timeout=60).stdout.strip()
    except Exception as e:  # noqa: BLE001
        return f"unavailable: {e}"


EXPECTED_SHA256 = {  # the box's binaries (sha256 of the resolved files)
    "chipdb_sha256": "3de06982745b44f6ece2aab03667239436392bbd3f292aeccd6e9355814b4224",
    "nextpnr_bin_sha256": "ff8f90e4021e6b7f731fe546041f993289e714718cf019e96d75149616afbebe",
    "yosys_bin_sha256": "6d04563825610cbfeb7d932d488882e72cdfb9dd5ae09840ed998f14ba8a818b",
}
HOST = None
TOOLS = None


def run_job(job, deadline_s, memcap_kib):
    jd = os.path.join(OUT, "jobs", job["id"]); os.makedirs(jd, exist_ok=True)
    memcap = os.path.join(REPO, "fpga/box_queue/run_memcap.sh")
    inner = ["bash", "-lc", job["cmd"]]
    argv = (["bash", memcap, str(memcap_kib)] if os.path.exists(memcap) else []) + inner
    timef = os.path.join(jd, "job.time")
    argv = ["/usr/bin/time", "-v", "-o", timef] + argv
    start = time.time()
    remaining = deadline_s - (start - T0)
    rec = {"schema": "azure_burst_job_receipt/1", "host": HOST, "tools": TOOLS, "cmd": job["cmd"],
           "started_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(start))}
    if remaining < 60:
        rec.update(exit_code=None, failure_class="ttl_preempt", note="not started: VM deadline reached")
        return finish(job, rec)
    with open(os.path.join(jd, "job.log"), "w") as lf:
        p = subprocess.Popen(argv, cwd=REPO, stdout=lf, stderr=subprocess.STDOUT, start_new_session=True,
                             env=dict(os.environ, JOB_ID=job["id"], JOB_OUT=jd))
        try:
            rc = p.wait(timeout=remaining)
            fc = "memcap_kill" if rc == 152 else None
        except subprocess.TimeoutExpired:
            os.killpg(p.pid, signal.SIGTERM); time.sleep(10)
            try: os.killpg(p.pid, signal.SIGKILL)
            except ProcessLookupError: pass
            p.wait(); rc = None; fc = "ttl_preempt"
    peak = None
    try:
        for ln in open(timef):
            if "Maximum resident set size" in ln:
                peak = int(ln.split(":")[1])
    except Exception:  # noqa: BLE001
        pass
    for o in job.get("outputs", []):
        src = os.path.join(REPO, o)
        if os.path.isdir(src):
            shutil.copytree(src, os.path.join(jd, "outputs", o), dirs_exist_ok=True)
        elif os.path.exists(src):
            os.makedirs(os.path.dirname(os.path.join(jd, "outputs", o)), exist_ok=True)
            shutil.copy2(src, os.path.join(jd, "outputs", o))
    rec.update(exit_code=rc, failure_class=fc, wall_s=round(time.time() - start, 1), peak_rss_kb=peak,
               result_label=(job.get("label") if fc is None and rc == 0 else None))
    return finish(job, rec)


def finish(job, rec):
    rec["ended_utc"] = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
    rec["job_id"] = job["id"]
    p = os.path.join(OUT, "receipts", job["id"] + ".json"); os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p + ".tmp", "w") as f:
        json.dump(rec, f, indent=1, sort_keys=True)
    os.replace(p + ".tmp", p)
    return rec


def main():
    global HOST, TOOLS
    ap = argparse.ArgumentParser()
    ap.add_argument("--bundle", required=True); ap.add_argument("--batch", required=True)
    ap.add_argument("--slots", type=int, default=6); ap.add_argument("--deadline-min", type=float, default=228)
    ap.add_argument("--memcap-kib", type=int, default=9437184)
    a = ap.parse_args()
    os.makedirs(REPO, exist_ok=True)
    with tarfile.open(a.bundle) as tf:
        tf.extractall(REPO)
    HOST = dict(imds(), hostname=socket.gethostname(), farm="azure-burst spot", image=sh("cat /etc/burst-image") or "openxc7 (no /etc/burst-image)")
    TOOLS = {"yosys": sh("yosys -V"), "nextpnr": sh("command -v nextpnr-xilinx || command -v nextpnr-himbaechel"),
             "chipdb_sha256": sh("sha256sum $ARTIX7_CHIPDB/chipdb-xc7a200t.bin | cut -c1-64"),
             "nextpnr_bin_sha256": sh("sha256sum $(readlink -f $NEXTPNR_XILINX_DIR/bin/nextpnr-himbaechel) | cut -c1-64"),
             "yosys_bin_sha256": sh("sha256sum $(readlink -f $YOSYS_NIX/bin/yosys) | cut -c1-64")}
    jobs = [json.loads(l) for l in open(a.batch) if l.strip()]
    bad = {k: TOOLS.get(k) for k, v in EXPECTED_SHA256.items() if TOOLS.get(k) != v}
    if bad:  # 13 Dec 2026: image 20261213-0553 had zero-byte store files and an empty 'yosys' "succeeded"
        for j in jobs:
            finish(j, {"schema": "azure_burst_job_receipt/1", "host": HOST, "tools": TOOLS, "cmd": j["cmd"],
                       "exit_code": None, "failure_class": "infra_error",
                       "note": f"toolchain hash mismatch on VM, nothing run: {bad}"})
        return 3
    with ThreadPoolExecutor(a.slots) as ex:
        recs = list(ex.map(lambda j: run_job(j, a.deadline_min * 60, a.memcap_kib), jobs))
    with open(os.path.join(OUT, "worker_done.json"), "w") as f:
        json.dump({"jobs": len(recs), "host": HOST, "tools": TOOLS, "wall_s": round(time.time() - T0, 1)}, f, indent=1)
    return 0


if __name__ == "__main__":
    sys.exit(main())
