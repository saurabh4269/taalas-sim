# taalas-sim artifact image. Build:
#   docker build -f docker/Dockerfile --target quick -t taalas-sim-quick .
#   docker build -f docker/Dockerfile --target toolchain -t taalas-sim-toolchain .
#
# The toolchain stage builds openXC7 nextpnr from flake.nix (cold build can take hours;
# use CI GHA cache or a warm nix store).

ARG NIX_IMAGE=nixos/nix:2.24.9
FROM ${NIX_IMAGE} AS nix-base
RUN nix-env -iA cacert git
ENV SSL_CERT_FILE=/root/.nix-profile/etc/ssl/certs/ca-bundle.crt

FROM nix-base AS toolchain-build
WORKDIR /src
COPY flake.nix toolchain/pins.json ./
# Lock file is optional until first `nix flake update` on a maintainer machine.
COPY flake.lock* ./
RUN nix config set experimental-features "nix-command flakes" && \
    nix build .#artifact-quick --print-build-logs && \
    nix build .#openxc7-nextpnr --print-build-logs || \
    echo "warning: openxc7-nextpnr build failed; quick target still works"

FROM ubuntu:24.04 AS quick
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential ca-certificates git python3 python3-pip python3-venv verilator make && \
    rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY . /src
RUN python3 -m venv /src/.venv && \
    .venv/bin/pip install --no-cache-dir -r requirements.txt && \
    .venv/bin/python fpga/box_queue/manifest.py --write /tmp/manifest.json || true
# Record distro tool versions for receipts (not a substitute for nix pins).
RUN verilator --version | head -1 > /src/toolchain/.docker-verilator-version || true
ENV PATH=/src/.venv/bin:$PATH
CMD ["make", "artifact-quick"]

FROM quick AS toolchain
COPY --from=toolchain-build /nix/store /nix/store
COPY flake.nix toolchain/pins.json /src/
ENV PATH="/nix/var/nix/profiles/default/bin:${PATH}"
CMD ["bash", "-lc", "nix --version && make artifact-quick"]