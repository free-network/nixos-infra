# Public libp2p-rtc relay (https://github.com/free-network/libp2p-rtc), e.g. for spore's libp2p
# mode: carries circuits for peers behind NATs, metered by signed byte receipts (peers repay by
# relaying for others or with proof-of-work). UDP (QUIC) and TCP on port 4001.
# Its addresses (stable: identity in /var/lib/libp2p-rtc-relay) are in /var/lib/libp2p-rtc-relay/addrs.
{
  services.libp2p-rtc-relay = {
    enable = true;
    externalAddress = "65.21.82.174"; # this container's public IPv4 (configuration.nix)
    maxCircuitBytes = 10 * 1024 * 1024 * 1024; # 10 GiB per circuit
    maxCircuits = 1024;
    maxCircuitsPerPeer = 16;
    maxReservations = 1024;
    # Certificate for ip4-65-21-82-174.nt.libp2p-nodetrust.dev from our own issuer (nodetrust.nix),
    # by IP: the relay runs without DNS.
    nodetrustIssuer = "/ip4/65.21.82.174/tcp/25893/p2p/12D3KooWLXaMncRkTG9GtCMLnUsTRw1A6VVZoWDqK6XGSKMFGgoC";
  };
}
