{
  description = "NixOS hosts of free-network";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    clover-search.url = "github:free-network/clover-search";
    fedlink.url = "github:free-network/fedlink";
    maplesyrup = {
      url = "github:free-network/maplesyrup";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, clover-search, fedlink, maplesyrup, ... }: {
    # incus atlas: Freenet node + clover-search crawler/publisher + fedlink bridge + maplesyrup (Matrix)
    nixosConfigurations.freenet-prod-mkg = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit fedlink; };
      modules = [
        clover-search.nixosModules.default
        fedlink.nixosModules.default
        maplesyrup.nixosModules.default
        ./hosts/freenet-prod-mkg/configuration.nix
        ./hosts/freenet-prod-mkg/fedlink.nix
        ./hosts/freenet-prod-mkg/maplesyrup.nix
      ];
    };
  };
}
