# libp2p-nodetrust (github.com/mkg20001/rust-libp2p-nodetrust): DNS names, ACME certificates and
# WSS discovery for libp2p nodes, under nt.libp2p-nodetrust.dev.
#
# Cloudflare keeps libp2p-nodetrust.dev and delegates the subzone to the DNS server here:
#   nt.libp2p-nodetrust.dev      NS  ns1.nt.libp2p-nodetrust.dev
#   ns1.nt.libp2p-nodetrust.dev  A     65.21.82.174
#   ns1.nt.libp2p-nodetrust.dev  AAAA  2a01:4f9:1a:90eb:6ce1:3976:f5cf:3289
#
# Keys are root-only files in /var/lib/nodetrust-secrets (`nodetrust keygen`), loaded as systemd
# credentials. Only their public parts (peer ids, proof public key) are below.
#
# Start page: the Cloudflare tunnel (ingress in the dashboard) serves
#   libp2p-nodetrust.dev -> http://localhost:80   (nginx, ./nodetrust-site)
#
# Issuer for clients: /dns4/issue.nt.libp2p-nodetrust.dev/tcp/25893/p2p/12D3KooWLXaMncRkTG9GtCMLnUsTRw1A6VVZoWDqK6XGSKMFGgoC
#   browsers: /dns4/issue.nt.libp2p-nodetrust.dev/tcp/25894/ws/p2p/12D3KooWLXaMncRkTG9GtCMLnUsTRw1A6VVZoWDqK6XGSKMFGgoC
{ ... }:

let
  ip = "65.21.82.174"; # this container's public IPv4 (configuration.nix)
  ip6 = "2a01:4f9:1a:90eb:6ce1:3976:f5cf:3289"; # its (stable) public IPv6
  zone = "nt.libp2p-nodetrust.dev";
  secrets = "/var/lib/nodetrust-secrets";

  dnsPeer = "12D3KooWHheNbGg1G1ZViT22XjaLTUC6t9jWwYsG9oDijnxs8QfW";
  proofPeer = "12D3KooWDZNTPRgbWPJKZfArE8G2UUi3pUsFMaPj9GkTjHjLmLaw";
  proofPublicKey = "CAESIHn0yL3+GUMzV/FN/efYygg8z+HX4hJm45O35JXrpSHU";
  issuePeer = "12D3KooWLXaMncRkTG9GtCMLnUsTRw1A6VVZoWDqK6XGSKMFGgoC";
in
{
  services.nodetrust = {
    dns = {
      enable = true;
      # libp2p only for the issue server's /dns-01 pushes
      listen = [ "/ip4/127.0.0.1/tcp/25891" ];
      relay = false;
      identityFile = "${secrets}/dns.key";
      settings = {
        # public IP only: systemd-resolved holds 127.0.0.53:53 / 127.0.0.54:53
        listen = [ "${ip}:53" "[${ip6}]:53" ];
        inherit zone;
        ns = [ "ns1.${zone}" ];
        admins = [ issuePeer ];
        records = {
          "ns1.${zone}" = [ ip ip6 ];
          "issue.${zone}" = [ ip ip6 ];
          "v4.${zone}" = [ ip ];
          "v6.${zone}" = [ ip6 ];
        };
      };
    };

    proof = {
      enable = true;
      openFirewall = true;
      listen = [ "/ip4/0.0.0.0/tcp/25892" "/ip6/::/tcp/25892" ];
      identityFile = "${secrets}/proof-identity.key";
      keyFile = "${secrets}/proof.key";
    };

    issue = {
      enable = true;
      openFirewall = true;
      listen = [
        "/ip4/0.0.0.0/tcp/25893" "/ip4/0.0.0.0/tcp/25894/ws"
        "/ip6/::/tcp/25893" "/ip6/::/tcp/25894/ws"
      ];
      identityFile = "${secrets}/issue.key";
      settings = {
        inherit zone;
        directory = "production";
        dns = [ "/ip4/127.0.0.1/tcp/25891/p2p/${dnsPeer}" ];
        proof_keys = [ proofPublicKey ];
        proof_servers = [
          { display = "v4"; addrs = [ "/dns4/v4.${zone}/tcp/25892/p2p/${proofPeer}" ]; }
          { display = "v6"; addrs = [ "/dns6/v6.${zone}/tcp/25892/p2p/${proofPeer}" ]; }
        ];
      };
    };
  };

  # DNS on the public IP only (dns.openFirewall would also open the loopback libp2p port)
  networking.firewall = {
    allowedTCPPorts = [ 53 ];
    allowedUDPPorts = [ 53 ];
  };

  services.nginx.virtualHosts."libp2p-nodetrust.dev" = {
    listen = [
      { addr = "127.0.0.1"; port = 80; }
      { addr = "[::1]"; port = 80; }
    ];
    root = ./nodetrust-site;
  };

  systemd.services.nodetrust-issue = {
    after = [ "nodetrust-dns.service" ];
    wants = [ "nodetrust-dns.service" ];
  };
  systemd.tmpfiles.rules = [ "d ${secrets} 0700 root root -" ];
}
