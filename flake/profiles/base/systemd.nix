{ ... }:
let
  SYSTEMD_CONFIG = {
    LogLevel = "err";
    DefaultTimeoutStartSec = 30;
    DefaultTimeoutStopSec = 30;
    DefaultDeviceTimeoutSec = 30;
    DefaultMemoryAccounting = true;
    DefaultTasksAccounting = true;
  };
in
{
  boot.initrd.systemd.settings.Manager = SYSTEMD_CONFIG;
  systemd = {
    settings.Manager = SYSTEMD_CONFIG;
    user.settings.Manager = {
      DefaultTimeoutStartSec = 30;
      DefaultTimeoutStopSec = 30;
    };
  };
}
