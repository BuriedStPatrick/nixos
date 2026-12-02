{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };

        kinder = pkgs.buildGoModule {
          pname = "kinder";
          version = "1.6";

          src = pkgs.fetchFromGitHub {
            owner = "PatrykQuantumNomad";
            repo = "kinder";
            rev = "v1.6";
            hash = "sha256-XPaCn+XMlalkv056I7QTEzL/Z4O8TbOJLY61MV+Om30=";
          };

          vendorHash = "sha256-QKk5KcLtrOEmgeXwS8PfGuy7YUv7IEhDUfJBTEdxGzg=";

          subPackages = [ "cmd/kind" ];

          postInstall = ''
            mv $out/bin/kind $out/bin/kinder
          '';

          ld_flags = [
            "-s"
            "-w"
          ];

          meta = {
            description = "Enhanced kind runtime with preconfigured Kubernetes addons";
            homepage = "https://github.com/PatrykQuantumNomad/kinder";
            license = pkgs.lib.licenses.asl20;
            mainProgram = "kinder";
          };
        };
      in {
        packages.default = kinder;
        packages.kinder = kinder;

        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.go_1_25
            pkgs.gopls
            pkgs.gotools
          ];
        };
      }
    );
}