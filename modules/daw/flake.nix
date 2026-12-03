{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    reaper-flake.url = "github:9Prestidigitator/reaper-flake";
  };

  outputs = { self, reaper-flake, ... }: {
    nixosModules.default = { pkgs, ... }: {
      imports = [];
    };

    homeManagerModules.default = { pkgs, ... }: {
      modules = [
        reaper-flake.homeModules.reaper
        ({ ... }: 
        {
          programs.reaper = {
            enable = true;

            extensions = {
              reapack.enable = true;
              sws = {
                enable = true;
                colors = [
                  "#F5E0E6"
                  "#F2CDCD"
                  "#F5C2E7"
                  "#CBA6F7"
                ];
              };
            };

            preferences = {
              general.startupSettings.showSplashScreenOnStartup = false;
              project.trackSendDefaults.trackVolumeFaderGain = -10.0;
              plugIns.reascript.python.enable = true;
            };
          };
        })
      ];
    };
  };
}
