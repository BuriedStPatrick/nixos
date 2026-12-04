{ config, lib, pkgs, ...}:

let
  cfg = config.services.google-drive;

  mountScript = pkgs.writeShellScript "google-drive-mount" ''
    set -euo pipefail

    # Create mount directory
    mkdir -p ${lib.escapeShellArg cfg.mountPoint}

    # Copy decrypted configuration to a writable runtime location.
    # rclone updates its OAuth token when refreshing it.
    install -m 600 \
      ${lib.escapeShellArg config.sops.secrets.google-drive-rclone.path} \
      "$XDG_RUNTIME_DIR/google-drive-rclone.conf"

    export PATH="/run/wrappers/bin:${lib.makeBinPath [ pkgs.fuse3 pkgs.coreutils ]}:$PATH"

    exec ${pkgs.rclone}/bin/rclone mount \
      ${lib.escapeShellArg cfg.remote} \
      ${lib.escapeShellArg cfg.mountPoint} \
      --config="$XDG_RUNTIME_DIR/google-drive-rclone.conf" \
      --vfs-cache-mode full \
      --vfs-cache-max-size ${lib.escapeShellArg cfg.cacheSize}
  '';
in
{
  options.services.google-drive = {
    enable = lib.mkEnableOption "Google Drive mount";

    mountPoint = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/GDrive";
      description = "Directory where Google Drive is mounted.";
    };

    remote = lib.mkOption {
      type = lib.types.str;
      default = "gdrive:";
      description = "rclone remote to mount.";
    };

    cacheSize = lib.mkOption {
      type = lib.types.str;
      default = "10G";
      description = "The VFS cache size.";
    };
  };

  config = lib.mkIf cfg.enable {
    sops.secrets.google-drive-rclone = {
      sopsFile = ./secrets/google-drive.yaml;
      key = "rclone-config";
      format = "yaml";
      mode = "0400";
    };

    systemd.user.services.google-drive = {
      Unit = {
        Description = "Google Drive mount";
        Requires = ["sops-nix.service"];
        After = ["sops-nix.service"];
      };

      Service = {
        Type = "simple";
        ExecStart = "${mountScript}";
        Restart = "on-failure";
        RestartSec = "10s";
      };

      Install.WantedBy = [ "default.target" ];
    };
  };
}
