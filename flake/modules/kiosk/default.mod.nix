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
        exec ${lib.getExe config.programs.firefox.finalPackage} --kiosk ${url}
      '';
    in
    {
      users.users.${user} = {
        isNormalUser = true;
        description = "Kiosk display";
      };

      programs.firefox = {
        enable = true;
        policies = {
          DisableTelemetry = true;
          DisableFirefoxStudies = true;
          DisablePocket = true;
          DontCheckDefaultBrowser = true;
          OverrideFirstRunPage = "";
          OverridePostUpdatePage = "";
          UserMessaging = {
            ExtensionRecommendations = false;
            FeatureRecommendations = false;
            SkipOnboarding = true;
            MoreFromMozilla = false;
          };
        };
        preferences = {
          "browser.aboutwelcome.enabled" = false;
          "browser.sessionstore.resume_from_crash" = false;
          "browser.translations.automaticallyPopup" = false;
          "datareporting.policy.dataSubmissionPolicyBypassNotification" = true;
          # touch screen: no pinch zoom or swipe history navigation
          "apz.allow_zooming" = false;
          "apz.overscroll.enabled" = false;
          "browser.gesture.swipe.left" = "";
          "browser.gesture.swipe.right" = "";
        };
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
