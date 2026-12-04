{ inputs, withSystem }:
let
  inherit (inputs)
    home-manager
    lanzaboote
    ms0503-pkgs
    neovim-custom
    nh
    nix-hazkey
    nixos-wsl
    nixpkgs
    noctalia
    self
    xremap
    ;
  myLib = self.lib;
in
{
  mkHomeManagerConfiguration =
    {
      isNixOS ? true,
      modules,
      overlays,
      system,
      theme,
      username,
    }:
    let
      myPkgs = ms0503-pkgs.packages.${system};
      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
          permittedInsecurePackages = [
            "clion-2026.2.4.1"
            "freeimage-3.18.0-unstable-2024-04-18"
            "qtwebkit-5.212.0-alpha4"
            "rider-2026.2.4"
          ];
        };
        overlays = builtins.concatLists [
          overlays
          [
            nh.overlays.default
            self.overlays.default
          ]
        ];
      };
    in
    withSystem system (
      { inputs', ... }:
      home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          inherit
            inputs
            inputs'
            isNixOS
            myLib
            myPkgs
            username
            ;
          theme = (import ../themes) theme;
        };
        modules = builtins.concatLists [
          [
            neovim-custom.homeManagerModules.default
            noctalia.homeModules.default
            self.homeManagerModules.default
            {
              home = {
                inherit username;
                homeDirectory = "/home/${username}";
                packages = with myPkgs; [
                  awww-bing
                  colortool
                  generatehex
                  getcodepoint
                  getemoji
                  skel
                  unicodeescape
                  urlencode
                ];
                stateVersion = "24.11";
              };
              programs = {
                home-manager.enable = true;
                git.enable = true;
              };
            }
          ]
          modules
        ];
      }
    );
  mkNixosSystem =
    {
      hostname,
      modules,
      system,
      username,
    }:
    let
      myPkgs = ms0503-pkgs.packages.${system};
    in
    withSystem system (
      { inputs', ... }:
      nixpkgs.lib.nixosSystem {
        inherit system;
        modules = builtins.concatLists [
          [
            lanzaboote.nixosModules.lanzaboote
            neovim-custom.nixosModules.default
            nix-hazkey.nixosModules.hazkey
            nixos-wsl.nixosModules.default
            noctalia.nixosModules.default
            xremap.nixosModules.default
            self.nixosModules.default
            {
              nixpkgs.overlays = [
                nh.overlays.default
                self.overlays.default
              ];
              users.extraGroups.vboxusers.members = [
                username
              ];
            }
          ]
          modules
        ];
        specialArgs = {
          inherit
            hostname
            inputs
            inputs'
            myLib
            myPkgs
            username
            ;
        };
      }
    );
}
