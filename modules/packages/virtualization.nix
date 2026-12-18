{ ... }: {
  # Podman (with docker compat) + distrobox.
  flake.modules.nixos.containers = { pkgs, ... }: {
    virtualisation.podman = {
      enable       = true;
      dockerCompat = true;
    };

    environment.variables.CONTAINERS_DATABASE_BACKEND = "sqlite";

    environment.systemPackages = [ pkgs.distrobox ];
  };

  # libvirtd + QEMU/KVM. Currently not imported by any host.
  flake.modules.nixos.virtualization = { pkgs, ... }: {
    virtualisation.libvirtd = {
      enable = true;
      qemu = {
        package     = pkgs.qemu_kvm;
        swtpm.enable = true;
      };
    };

    users.users.anton.extraGroups = [ "libvirtd" ];

    environment.systemPackages = with pkgs; [
      virt-manager
      virtiofsd
    ];
  };
}
