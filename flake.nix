{
  description = "NixOS and macOS configurations with Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nix-darwin.url = "github:LnL7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    disko.url = "github:nix-community/disko/latest";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    grok-bot.url = "github:jordangarrison/grok-bot-flake";
    grok-bot.inputs.nixpkgs.follows = "nixpkgs";

    plasma-manager.url = "github:nix-community/plasma-manager";
    plasma-manager.inputs.nixpkgs.follows = "nixpkgs";
    plasma-manager.inputs.home-manager.follows = "home-manager";

    # CachyOS-patched kernels. The "release" branch is built by upstream Hydra
    # and guaranteed present in the lantian Attic cache.
    # Do NOT override its nixpkgs input: that would cause a mismatch between the
    # CachyOS patches and the kernel version.
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
  };

  outputs =
    inputs:
    let
      me = (import ./config.nix).me;
      username = me.username;
      grokBotModule = {
        nixpkgs.overlays = [ inputs.grok-bot.overlays.default ];
      };
    in
    {
      nixosConfigurations.desktop = inputs.nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs me username;
        };
        modules = [
          grokBotModule
          inputs.home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = {
              inherit inputs me username;
            };
            home-manager.users.${username} = import ./home/desktop.nix;
          }
          ./configurations/nixos/desktop.nix
        ];
      };

      darwinConfigurations.darwin = inputs.nix-darwin.lib.darwinSystem {
        specialArgs = {
          inherit username;
        };
        modules = [
          grokBotModule
          inputs.home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit me; };
            home-manager.users.${username} = import ./home/darwin.nix;
          }
          ./configurations/darwin/darwin.nix
        ];
      };

      formatter.x86_64-linux = inputs.nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
    };
}
