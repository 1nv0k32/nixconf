{ pkgs, ... }:
{
  hardware.logitech.wireless.enable = true;
  programs.solaar.enable = true;

  # The G915's switches chatter (one press registers twice), so kanata debounces it.
  # Matched by name to cover both the cable and the receiver, and to leave the
  # YubiKey alone: its OTP output repeats characters faster than any debounce window.
  services.kanata = {
    enable = true;
    # debounce-duration needs kanata 1.13.
    package = pkgs.unstable.kanata;
    keyboards.logitech = {
      extraDefCfg = ''
        linux-dev-names-include (
          "Logitech G915 X LS TKL"
          "Logitech USB Receiver Keyboard"
        )
        process-unmapped-keys no
        debounce-duration 30
      '';
      config = ''
        (defsrc)
        (deflayer base)
      '';
    };
  };
}
