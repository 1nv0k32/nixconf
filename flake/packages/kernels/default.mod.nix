{ self, ... }:
{
  perSystem =
    { lib, system, ... }:
    {
      # Taken from the host configurations so the cached store paths match
      # what nyxpi and nyxmac build.
      packages = lib.optionalAttrs (system == "aarch64-linux") {
        kernel-rpi5 = self.nixosConfigurations.nyxpi.config.boot.kernelPackages.kernel;
        kernel-asahi = self.nixosConfigurations.nyxmac.config.boot.kernelPackages.kernel;
      };
    };
}
