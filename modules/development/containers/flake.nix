{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, ... }: {
    nixosModules.default = { pkgs, ... }: {
      virtualisation.docker = {
        enable = true;
        # storageDriver = "btrfs";

        rootless = {
          enable = true;

          # Sets the DOCKER_HOST env var to the rootless socket instead
          setSocketVariable = true;
        };
      };

      # Since we're configuring ZSH at system-level, need to modify the aliases at that same level.
      programs.zsh.shellAliases = {
        lazy = "lazydocker";
      };

      programs.bash.shellAliases = {
        lazy = "lazydocker";
      };
    };

    homeManagerModules.default = { pkgs, ... }: {
      home.packages = with pkgs; [
        lazydocker
        docker-compose
      ];
    };
  };
}
