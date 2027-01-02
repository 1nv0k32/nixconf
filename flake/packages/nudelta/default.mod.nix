{
  perSystem =
    { pkgs, ... }:
    {
      packages.nudelta = pkgs.callPackage ./package.nix {
        scope-guard = pkgs.callPackage ./scope-guard.nix { };
        ssco = pkgs.callPackage ./ssco.nix { };
      };
    };
}
