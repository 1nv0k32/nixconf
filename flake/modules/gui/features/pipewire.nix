{ ... }:
{
  services.pipewire = {
    enable = true;
    audio.enable = true;
    alsa.enable = true;
    pulse.enable = true;
    extraConfig.pipewire."92-allowed-rates" = {
      "context.properties" = {
        "default.clock.allowed-rates" = [
          44100
          48000
          88200
          96000
          176400
          192000
        ];
      };
    };
    extraConfig.pipewire."93-resample" = {
      "stream.properties" = {
        "resample.quality" = 10;
      };
    };
    extraConfig.pipewire-pulse."93-resample" = {
      "stream.properties" = {
        "resample.quality" = 10;
      };
    };
    wireplumber.extraConfig."11-bluetooth-policy" = {
      "wireplumber.settings" = {
        "bluetooth.autoswitch-to-headset-profile" = false;
      };
    };
  };
}
