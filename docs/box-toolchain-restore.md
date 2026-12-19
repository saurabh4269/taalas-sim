# Box toolchain restore

This note lives in git so it survives a box replace. `/nix`, `/workspace/taalas-research/yosys-nix` (a gc-root symlink into `/nix/store`), and `/workspace/taalas-research/venv-fasm` do not.

After a box replace, run `fpga/restore_box_toolchain.sh` from a checkout of `origin/main` at `/workspace/taalas-research/taalas-sim`. Then start the one-at-a-time queue with `fpga/box_queue/run_reset_queue.sh` (see [box-run-queue.md](box-run-queue.md)).

## What is wiped, and what is kept

- **Wiped** (root disk): `/nix`. systemd is typically offline, so a multi-user Nix daemon install will not start. Use a **single-user** install of Nix on `/nix` (root disk). Do not bind-mount a store onto `/workspace`: that filesystem also holds the 8 GB swapfile and often has little free space.
- **Becomes a dangling symlink**: `/workspace/taalas-research/yosys-nix`. Recreate it with `nix build --out-link`. Do not treat a broken symlink as a working Yosys.
- **Wiped**: `/workspace/taalas-research/venv-fasm`. Recreate it with the Python 3.12 from Nix. **Never** put that venv on the global `PYTHONPATH` — a previous recovery did, and system Python 3.13 imported a 3.12 numpy and immediately failed the first queue start. Use `fpga/fasm2frames-wrap` (execs the venv only for that process).
- **Kept, but inactive after a reboot**: `/workspace/taalas-research/swapfile` (8 GB). Re-enable it with `sudo /sbin/swapon`. **Do not delete it.** If the file disappears (this happened on 7 Dec after it had already been re-enabled; about 8 GB of `/workspace` space came back), recreate an 8 GB swapfile at the same path (`fallocate`/`mkswap`/`swapon`) and keep it.
- **Source of truth**: `origin/main` on https://github.com/saurabh4269/taalas-sim. Re-clone or hard-reset to `origin/main` if the tree is broken or `logs/` is missing.
- **Do not resume**: `runs/fpga/full_fbg676_pretinystories/` (archived pre-TinyStories FBG676 route). Routability evidence only. No bitstream. The 29.22 MHz figure is a pre-route place estimate, not a routed or board-measured fmax. A place-stage wrapper exit 0 is not a successful place-and-route.

## Toolchain pieces the queue needs

1. Single-user Nix (`NIX_NO_SUDO=1` after install). The official installer needs `xz` (`sudo apt-get install -y xz-utils`). `sh /tmp/nix-install.sh --no-daemon`.
2. openXC7, via `NIX_NO_SUDO=1 OPENXC7_FLAKE='git+https://github.com/openXC7/toolchain-nix?rev=68a64b2137d6229599ae149f43c8dfa43235cd26' bash fpga/install_openxc7.sh`. That pin is in `toolchain/pins.json`. The install writes machine-local paths to gitignored `env/openxc7.sh`.
3. Yosys with built-in `read_slang` (Yosys ≥ 0.67; box recoveries have used nixpkgs `yosys` 0.71): `nix build --out-link /workspace/taalas-research/yosys-nix nixpkgs#yosys`. The repo flake's nixos-24.11 Yosys may be too old.
4. `python3.12` venv at `/workspace/taalas-research/venv-fasm` with cython, pyyaml, simplejson, intervaltree (and fasm, as needed). Wrapper: `fpga/fasm2frames-wrap`.

After the 13 Dec 2026 box replace, `venv-fasm` came back incomplete: `fasm` was missing, some pip files were zero bytes, and `pip install` failed (`pip --version` still passed). The restore script now probes `pip install --help` and recreates a venv whose pip is broken. `fpga/fasm2frames-wrap` used to run `python -m fasm2frames`, which is not installed in the venv, and prjxray's own `fasm2frames` failed because `env/openxc7.sh` puts the nix fasm package (no Cython `pyximport`) on `PYTHONPATH`. The wrapper now runs prjxray's `fasm2frames.py` with the venv interpreter and only the prjxray Python directory on that process's `PYTHONPATH`. fasm prints a warning and falls back to its pure-Python parser. The Nexys route runs with `NEXYS_PNR_ONLY=1` and does not call fasm2frames.
5. 8 GB swap enabled. Only one 200T `nextpnr-xilinx` job at a time (~2.5–3 GiB; the box has 16 GiB RAM plus this swap).
6. TinyStories weights: checkpoint `model_sha256` `ead5edb…`, intended `weights_hex_sha256` `964fe29f…` in `fpga/test_vectors/manifest.json`, 20,480 LUT cells. Leftover `fpga/gen/weights.hex` or `runs/tiny/bundle` can survive a copy-in and still be wrong — re-hash and regenerate (`compile/compile_tiny.py` then `fpga/gen_model.py --lut`) until `fpga/bitstream_init_gate.sh --lut fpga/gen/weight_rom_lut.sv` matches.
7. Nexys Video is `XC7A200T-1SBG484C`. `env/openxc7.sh` may default `CHIPDB` to `xc7a200tfbg676.bin`; `run_reset_queue.sh` must override it to `xc7a200tsbg484.bin`. Pins: clk R4, `cpu_resetn` G4 (active-low), UART V18/AA19, 8 LVCMOS25 LEDs.

A GitHub token, if required for flakes, stays in `NIX_CONFIG` / the environment. Never put a token on a command line. Never commit `env/openxc7.sh`, transcripts, secrets, or tokens.

## Queue start (after the tools above verify)

```sh
cd /workspace/taalas-research/taalas-sim
mkdir -p logs runs/fpga/full
# ignore a stale /workspace/taalas-research/logs/fpga_driver.pid from the dead FBG676 route
nohup setsid nice -n 19 bash fpga/box_queue/run_reset_queue.sh \
  > runs/fpga/full/queue.out 2>&1 &
```

The driver writes `logs/fpga_driver.pid` and `runs/fpga/full/status.log` (also `build.pid`). Jobs, strictly one 200T at a time: storage-width (`P_SWEEP_BOX` {1, 8, 32, 64, 128}, cap 4h), pack factorial, then the SBG484 TinyStories route behind the INIT gate (`NEXYS_PNR_ONLY=1` is fine until bitstream packing).
