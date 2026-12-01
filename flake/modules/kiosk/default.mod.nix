{
  flake.nixosModules.kiosk =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      user = "kiosk";
      url = "http://ha.${config.networking.domain}";
      browser = pkgs.writeShellScript "kiosk-browser" ''
        exec ${lib.getExe pkgs.chromium} \
          --kiosk \
          --ozone-platform=wayland \
          --no-first-run \
          --noerrdialogs \
          --disable-infobars \
          --disable-session-crashed-bubble \
          --disable-features=Translate,TouchpadOverscrollHistoryNavigation \
          --overscroll-history-navigation=0 \
          --disable-pinch \
          --password-store=basic \
          --check-for-update-interval=31536000 \
          ${url}
      '';
    in
    {
      users.users.${user} = {
        isNormalUser = true;
        description = "Kiosk display";
      };

      services.cage = {
        enable = true;
        inherit user;
        program = browser;
        extraArguments = [ "-d" ];
      };

      # cage exits with the browser; bring both back instead of leaving the screen blank
      systemd.services."cage-tty1" = {
        wants = [ "network-online.target" ];
        after = [ "network-online.target" ];
        serviceConfig = {
          Restart = "always";
          RestartSec = 5;
        };
      };

      fonts.enableDefaultPackages = true;
    };
}
