{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, ... }: {
    nixosModules.default = { pkgs, ... }: {
      # Rider pulls in a local .NET SDK which will always be behind the officially distributed one.
      # The .NET SDK most likely also has vulnerabilities which is why the build will refuse to run.
      # This allows Rider to install even though it is flagged as vulnerable.
      nixpkgs.config.permittedInsecurePackages = [
        "rider-2026.2.4"
      ];

      environment.systemPackages = [
        pkgs.rider
      ];

      programs.nix-ld.enable = true;
      programs.nix-ld.libraries = with pkgs; [
        stdenv.cc.cc
        zlib
        openssl
        icu
        libunwind
      ];
    };

    homeManagerModules.default = { pkgs, system, config, ... }:
    let 
      dotnet-sdk = pkgs.dotnet-sdk_10;
      dotnet-runtime = pkgs.dotnet-runtime_10;
    in {
      home.sessionVariables = {
        DOTNET_ROOT = "${dotnet-sdk}/share/dotnet/";
      };

      home.sessionPath = [
        "${dotnet-sdk}/share/dotnet"
        "${config.home.homeDirectory}/.dotnet/tools"
      ];

      home.packages = with pkgs; [
        dotnet-sdk
        dotnet-runtime
      ];
    };
  };
}
