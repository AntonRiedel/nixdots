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

  # RDP for a Plasma session via KRdp, on a KWin virtual monitor (works without
  # a physical screen). The traffic is TLS-encrypted, so no SSH tunnel is needed.
  #
  # RDP login is "<your user name>" + the password in
  # ~/.config/krdp/password (separate from the system password; KRdp can't
  # use PAM). A self-signed TLS certificate is created there on first start, so
  # clients only have to trust it once. The service won't start until the
  # password file exists.
  #
  # Listens on 127.0.0.1 only; reach it through an SSH tunnel:
  #   ssh -L 3389:localhost:3389 silver   then RDP to localhost:3389
  # (krfb-virtualmonitor above is view-only: it sends input through a portal
  # session it never creates, so keyboard and mouse don't work.)
  # Don't also enable "Remote Desktop" in System Settings: that starts a
  # second krdpserver on the same port.
  flake.modules.nixos.plasma-rdp =
    { pkgs, ... }:
    let
      openssl = "${pkgs.openssl}/bin/openssl";
      start = pkgs.writeShellScript "krdpserver-start" ''
        dir="$HOME/.config/krdp"
        if [ ! -f "$dir/cert.pem" ]; then
          ${openssl} req -x509 -newkey rsa:3072 -nodes -days 3650 \
            -subj "/CN=krdp" -keyout "$dir/key.pem" -out "$dir/cert.pem"
          chmod 600 "$dir/key.pem"
        fi
        exec ${pkgs.kdePackages.krdp}/bin/krdpserver \
          --plasma \
          --address 127.0.0.1 \
          --quality 100 \
          --static-quality \
          --virtual-monitor 1920x1080@1 \
          --certificate "$dir/cert.pem" \
          --certificate-key "$dir/key.pem" \
          --username "$USER" \
          --password "$(cat "$dir/password")"
      '';

      # KWin sometimes picks (and then remembers) a huge scale such as 300% for
      # the virtual output, overriding the "@1" above. Force 100% once it exists.
      fixScale = pkgs.writeShellScript "krdp-fix-scale" ''
        doctor=${pkgs.kdePackages.libkscreen}/bin/kscreen-doctor
        for _ in $(seq 30); do
          ids=$($doctor -j 2>/dev/null \
            | ${pkgs.jq}/bin/jq -r '.outputs[] | select(.name | startswith("Virtual-")) | .id')
          if [ -n "$ids" ]; then
            for id in $ids; do $doctor "output.$id.scale.1"; done
            exit 0
          fi
          sleep 1
        done
        echo "no virtual output appeared; scale left unchanged" >&2
      '';
    in
    {
      environment.systemPackages = [ pkgs.kdePackages.krdp ];

      systemd.user.services.krdp-virtualmonitor = {
        description = "RDP server on a KWin virtual monitor";
        wantedBy = [ "graphical-session.target" ];
        partOf = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];
        unitConfig.ConditionPathExists = "%h/.config/krdp/password";
        serviceConfig = {
          ExecStart = start;
          # "-" : a failed scale fix must not take the RDP server down.
          ExecStartPost = "-${fixScale}";
          Restart = "on-failure";
          RestartSec = 5;
        };
      };

      # A remote-access box that falls asleep is unreachable.
      systemd.sleep.settings.Sleep = {
        AllowSuspend = "no";
        AllowHibernation = "no";
        AllowHybridSleep = "no";
        AllowSuspendThenHibernate = "no";
      };
    };
}
