{
  config,
  lib,
  username,
  ...
}:
let
  home = config.home-manager.users.${username};
  appsDir = "${home.home.homeDirectory}/${home.targets.darwin.copyApps.directory}";
in
{
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  users.knownUsers = [ username ];
  users.users.${username} = {
    home = "/Users/${username}";
    uid = 501;
  };

  home-manager.backupCommand = ''mv "$FILE" "$FILE.bak.$(date +%Y%m%d%H%M%S)"'';

  security.pam.services.sudo_local = {
    enable = true;
    reattach = true;
    touchIdAuth = true;
  };

  system.defaults = {
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      "com.apple.swipescrolldirection" = false;
    };

    dock = {
      autohide = false;
      orientation = "bottom";
      show-recents = false;
      mru-spaces = false;
      static-only = false;
      show-process-indicators = true;
      tilesize = 48;
      persistent-apps = [
        "${appsDir}/Firefox.app"
        "${appsDir}/Ghostty.app"
        "${appsDir}/VSCodium.app"
      ];
    };

    # Free the Control-arrow shortcuts for tmux pane resizing.
    CustomUserPreferences."com.apple.symbolichotkeys".AppleSymbolicHotKeys = {
      "79".enabled = 0; # Control-Right
      "81".enabled = 0; # Control-Left
      "32".enabled = 0; # Control-Up
      "33".enabled = 0; # Control-Down
    };
  };

  system.activationScripts.postActivation.text = lib.mkAfter ''
    /usr/bin/sudo -u ${lib.escapeShellArg username} /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u

    # nix-darwin restarts the Dock before Home Manager copies its app bundles.
    /usr/bin/killall -qu ${lib.escapeShellArg username} Dock || true
  '';

  system.primaryUser = username;
  system.stateVersion = 5;
}
