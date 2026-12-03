{
  description = "Patrick's NixOS configuration";

  inputs = {
    nixpkgs = {
      url = "github:NixOS/nixpkgs/nixos-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nvf = {
      url = "path:./modules/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    keymapp = {
      url = "path:./modules/keymapp";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    terminal = {
      url = "path:./modules/terminal";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    development = {
      url = "path:./modules/development";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # daw = {
    #   url = "path:./modules/daw";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    reaper-flake = {
      url = "github:9Prestidigitator/reaper-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    bury-os = {
      url = "github:bury-os/bury-os";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    bury-os,
    nvf,
    keymapp,
    terminal,
    development,
    #    reaper-flake,
    ... } @inputs :
    let
      system = "x86_64-linux";

      username = "patrick";
      hostname = "nixos";
      homeDirectory = "/home/${username}";

      systemStateVersion = "26.05";
      homeStateVersion = "26.05";

      myConfig = {
        inherit
          username
          hostname
          homeDirectory
          systemStateVersion
          homeStateVersion
          ;
        };
    in {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = {
          inherit
            inputs
            myConfig
            ;
          };

        modules = [
          ./configuration.nix
          terminal.nixosModules.default
          development.nixosModules.default
          # daw.nixosModules.default
          keymapp.nixosModules.default
          bury-os.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              extraSpecialArgs = { inherit inputs myConfig; };
              backupFileExtension = "backup";
              overwriteBackup = true;

              # modules = [
              #   reaper-flake.homeModules.reaper
              #   ({ ... }: 
              #   {
              #     programs.reaper = {
              #       enable = true;
              #
              #       extensions = {
              #         reapack.enable = true;
              #         sws = {
              #           enable = true;
              #           colors = [
              #             "#F5E0E6"
              #             "#F2CDCD"
              #             "#F5C2E7"
              #             "#CBA6F7"
              #           ];
              #         };
              #       };
              #
              #       preferences = {
              #         general.startupSettings.showSplashScreenOnStartup = false;
              #         project.trackSendDefaults.trackVolumeFaderGain = -10.0;
              #         plugIns.reascript.python.enable = true;
              #       };
              #     };
              #   })
              # ];

              users.${myConfig.username} = import ./modules/home-manager;
            };
          }
          {
            services.blueman.enable = true;
          }
          {
            environment.systemPackages = [
              nvf.packages."${system}".default
            ];

            environment.variables = {
              EDITOR = "nvim";
              VISUAL = "nvim";
            };
          }
        ];
      };
    };
}
