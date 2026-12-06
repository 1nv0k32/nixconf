{
  flake.nixosModules.ollama =
    { lib, pkgs, ... }:
    {
      services.ollama = {
        enable = true;
        package = lib.mkDefault pkgs.ollama-rocm;
      };
    };
}
