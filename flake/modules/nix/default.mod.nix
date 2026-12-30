{ inputs, self, ... }:
{
  flake.nixosModules.nix = {
    environment.variables = {
      NIXPKGS_ALLOW_UNFREE = "1";
      # let tack read the GitHub token from nix.conf access-tokens
      TACK_NIX_CONF_TOKENS = "1";
    };

    nixpkgs = {
      config = {
        allowUnfree = true;
        allowUnsupportedSystem = true;
      };
      overlays = [ self.overlays.default ];
    };

    nix = {
      nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
      channel.enable = false;

      gc = {
        automatic = true;
        options = "--delete-older-than 30d";
        dates = "daily";
        persistent = true;
      };

      optimise = {
        automatic = true;
        dates = [ "daily" ];
        persistent = true;
      };

      settings = {
        auto-optimise-store = true;
        min-free = 512 * 1024 * 1024;
        max-free = 3000 * 1024 * 1024;
        download-buffer-size = 268435456;
        tarball-ttl = 0;
        flake-registry = "";
        trusted-users = [ "@wheel" ];
        substituters = [ "https://1nv0k32.cachix.org" ];
        trusted-public-keys = [ "1nv0k32.cachix.org-1:E2eBk0yYFHYggLdzCTOk1NS9zQfc9UFjL0d4qu5rVwQ=" ];
        experimental-features = [
          "nix-command"
          "flakes"
        ];
      };
    };
  };
}
