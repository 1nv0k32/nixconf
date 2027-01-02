{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchYarnDeps,
  yarnConfigHook,
  cmake,
  pkg-config,
  ruby,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  nodejs,
  electron,
  fmt_11,
  yaml-cpp,
  hidapi,
  scope-guard,
  ssco,
}:

# Not clangStdenv as upstream uses: clang >= 20 rejects the napi.h bundled via node-addon-api 5.
stdenv.mkDerivation (finalAttrs: {
  pname = "nudelta";
  version = "0.10.0";

  src = fetchFromGitHub {
    owner = "donn";
    repo = "nudelta";
    tag = finalAttrs.version;
    hash = "sha256-52IQhs6VrURZgdYRmhp5lAQs08H936NRbOtQ9vMEUbo=";
  };

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = "${finalAttrs.src}/yarn.lock";
    hash = "sha256-SyPGcKRaiA7OjS6nAflY0+jqoBn8YycdHPvnHkvlHsk=";
  };

  nativeBuildInputs = [
    yarnConfigHook
    nodejs
    cmake
    pkg-config
    ruby
    makeWrapper
    copyDesktopItems
  ];

  buildInputs = [
    fmt_11
    yaml-cpp
    hidapi
    scope-guard
    ssco
  ];

  # cmake-js drives CMake from `yarn build_native`.
  dontUseCmakeConfigure = true;

  env.NIX_CFLAGS_COMPILE = "-I${lib.getDev nodejs}/include/node -I${hidapi}/include/hidapi";

  buildPhase = ''
    runHook preBuild

    # cmake-js would download Electron headers; the addon uses N-API, so Node's headers suffice.
    substituteInPlace node_modules/cmake-js/lib/dist.js \
      --replace-fail '!this.downloaded' 'false'

    cp -R ${electron.dist} electron_dist
    chmod -R u+w electron_dist

    yarn --offline build_native
    yarn --offline run rollup -c
    yarn --offline run electron-builder \
      --dir \
      -c.electronDist=electron_dist \
      -c.electronVersion=${electron.version}

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 build/nudelta-cli $out/bin/nudelta-cli
    mkdir -p $out/share/nudelta
    cp -r dist/*-unpacked/{locales,resources{,.pak}} $out/share/nudelta

    # nudelta only opens the vendor-defined HID interface of 05ac:024f,
    # the ID NuPhy V1 keyboards report. 70- sorts before 73-seat-late.rules,
    # which is where uaccess tags are applied.
    mkdir -p $out/lib/udev/rules.d
    cat > $out/lib/udev/rules.d/70-nudelta.rules <<'RULES'
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="05ac", ATTRS{idProduct}=="024f", TAG+="uaccess"
    RULES

    runHook postInstall
  '';

  postFixup = ''
    makeWrapper ${lib.getExe electron} $out/bin/nudelta \
      --add-flags $out/share/nudelta/resources/app.asar \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true --wayland-text-input-version=3}}" \
      --set-default ELECTRON_FORCE_IS_PACKAGED 1 \
      --set-default ELECTRON_IS_DEV 0 \
      --inherit-argv0
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "nudelta";
      exec = "nudelta";
      desktopName = "Nudelta";
      comment = finalAttrs.meta.description;
      categories = [
        "Utility"
        "Settings"
        "HardwareSettings"
      ];
    })
  ];

  meta = {
    description = "Open-source alternative to the NuPhy Console for Air75, Air60 and Halo75 V1 keyboards";
    homepage = "https://github.com/donn/nudelta";
    changelog = "https://github.com/donn/nudelta/blob/${finalAttrs.version}/Changelog.md";
    license = lib.licenses.gpl3Plus;
    mainProgram = "nudelta";
    platforms = lib.platforms.linux;
  };
})
