{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, ... }: {
    nixosModules.default = { pkgs, ... }: {
      # Since we're configuring ZSH at system-level, need to modify the aliases at that same level.
      programs.zsh.shellAliases = {
        k = "kubectl";
        
        # Run kind commands in the user scope (plays better with Podman's rootless containers)
        kind = "systemd-run --scope --user -p 'Delegate=yes' kind";
        kinder = "systemd-run --scope --user -p 'Delegate=yes' kinder";
        ctlptl = "DOCKER_HOST=unix://$XDG_RUNTIME_DIR/podman/podman.sock ctlptl";
        podman = "systemd-run --scope --user -p 'Delegate=yes' podman";
      };

      programs.bash.shellAliases = {
        k = "kubectl";
      };

      # Enable libvirtd
      # https://wiki.nixos.org/wiki/Libvirt
      virtualisation.libvirtd = {
        enable = true;
        allowedBridges = [ "virbr0" ];
      };

      # Enable virt-manager
      # https://wiki.nixos.org/wiki/Virt-manager
      programs.virt-manager.enable = true;

      # Trust virbr0 used by libvirt > dnsmasq for DNS and DHCP
      networking.firewall.trustedInterfaces = [ "virbr0" ];

      networking.firewall.interfaces.virbr0 = {
        allowedUDPPorts = [
          53
          67
        ];
        allowedTCPPorts = [
          22
          6443
        ];
      };

      # Required for kind to run node containers in rootless mode
      # https://kind.sigs.k8s.io/docs/user/rootless/
      systemd.services."user@".serviceConfig.Delegate = "yes";

      boot.kernelModules = [
        "ip6_tables"
        "ip6table_nat"
        "ip_tables"
        "iptable_nat"
      ];

      networking.nat = {
        enable = true;
        internalInterfaces = [ "virbr0" ];
      };

      environment.systemPackages = [
        pkgs.qemu
      ];

      # Enable UEFI firmware support for QEMU
      systemd.tmpfiles.rules = [ "L+ /var/lib/qemu/firmware - - - - ${pkgs.qemu}/share/quemu/firmware" ];
    };

    homeManagerModules.default = { pkgs, ... }: {
      # Wayland fix for virt-manager
      home.pointerCursor = {
        gtk.enable = true;
        package = pkgs.vanilla-dmz;
        name = "Vanilla-DMZ";
      };

      home.packages = with pkgs; [
        kubectl
        kubectx
        kind
        kubernetes-helm
        tilt
        k9s
        talosctl
        ctlptl
        quickemu # https://github.com/quickemu-project/quickemu
      ];
    };
  };
}
