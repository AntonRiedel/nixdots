{
  config,
  inputs,
  ...
}:
let
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in
{
  configurations.nixos.silver.module =
    { lib, ... }:
    {
      imports = [
        inputs.home-manager.nixosModules.home-manager

        # hardware settings (Ryzen 7 5700G APU, NVMe)
        inputs.nixos-hardware.nixosModules.common-cpu-amd
        inputs.nixos-hardware.nixosModules.common-gpu-amd
        inputs.nixos-hardware.nixosModules.common-pc-ssd
        nixos.boot
        nixos.silver-filesystem
        nixos.networkmanager
        nixos.audio
        nixos.locale
        nixos.zsh
        nixos.ssh

        # nix settings
        nixos.nix-settings
        nixos.nixpkgs
        nixos.home-manager-defaults
        nixos.nh

        # user settings
        nixos.user-anton

        # desktop + headless remote access
        nixos.plasma
        nixos.plasma-rdp
        nixos.packages
        nixos.containers # podman + distrobox (alice container)
        nixos.tailscale
        nixos.fwupd
      ];

      # host settings
      networking.hostName = "silver";
      boot.initrd.availableKernelModules = [
        "nvme"
        "xhci_pci"
        "ahci"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];
      boot.kernelModules = [ "kvm-amd" ];
      hardware.enableRedistributableFirmware = true;
      hardware.cpu.amd.updateMicrocode = true;

      # Plasma ships its own network applet.
      programs.nm-applet.enable = lib.mkForce false;

      # No monitor attached: log straight into Plasma so KWin is running for
      # remote access, and log back in automatically if the session is ended.
      services.displayManager = {
        defaultSession = "plasma";
        autoLogin = {
          enable = true;
          user = "anton";
        };
      };
      services.displayManager.sddm.autoLogin.relogin = true;

      nixpkgs.hostPlatform = "x86_64-linux";
      system.stateVersion = "26.11";
      home-manager.users.anton = {
        imports = [
          hm.anton
          hm.ghostty
          hm.bash
          hm.zsh
          hm.alias
          hm.tmux
          hm.fzf
          hm.git
          hm.ai
          hm.neovim
          hm.firefox
          hm.cli-packages
          hm.dev-packages
          hm.alice
        ];
      };
    };
}
