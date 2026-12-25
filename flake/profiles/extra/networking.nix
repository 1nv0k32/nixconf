{ config, lib, ... }:
{
  networking.networkmanager = {
    enable = lib.mkDefault (!config.networking.useNetworkd && !config.systemd.network.enable);
    wifi.backend = "iwd";
    dns = "systemd-resolved";
    settings.main = {
      no-auto-default = "*";
      systemd-resolved = true;
    };
    ensureProfiles.profiles.wired = {
      connection = {
        id = "Wired";
        type = "ethernet";
        autoconnect = true;
      };
      ethernet.auto-negotiate = true;
      ipv4.method = "auto";
      ipv6.method = "auto";
    };
  };
}
