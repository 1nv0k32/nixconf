{
  config,
  inputs,
  lib,
  self,
  ...
}:
let
  inherit (config.flake) nixosModules;
in
{
  flake.nixosModules.z13g2 =
    { pkgs, ... }:
    let
      nudelta = self.packages.${pkgs.stdenv.hostPlatform.system}.nudelta;
    in
    {
      imports = [
        inputs.nixos-hardware.nixosModules.lenovo-thinkpad-z13-gen2
        nixosModules.extra
        nixosModules.gui
        nixosModules.sdr
        nixosModules.anonsurf
        nixosModules.ollama
        ./disko.nix
      ];

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

      boot = {
        extraModprobeConfig = ''
          options kvm_amd nested=1
          # NuPhy Air75 identifies as an Apple keyboard (05ac:024f); make F1-F12 the default.
          options hid_apple fnmode=2
        '';
        binfmt.emulatedSystems = [
          "x86_64-windows"
          "aarch64-linux"
        ];
      };

      environment.systemPackages = [ nudelta ];

      environment.variables = {
        "VDPAU_DRIVER" = "radeonsi";
        "LIBVA_DRIVER_NAME" = "radeonsi";
      };

      services = {
        anonsurf = {
          enable = true;
          gui.enable = true;
        };
        fprintd.enable = true;
        udev.packages = [ nudelta ];
        # Radeon 780M is gfx1103, which nixpkgs ROCm doesn't build kernels for; gfx1102 ones run on it.
        ollama = {
          rocmOverrideGfx = "11.0.2";
          # ollama skips iGPUs unless told otherwise; the 780M uses shared RAM (GTT) as VRAM.
          environmentVariables.OLLAMA_IGPU_ENABLE = "1";
        };
        udev.extraRules = ''
          ACTION=="change", SUBSYSTEM=="sound", KERNEL=="card*", ATTR{id}=="Generic_1", RUN+="${lib.getExe' pkgs.alsa-utils "alsactl"} init $attr{number}"

          # Arm USB hubs, including root hubs, for input-device wakeup.
          ACTION=="add|change", SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{bDeviceClass}=="09", TEST=="power/wakeup", ATTR{power/wakeup}="enabled"
          # Match HID interfaces so composite keyboard/mouse receivers are included.
          ACTION=="add|change", SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ENV{ID_USB_INTERFACES}=="*:03????:*", TEST=="power/wakeup", ATTR{power/wakeup}="enabled"
        '';
      };
    };
}
