{
  description = "NixOS hosts of free-network";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    clover-search.url = "github:free-network/clover-search";
    sentry-relay = {
      url = "github:free-network/sentry-relay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    fedlink.url = "github:free-network/fedlink";
    maplesyrup = {
      url = "github:free-network/maplesyrup";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    bumblebee = {
      url = "github:free-network/bumblebee";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    libp2p-rtc = {
      url = "github:free-network/libp2p-rtc";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nodetrust.url = "github:mkg20001/rust-libp2p-nodetrust";
  };

  outputs = { nixpkgs, clover-search, sentry-relay, fedlink, maplesyrup, bumblebee, libp2p-rtc, nodetrust, ... }: {
    # incus atlas: Freenet node + clover-search crawler/publisher + fedlink bridge + maplesyrup (Matrix) + bumblebee + libp2p-rtc relay and lag collector + nodetrust
    nixosConfigurations.freenet-prod-mkg = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit fedlink libp2p-rtc; };
      modules = [
        clover-search.nixosModules.default
        sentry-relay.nixosModules.default
        fedlink.nixosModules.default
        maplesyrup.nixosModules.default
        bumblebee.nixosModules.default
        libp2p-rtc.nixosModules.relay
        libp2p-rtc.nixosModules.collector
        nodetrust.nixosModules.default
        ./hosts/freenet-prod-mkg/configuration.nix
        ./hosts/freenet-prod-mkg/fedlink.nix
        ./hosts/freenet-prod-mkg/maplesyrup.nix
        ./hosts/freenet-prod-mkg/bumblebee.nix
        ./hosts/freenet-prod-mkg/libp2p-rtc-relay.nix
        ./hosts/freenet-prod-mkg/rtc-collector.nix
        ./hosts/freenet-prod-mkg/nodetrust.nix
      ];
    };
  };
}
