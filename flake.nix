{
  description = "Pinned EDA toolchain for taalas-sim FCCM artifact (openXC7, LibreLane, Verilator)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
    openxc7.url = "github:openXC7/toolchain-nix/68a64b2137d6229599ae149f43c8dfa43235cd26";
    openxc7.flake = true;
  };

  outputs = { self, nixpkgs, openxc7 }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forEach = f: nixpkgs.lib.genAttrs systems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          xc = openxc7.packages.${system};
        in f { inherit pkgs system; xc; });
    in {
      formatter = forEach ({ pkgs, ... }: pkgs.nixfmt-classic);

      packages = forEach ({ pkgs, xc, system, ... }: {
        default = self.packages.${system}.artifact-quick;

        # Fast AE path: Python checks + Verilator sim (under docker/CI artifact job).
        artifact-quick = pkgs.symlinkJoin {
          name = "taalas-artifact-quick";
          paths = with pkgs; [ verilator python312 python312Packages.pip git ];
        };

        # Full box-style Xilinx flow (built from openXC7 flake; may take hours cold).
        openxc7-nextpnr = xc.nextpnr;
        openxc7-chipdb-artix7 = xc.nextpnr-xilinx-chipdb.artix7;
        prjxray-db = xc.prjxray-db;

        yosys = pkgs.yosys;

        # SKY130 via Nix is available through LibreLane's own flake; source env/eda.sh on the box.
        librelane-pin = pkgs.writeTextFile {
          name = "librelane-pin";
          text = builtins.toJSON {
            tag = "3.0.3";
            url = "git+https://github.com/librelane/librelane?ref=refs/tags/3.0.3";
          };
        };
      });

      devShells = forEach ({ pkgs, system, ... }: {
        default = pkgs.mkShell {
          name = "taalas-sim-eda";
          packages = [
            self.packages.${system}.artifact-quick
            pkgs.yosys
            self.packages.${system}.openxc7-nextpnr
          ];
          shellHook = ''
            echo "taalas-sim: see toolchain/pins.json and docs/ARTIFACT.md"
            if command -v nextpnr-xilinx >/dev/null; then
              nextpnr-xilinx --version 2>&1 | head -3 || true
            fi
          '';
        };
      });
    };
}