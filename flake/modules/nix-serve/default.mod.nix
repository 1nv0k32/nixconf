{
  flake.nixosModules.nix-serve =
    { pkgs, ... }:
    {
      services.nix-serve = {
        enable = true;
        openFirewall = true;
        # nixpkgs stopped shipping Nix Perl bindings with Nix >= 2.35, so the
        # default nix-serve builds without Nix::Config and crashes on start.
        # nix-serve-ng does not build on aarch64 (its Lix needs libcpuid).
        package = pkgs.nix-serve.override { nix = pkgs.nixVersions.nix_2_34; };
      };
    };
}
