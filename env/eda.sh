# Source to get the LibreLane 3.0.3 toolchain (Nix devshell, fossi binary cache).
# Generated from: nix print-dev-env "git+https://github.com/librelane/librelane?ref=refs/tags/3.0.3"
export DEVSHELL_DIR=/nix/store/gkwpkrlrkjppy58n26pscywdk0n6k35i-devshell-dir
export PATH=$DEVSHELL_DIR/bin:$PATH
export NIX_PYTHONPATH=/nix/store/5qhi22zib758klv5di7jvny5b48ckmw3-python3-3.13.9-env/lib/python3.13/site-packages
# LibreLane 3.0.3's ciel-enabled sky130A lives here on the EDA box.
export PDK_ROOT=/home/box/.ciel
