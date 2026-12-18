# NixOS

## Installation

```sh
nixos-rebuild boot --impure --no-write-lock-file --flake "https://codeberg.org/1nv0k32/nixconf/archive/main.tar.gz#HOST"
```

## nixos-anywhere

```sh
nix-shell -p nixos-anywhere
nixos-anywhere --build-on remote --flake "https://codeberg.org/1nv0k32/nixconf/archive/main.tar.gz#HOST" root@HOST
```

## Build for other hosts

```sh
nix build \
    --no-write-lock-file \
    --print-build-logs \
    --no-link \
    "https://codeberg.org/1nv0k32/nixconf/archive/main.tar.gz#nixosConfigurations.HOST.config.system.build.toplevel"
```

## Inputs

Inputs are pinned with [tack](https://github.com/manic-systems/tack) in `.tack/`.
Edit `.tack/pins.toml`, then refresh the lock:

```sh
tack update            # all pins
tack update nixpkgs    # one pin
tack look              # show upstream drift without writing the lock
```

## Run devShells or pkgs

```sh
nix develop "https://codeberg.org/1nv0k32/nixconf/archive/main.tar.gz#SHELL"
```

```sh
nix run "https://codeberg.org/1nv0k32/nixconf/archive/main.tar.gz#PKG"
```
