{ self, ... }:
{
  flake.nixosModules.gui.imports = with self.nixosModules; [
    gui-features
    gui-niri
    gui-umbriel
    gui-noctalia
  ];
}
