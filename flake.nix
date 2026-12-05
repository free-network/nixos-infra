{
  description = "NixOS hosts of free-network";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    clover-search.url = "github:free-network/clover-search";
    fedlink.url = "github:free-network/fedlink";
  };

  outputs = { nixpkgs, clover-search, fedlink, ... }: {
    # incus atlas: Freenet node + clover-search crawler/publisher + fedlink bridge
    nixosConfigurations.freenet-prod-mkg = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit fedlink; };
      modules = [
        clover-search.nixosModules.default
        fedlink.nixosModules.default
        ./hosts/freenet-prod-mkg/configuration.nix
        ./hosts/freenet-prod-mkg/fedlink.nix
        ./hosts/freenet-prod-mkg/maplesyrup.nix
      ];
    };
  };
}
