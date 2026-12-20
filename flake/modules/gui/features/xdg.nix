{ lib, pkgs, ... }:
let
  mimeTypes = {
    "chromium-browser.desktop" = [
      "text/html"
      "application/xhtml+xml"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
      "x-scheme-handler/about"
      "x-scheme-handler/unknown"
    ];
    "dev.noctalia.luciole.desktop" = [ "inode/directory" ];
    "code-url-handler.desktop" = [ "x-scheme-handler/vscode" ];
    "org.telegram.desktop.desktop" = [
      "x-scheme-handler/tg"
      "x-scheme-handler/tonsite"
    ];
    "slack.desktop" = [ "x-scheme-handler/slack" ];
    "bruno.desktop" = [ "x-scheme-handler/bruno" ];
    "com.orcaslicer.OrcaSlicer.desktop" = [ "model/3mf" ];
    "org.gnome.Evince.desktop" = [ "application/pdf" ];
    "org.gnome.eog.desktop" = map (type: "image/${type}") [
      "bmp"
      "gif"
      "jpg"
      "pjpeg"
      "png"
      "tiff"
      "webp"
      "x-bmp"
      "x-gray"
      "x-icb"
      "x-ico"
      "x-png"
      "x-portable-anymap"
      "x-portable-bitmap"
      "x-portable-graymap"
      "x-portable-pixmap"
      "x-xbitmap"
      "x-xpixmap"
      "x-pcx"
      "svg+xml"
      "svg+xml-compressed"
      "vnd.wap.wbmp"
      "x-icns"
    ];
    "vlc.desktop" = map (type: "video/${type}") [
      "x-ogm+ogg"
      "3gp"
      "3gpp"
      "3gpp2"
      "dv"
      "divx"
      "fli"
      "flv"
      "mp2t"
      "mp4"
      "mp4v-es"
      "mpeg"
      "mpeg-system"
      "msvideo"
      "ogg"
      "quicktime"
      "vivo"
      "vnd.divx"
      "vnd.mpegurl"
      "vnd.rn-realvideo"
      "vnd.vivo"
      "webm"
      "x-anim"
      "x-avi"
      "x-flc"
      "x-fli"
      "x-flic"
      "x-flv"
      "x-m4v"
      "x-matroska"
      "x-mjpeg"
      "x-mpeg"
      "x-mpeg2"
      "x-ms-asf"
      "x-ms-asf-plugin"
      "x-ms-asx"
      "x-msvideo"
      "x-ms-wm"
      "x-ms-wmv"
      "x-ms-wmx"
      "x-ms-wvx"
      "x-nsv"
      "x-theora"
      "x-theora+ogg"
      "x-ogm"
      "avi"
      "x-mpeg-system"
    ];
  };
  associations = lib.concatMapAttrs (app: types: lib.genAttrs types (_: [ app ])) mimeTypes;
in
{
  environment.systemPackages = with pkgs; [
    unstable.luciole
    evince
    eog
    vlc
  ];

  # Luciole's Trash and remote folders go through GVfs.
  services.gvfs.enable = true;
  # Provides Luciole's file chooser backend; each session's portal config selects it.
  xdg.portal.extraPortals = [ pkgs.unstable.luciole ];

  xdg.mime = {
    enable = true;
    addedAssociations = associations;
    defaultApplications = associations;
  };

  # ~/.config/mimeapps.list takes precedence over /etc/xdg/mimeapps.list (and is what
  # the flatpak OpenURI portal consults), and apps like VS Code rewrite it to claim
  # http/https. Owning it from home-manager keeps it in sync with the system defaults.
  home-manager.sharedModules = [
    {
      xdg.mimeApps = {
        enable = true;
        associations.added = associations;
        defaultApplications = associations;
      };
      xdg.configFile."mimeapps.list".force = true;
    }
  ];
}
