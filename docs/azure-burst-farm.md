# Azure Spot build farm (tools/azure_burst)

Extra open-flow (Yosys + nextpnr-xilinx) capacity for the S0 queue, on Azure **Spot** VMs started with
Saurabh's `burst` CLI. Added 13 Dec 2026 for the FCCM 2027 compute crunch.

## Rules
- **Spot only, centralindia only.** `farm.py` always passes `--spot -r centralindia`; with `--spot`, `burst`
  fails instead of falling back to normal price. Spot quota is 32 vCPU there (3 elsewhere).
- At most 2 D16 VMs at once (2 x 16 = 32 vCPU), explicit TTL on every VM (default 240 min, ceiling 480).
- burst limits (3 jobs, 64 vCPU/job, ₹3000/month) and the ₹5000 Azure budget kill switch are never changed
  by agents. If burst refuses (lock, cap, quota), stop and tell Saurabh.
- Farm receipts are execution receipts. A routed number from the farm is **nextpnr-timed** with the farm host
  recorded (`host.vm_size`, `host.region`, `host.priority`, `host.image`), exactly as on the box.

## Image `openxc7`
Recipe: `~/.config/azure-burst/images/openxc7-setup.sh` on the Mac (copy in `tools/azure_burst/openxc7-setup.sh`).
It unpacks the box's own Nix store closure (84 store paths, 424 MB tar.zst, sha256
`45fa0fa6…0b58`) so the binaries are byte-identical to the box:

| Tool | Store path |
|---|---|
| nextpnr-xilinx 1.0.0 (openXC7 toolchain-nix 68a64b2137d6229599ae149f43c8dfa43235cd26) | `im4fl89k…-nextpnr-1.0.0` |
| chipdb (xc7a200tsbg484 → chipdb-xc7a200t.bin) | `aikwnf09…-nextpnr-xilinx-chipdb-1.0.0` |
| prjxray 0.9.2, python3.12-fasm | `9d8r7i2c…`, `4ycq35ig…` |
| Yosys 0.71 (read_slang) | `xngv22p0…-yosys-0.71` |

Rebuild: export the closure on the box (`nix-store -qR <paths> | tar | zstd`, split under 100 MiB), copy the parts
to `~/burst-work/openxc7/closure/` on the Mac, then

```bash
BURST_RUN_ARGS=--spot BURST_IMAGE_TTL=90 BURST_IMAGE_INPUTS=~/burst-work/openxc7/closure \
  ~/.config/azure-burst/images/build-image.sh openxc7 centralindia
```

## Running a queue
```bash
# on the Mac
python3 farm.py plan jobs.jsonl                         # projected batches, VM-hours, non-farmable jobs
python3 farm.py run  jobs.jsonl --bundle repo.tgz --state ~/burst-work/farm/<run>
python3 farm.py pack --state ~/burst-work/farm/<run> <run>.tgz
# copy <run>.tgz to the box (CopyToBox, ≤100 MiB per file), then on the box
python3 tools/azure_burst/farm.py ingest <run>.tgz runs/azure_burst/<run>
```
`repo.tgz` is a snapshot of the repo plus generated inputs (`git archive` + `fpga/gen`); each job's `cmd` runs with
`bash -lc` in its root under `fpga/box_queue/run_memcap.sh` (9 GiB). Declared `outputs` come back per job.

Packing: 6 jobs per D16 (6 x 9 GiB + 6 GiB reserve ≤ 64 GiB; ≤ 1 job per 2 vCPU). Batches are kept to a
projected 150 min makespan so one eviction loses at most one batch.

## Eviction, TTL and retries
- State lives in `<state>/attempts/<job>.<n>.json` (every attempt) and `<state>/receipts/<job>.json` (final).
- A job with a final receipt never runs again (re-running `farm.py run` is safe).
- No receipt back from a VM → `failure_class: spot_eviction` (or `infra_error`), `counted_as_result: false`,
  retried up to 3 times. The worker kills jobs 12 min before the VM TTL → `ttl_preempt`, also retried.
- A job that ran and failed (non-zero exit, `memcap_kill`) is a final **failure receipt**, never a result.

## What cannot run here
Full-model 200T routes (~30 h each, W23) exceed the 480-min TTL and stay on the box, one at a time.
Jobs with `est_min` above the TTL budget are marked `not_farmable` by `farm.py` and left for the box.


## Parity check (13 Dec 2026)
P=128 dist OOC storage build, same command as the box (default nextpnr seed, `--freq 100000000`, chipdb
xc7a200tsbg484), run on a Spot Standard_D16as_v5 in centralindia from image `burst-openxc7-20261213-0610`.
Tool hashes on the VM matched the box (chipdb `3de06982…`, nextpnr `ff8f90e4…`, yosys `6d045638…`).

| | Box (runs/fpga/p_storage_P128_dist) | Farm A: box netlist → nextpnr | Farm B: Yosys → nextpnr |
|---|---|---|---|
| SLICE_LUTX | 9,671 | 9,671 | 9,671 |
| Pre-route fmax (estimate) | 78.09 MHz | 78.09 MHz | 78.09 MHz |
| Routed fmax (nextpnr-timed) | 70.09 MHz | 70.09 MHz | 70.09 MHz |
| netlist.json sha256 | 3a3d9550… | (box file) | f22e9539… (differs) |
| routed.json sha256 | 0bb30f76… | 0bb30f76… (identical) | d44570cc… (differs) |
| routed.fasm sha256 | 47928033… | 47928033… (identical) | 47928033… (identical) |
| nextpnr wall / peak RSS | 141 s / 2,398,692 KB | 136 s / 2,409,416 KB | 137 s / 2,409,612 KB |

Routing the box's netlist is byte-identical. Re-synthesising gives a JSON netlist with different bytes but the
same placed-and-routed fabric (identical FASM). The byte difference is not yet diagnosed (likely non-functional
JSON content such as attributes/paths), so compare farm results on FASM or on the timing/resource numbers, not
on netlist.json bytes. nextpnr exits 1 when a design misses the `--freq` target, so the farm records that as a
non-zero-exit final receipt; the job's own receipt writer decides timing-met vs timing-missed.

The first image (20261213-0553) came back with zero-byte files in /nix/store (unflushed disk at capture) and an
empty "yosys" that exited 0. Fixed by `sync` before capture, and `vm_worker.py` now refuses to run (infra_error,
retried, never a result) unless the VM's chipdb/nextpnr/yosys hashes match the box.

