# Bambu Studio via Flatpak (the nixpkgs build is rarely cached).
# Uses nix-flatpak to install the Flathub package declaratively.
{ inputs, config, ... }: {
  flake.modules.nixos.bambu-studio = { ... }: {
    imports = [
      inputs.nix-flatpak.nixosModules.nix-flatpak
      config.flake.modules.nixos.flatpak
    ];

    services.flatpak = {
      remotes = [{
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }];
      packages = [ "com.bambulab.BambuStudio" ];
      update.onActivation = false;
    };
  };
}
