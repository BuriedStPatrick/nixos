{
  description = "Patrick's NixOS configuration";

  inputs = {
    nixpkgs = {
      url = "github:NixOS/nixpkgs/nixos-26.11";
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

    google-drive = {
      url = "path:./modules/google-drive";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # daw = {
    #   url = "path:./modules/daw";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    reaper-flake = {
      url = "github:9Prestidigitator/reaper-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    bury-os = {
      url = "github:bury-os/bury-os";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    secureboot = {
      url = "path:./modules/secureboot";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    musnix = {
      url = "github:musnix/musnix";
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
    google-drive,
    sops-nix,
    secureboot,
    musnix,
    ... } @inputs :
    let
      system = "x86_64-linux";

      username = "patrick";
      hostname = "nixos";
      homeDirectory = "/home/${username}";

      systemStateVersion = "26.11";
      homeStateVersion = "26.11";
      pkgs = import nixpkgs { inherit system; };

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
      nixosConfigurations.bladestealth = nixpkgs.lib.nixosSystem {
        inherit system;


        specialArgs = {
          inherit
            inputs
            myConfig
            ;
          };

        modules = [
          ./hosts/bladestealth
          musnix.nixosModules.musnix
          google-drive.nixosModules.default
          terminal.nixosModules.default
          development.nixosModules.default
          bury-os.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              extraSpecialArgs = { inherit inputs myConfig; };
              backupFileExtension = "backup";
              overwriteBackup = true;

              sharedModules = [
                sops-nix.homeManagerModules.sops
              ];

              users.${myConfig.username} = {
                sops.age.keyFile = "${myConfig.homeDirectory}/.config/sops/age/keys.txt";

                services.google-drive = {
                  enable = true;
                  mountPoint = "${myConfig.homeDirectory}/GDrive";
                  cacheSize = "25G";
                };

                imports = [
                  ./modules/home-manager
                ];
              };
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

      nixosConfigurations.desktop = nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = {
          inherit
            inputs
            myConfig
            ;
          };

        modules = [
          ./hosts/desktop
          google-drive.nixosModules.default
          terminal.nixosModules.default
          development.nixosModules.default
          bury-os.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            musnix = {
              enable = true;
              kernel.realtime = true;
              kernel.packages = pkgs.linuxPackages;
            };

            environment.systemPackages = [
              pkgs.msr-tools
              pkgs.linuxKernel.packages.linux_6_18.turbostat
            ];

            home-manager = {
              extraSpecialArgs = { inherit inputs myConfig; };
              backupFileExtension = "backup";
              overwriteBackup = true;

              sharedModules = [
                sops-nix.homeManagerModules.sops
              ];

              users.${myConfig.username} = {
                sops.age.keyFile = "${myConfig.homeDirectory}/.config/sops/age/keys.txt";

                services.google-drive = {
                  enable = true;
                  mountPoint = "${myConfig.homeDirectory}/GDrive";
                  cacheSize = "25G";
                };

                imports = [
                  ./modules/home-manager
                ];
              };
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

      nixosConfigurations.thinkpad = nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = {
          inherit
            inputs
            myConfig
            ;
          };

        modules = [
          ./hosts/thinkpad
          secureboot.nixosModules.default
          terminal.nixosModules.default
          development.nixosModules.default
          keymapp.nixosModules.default
          bury-os.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              extraSpecialArgs = { inherit inputs myConfig; };
              backupFileExtension = "backup";
              overwriteBackup = true;

              sharedModules = [
                sops-nix.homeManagerModules.sops
              ];

              users.${myConfig.username} = {
                imports = [
                  ./modules/home-manager
                ];
              };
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
