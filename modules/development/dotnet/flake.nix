{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, ... }: {
    nixosModules.default = { pkgs, ... }: {
    };

    homeManagerModules.default = { pkgs, ... }:
    let 
      dotnet-sdk = pkgs.dotnet-sdk_10;
      dotnet-runtime = pkgs.dotnet-runtime_10;
    in {
      home.sessionVariables = {
        DOTNET_ROOT = "${dotnet-sdk}/share/dotnet/";
      };

      home.sessionPath = [
        "${dotnet-sdk}/share/dotnet"
        "${dotnet-sdk}/share/dotnet/tools"
      ];

      home.packages = with pkgs; [
        dotnet-sdk
        dotnet-runtime
      ];
    };
  };
}
