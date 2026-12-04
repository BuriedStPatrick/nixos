{
  description = "Google Drive";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, ... }: {
    nixosModules.default = { pkgs, ... }: {
      programs.fuse = {
        enable = true;
        userAllowOther = true;
      };
    };

    homeManagerModules.default = import ./google-drive.nix;
  };
}