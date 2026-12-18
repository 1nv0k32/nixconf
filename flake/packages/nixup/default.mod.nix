{ self, ... }:
{
  perSystem =
    { lib, pkgs, ... }:
    let
      rom = lib.getExe pkgs.rom;
      # Authenticate up front: with stderr piped into rom, sudo/PAM prompts
      # (password, YubiKey touch, fingerprint) would be invisible.
      rebuild = action: ''
        sudo -v
        sudo -n ${lib.getExe pkgs.nixos-rebuild} ${action} \
          --impure \
          --no-write-lock-file \
          --refresh \
          --print-build-logs \
          --log-format internal-json \
          --flake "${self.lib.remote}" \
          2>&1 | ${rom}
      '';
    in
    {
      packages.nixup = pkgs.writeShellScriptBin "nixup" ''
        set -euo pipefail

        if [ $# -eq 0 ]; then
          ${rebuild "switch"}
          exit 0
        fi
        case "$1" in
          --boot)
            ${rebuild "boot"}
            ;;
          --target)
            [ $# -eq 2 ] || { echo "usage: nixup [--target HOST]" >&2; exit 1; }
            PATH="${lib.makeBinPath [ pkgs.nix ]}:$PATH" \
              ${rom} build \
              "${self.lib.remote}#nixosConfigurations.$2.config.system.build.toplevel" \
              -- \
              --no-write-lock-file \
              --refresh \
              --print-build-logs \
              --no-link
            ;;
          *)
            echo "usage: nixup [--boot | --target HOST]" >&2
            exit 1
            ;;
        esac
      '';
    };
}
