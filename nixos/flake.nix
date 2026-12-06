{
  description = "Nixos config flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-2505.url = "github:nixos/nixpkgs/nixos-25.05";
    nixpkgs-bleeding-edge.url = "github:nixos/nixpkgs/nixos-unstable-small";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    openchamber = {
      url = "github:openchamber/openchamber";
    };
    steam-presence = {
      url = "github:JustTemmie/steam-presence";
    };
    moonboot = {
      url = "github:HeRo3S/moonboot";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-2505,
      nixpkgs-bleeding-edge,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      pkgs2505 = import nixpkgs-2505 {
        inherit system;
        config.allowUnfree = true;
      };
      pkgsNightly = import nixpkgs-bleeding-edge {
        inherit system;
        config.allowUnfree = true;
      };
      specialArgs = { inherit inputs pkgs2505 pkgsNightly; };
    in
    {
      # use "nixos", or your hostname as the name of the configuration
      # it's a better practice than "default" shown in the video
      nixosConfigurations = {
        laptop = nixpkgs.lib.nixosSystem {
          inherit pkgs;
          inherit specialArgs;
          modules = [
            ./hosts/laptop/configuration.nix
            inputs.home-manager.nixosModules.default
          ];
        };
        miniPC = nixpkgs.lib.nixosSystem {
          inherit pkgs;
          inherit specialArgs;
          modules = [
            ./hosts/miniPC/configuration.nix
            inputs.home-manager.nixosModules.default
          ];
        };
        sanan = nixpkgs.lib.nixosSystem {
          inherit pkgs;
          inherit specialArgs;
          modules = [
            ./hosts/sanan/configuration.nix
            inputs.home-manager.nixosModules.default
          ];
        };
      };
    };
}
