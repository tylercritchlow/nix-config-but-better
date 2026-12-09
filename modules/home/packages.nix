# Applications, fonts, and icons shared by both hosts.
{ lib, pkgs, ... }:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;
in
{
  home.packages =
    with pkgs;
    [
      # Editors / browsers
      helix
      vscodium
      firefox

      # Terminal helpers (Ghostty/tmux/zsh via programs.*)
      curl
      cloudflared

      localsend
      xournalpp
      prismlauncher
      (if isDarwin then vlc-bin else vlc)
      (if isDarwin then libreoffice-bin else libreoffice)

      # Fonts / icons
      nerd-fonts.fira-code
      adwaita-icon-theme
      hicolor-icon-theme
    ]
    ++ lib.optionals isLinux [
      obs-studio
      kdePackages.kcalc
      mangohud
      lutris
    ];
}
