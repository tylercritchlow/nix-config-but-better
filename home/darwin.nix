{ pkgs, ... }:
{
  imports = [
    ../modules/home/packages.nix
    ../modules/home/shell.nix
    ../modules/home/terminal.nix
    ../modules/home/git.nix
    ../modules/home/ai-tools.nix
  ];

  programs.ghostty.package = pkgs.ghostty-bin;
  fonts.fontconfig.enable = true;

  targets.darwin = {
    copyApps.enable = true;
    linkApps.enable = false;
  };

  home.stateVersion = "23.11";
}
