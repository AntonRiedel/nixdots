{ ... }:
{
  # KDE Plasma 6 (Wayland-only since 6.8).
  flake.modules.nixos.plasma =
    { pkgs, ... }:
    {
      services.desktopManager.plasma6.enable = true;
      services.displayManager.sddm = {
        enable = true;
        wayland.enable = true;
      };
      environment.plasma6.excludePackages = with pkgs.kdePackages; [
        elisa
        khelpcenter
      ];
    };

  # Headless remote desktop for a Plasma session.
  #
  # Plasma 6.8 has no X11 session anymore, so x11vnc / Xvnc are out. Instead
  # krfb-virtualmonitor asks KWin to create a *virtual output* and serves it
  # over VNC — no physical monitor needed.
  #
  # krfb cannot bind to localhost only, so port 5900 is deliberately NOT opened
  # in the firewall: reach it through an SSH tunnel:
  #   ssh -L 5900:localhost:5900 silver   then connect a VNC client to localhost:5900
  #
  # The VNC password is read from ~/.config/krfb-virtualmonitor/password
  # (kept out of the world-readable nix store). The service won't start until
  # that file exists.
  flake.modules.nixos.plasma-vnc =
    { pkgs, ... }:
    let
      start = pkgs.writeShellScript "krfb-virtualmonitor-start" ''
        exec ${pkgs.kdePackages.krfb}/bin/krfb-virtualmonitor \
          --name vnc \
          --resolution 1920x1080 \
          --port 5900 \
          --password "$(cat "$HOME/.config/krfb-virtualmonitor/password")"
      '';
    in
    {
      environment.systemPackages = [ pkgs.kdePackages.krfb ];

      systemd.user.services.krfb-virtualmonitor = {
        description = "VNC server on a KWin virtual monitor";
        wantedBy = [ "graphical-session.target" ];
        partOf = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];
        unitConfig.ConditionPathExists = "%h/.config/krfb-virtualmonitor/password";
        serviceConfig = {
          ExecStart = start;
          Restart = "on-failure";
          RestartSec = 5;
        };
      };

      # A headless box that falls asleep is unreachable.
      systemd.sleep.settings.Sleep = {
        AllowSuspend = "no";
        AllowHibernation = "no";
        AllowHybridSleep = "no";
        AllowSuspendThenHibernate = "no";
      };
    };
}
