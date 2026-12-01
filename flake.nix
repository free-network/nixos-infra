{
  description = "NixOS hosts of free-network";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    clover-search.url = "github:free-network/clover-search";
  };

  outputs = { nixpkgs, clover-search, ... }: {
    # incus atlas: Freenet node + clover-search crawler/publisher
    nixosConfigurations.freenet-prod-mkg = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        clover-search.nixosModules.default
        ./hosts/freenet-prod-mkg/configuration.nix
      ];
    };
  };
}
