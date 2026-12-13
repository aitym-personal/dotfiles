{
  description = "Personal dotfiles: nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      self,
      nix-darwin,
      nixpkgs,
      home-manager,
    }:
    let
      identity = import ./identity.nix;
    in
    {
      darwinConfigurations.${identity.hostname} = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit self identity; };
        modules = [
          ./darwin
          ./hosts/macbook.nix
          home-manager.darwinModules.home-manager
        ];
      };
    };
}
