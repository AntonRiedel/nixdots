{...}: {
  flake.modules.nixos.hyprland = {pkgs, ...}: {
    programs.uwsm.enable = true;

    programs.hyprland = {
      enable = true;
      withUWSM = true;
    };

    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    fonts.packages = with pkgs; [
      fira-code
      fira-code-symbols
      font-awesome
    ];

    services.displayManager.regreet = {
      enable = true;
      theme = {
        name = "Nordic";
        package = pkgs.nordic;
      };
      iconTheme = {
        name = "Nordzy";
        package = pkgs.nordzy-icon-theme;
      };
      cursorTheme = {
        name = "Nordzy-cursors";
        package = pkgs.nordzy-cursor-theme;
      };
      settings = {
        GTK = {
          application_prefer_dark_theme = true;
          theme_name = "Nordic";
          icon_theme_name = "Nordzy";
          cursor_theme_name = "Nordzy-cursors";
        };
      };
    };

    services.tlp.enable = false;
    services.gnome.gnome-keyring.enable = false;
    services.tuned.enable = true;
    services.upower.enable = true;

    environment.systemPackages = with pkgs; [
      wayland
      wayland-protocols
      wayland-utils
      xwayland
      xwayland-satellite
      swaybg
      wl-mirror
      iio-sensor-proxy
      adwaita-icon-theme
      wl-clipboard
      grim
      slurp
      swappy
      cliphist
      nwg-clipman
      kanshi
      hyprpolkitagent
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
      xdg-desktop-portal-hyprland
      noctalia
    ];
  };

  flake.modules.homeManager.hyprland = {
    pkgs,
    lib,
    ...
  }: {
    home.file.".icons/default".source = "${pkgs.vanilla-dmz}/share/icons/Vanilla-DMZ";

    xdg.configFile."hypr/hyprland.lua".source = ./hyprland.lua;

    xdg.configFile."hypr/plugins/split-monitor-workspaces".source = pkgs.fetchFromGitHub {
      owner = "zjeffer";
      repo = "split-monitor-workspaces";
      rev = "v0.55.4";
      # hash = lib.fakeHash;
      hash = "sha256-AIg6hxip9hP6XWIqpjQOIripCdJQvtKSEubV+qL8mF8=";
    };
  };
}
