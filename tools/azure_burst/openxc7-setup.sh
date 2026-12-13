#!/usr/bin/env bash
# Runs as root on a stock Ubuntu 24.04 burst VM; build-image.sh then captures the VM as the "openxc7" image.
# Unpacks the exact Nix store closure exported from the taalas-sim box (byte-identical binaries):
#   openXC7 toolchain-nix rev 68a64b2137d6229599ae149f43c8dfa43235cd26 -> nextpnr-1.0.0 (nextpnr-himbaechel /
#   nextpnr-xilinx), nextpnr-xilinx-chipdb-1.0.0 (xc7a50t/100t/200t), prjxray-0.9.2, python3.12-fasm;
#   Yosys 0.71 (nixpkgs, /nix/store/xngv22p0rslhvxkqq96cpcn4fv6ayfaz-yosys-0.71); python3-3.12.16.
# Inputs (uploaded next to this script): closure/part.* (split tar.zst of 'nix-store -qR' of those paths)
# and closure/SHA256. No Nix daemon is needed: the binaries reference /nix/store paths directly.
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive
HERE=$(cd "$(dirname "$0")" && pwd)
cloud-init status --wait >/dev/null || true
apt-get update -qq
apt-get install -y -qq ffmpeg python3-venv python3-pip rsync jq git curl zstd xz-utils time unzip \
  fonts-noto-core libraqm0 imagemagick >/dev/null
curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=/usr/local/bin UV_NO_MODIFY_PATH=1 sh
C=$HERE/closure; [ -d "$C" ] || C=$HERE
( cd "$C" && cat part.00 part.01 part.02 part.03 part.04 | sha256sum | awk '{print $1}' > /tmp/got )
grep -q "$(cat /tmp/got)  openxc7-closure.tar.zst" "$C/SHA256"
mkdir -p /nix/store
cat "$C"/part.00 "$C"/part.01 "$C"/part.02 "$C"/part.03 "$C"/part.04 | zstd -dc | tar -C / -xf -
NP=/nix/store/im4fl89kifhj4kbf53dmq0m99k143l56-nextpnr-1.0.0
DB=/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0
PX=/nix/store/9d8r7i2cs9mwy2r97masmgm2yqsi2whv-prjxray-0.9.2
FA=/nix/store/4ycq35ighvm51pqjnf1lyy466pbdviyb-python3.12-fasm
YO=/nix/store/xngv22p0rslhvxkqq96cpcn4fv6ayfaz-yosys-0.71
PY=/nix/store/p1wbfmn34mww6vad5wghzjbay5msflv1-python3-3.12.16
cat > /etc/profile.d/burst-openxc7.sh <<P
export BURST_OPENXC7_IMAGE=1
export NEXTPNR_XILINX_DIR=$NP
export ARTIX7_CHIPDB=$DB
export CHIPDB=\${CHIPDB:-$DB/xc7a200tsbg484.bin}
export PRJXRAY_DB_DIR=$NP/share/nextpnr/external/prjxray-db
export PRJXRAY=$PX FASM=$FA YOSYS_NIX=$YO PY312_NIX=$PY
export PATH=$NP/bin:$YO/bin:$PX/bin:$FA/bin:\$PATH
P
cp /etc/profile.d/burst-openxc7.sh /opt/openxc7-env.sh
. /etc/profile.d/burst-openxc7.sh
$YO/bin/yosys -V
$YO/bin/yosys -q -p "help read_slang" >/dev/null
$NP/bin/nextpnr-himbaechel --version 2>&1 | head -2 || true
ls $NP/bin
sha256sum $DB/chipdb-xc7a200t.bin
{ echo "openxc7 $(date -u +%F) toolchain-nix 68a64b2137d6229599ae149f43c8dfa43235cd26 closure sha256 $(cat /tmp/got)";
  echo "nextpnr $NP"; echo "chipdb $DB $(sha256sum $DB/chipdb-xc7a200t.bin | cut -c1-64)"; echo "yosys $($YO/bin/yosys -V)"; } > /etc/burst-image
apt-get clean; rm -rf /var/lib/apt/lists/* /tmp/*
cat /etc/burst-image
sync  # build-image.sh deallocates right after; unflushed files came back zero-byte in 20261213-0553
