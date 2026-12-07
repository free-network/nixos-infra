{ modulesPath, pkgs, ... }:

{
  imports = [
    "${modulesPath}/virtualisation/lxc-container.nix"
    ./incus.nix
    # Freenet node, seeded from the signed GitHub release like freenet-test-mkg.
    ./freenet-node.nix
  ];

  networking = {
    nftables.enable = true;
    dhcpcd.enable = false;
    useDHCP = false;
    useHostResolvConf = false;
  };

  systemd.network = {
    enable = true;
    networks."50-eth0" = {
      matchConfig.Name = "eth0";
      networkConfig = {
        DHCP = "ipv4";
        IPv6AcceptRA = true;
      };
      linkConfig.RequiredForOnline = "routable";
      # Public IPv4 from atlas' routed 65.21.82.168/29 (plan-ai nixos-infra
      # docs/subnets.md); the route beats the DHCP default (metric 1024) so
      # outgoing IPv4 leaves from it instead of atlas' NAT.
      address = [ "65.21.82.174/32" ];
      routes = [ { Gateway = "10.0.0.1"; PreferredSource = "65.21.82.174"; Metric = 512; } ];
    };
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # /etc/nixos is a git repo (flakes only see tracked files).
  environment.systemPackages = [ pkgs.git ];

  # clover-search: continuous crawl, daily build + publish, seeding, weekly
  # GitHub source search. Secrets are root-only files read by systemd, never in
  # the Nix store.
  services.clover-search = {
    enable = true;
    signingKeyFile = "/var/lib/clover-search-secrets/publisher.key";
    environmentFile = "/var/lib/clover-search-secrets/env";
    # Headless Chromium renders of every website (clover-search DESIGN.md §13).
    render.enable = true;
    # Sentry project free-network/clover-search-server (a DSN is public).
    sentryDsn = "https://77107e3236171afef8fd6e5e423388c8@o4512554033414144.ingest.de.sentry.io/4512554073325648";
    # Content reports (DESIGN.md §14): queue on 127.0.0.1:6565, Cloudflare Access in front.
    admin = {
      enable = true;
      keyFile = "/var/lib/clover-search-secrets/reports.key";
    };
  };
  # Error reports from Freenet web apps (sentry-relay): source → Sentry project.
  services.sentry-relay = {
    enable = true;
    keyFile = "/var/lib/sentry-relay-secrets/relay.key";
    sources.clover-search = "https://8b22fa44e6272d8c058ed84d8fd0ded3@o4512554033414144.ingest.de.sentry.io/4512554073456720";
  };
  systemd.services.sentry-relay = {
    after = [ "freenet-node.service" ];
    wants = [ "freenet-node.service" ];
  };
  systemd.services.clover-search-crawl = {
    after = [ "freenet-node.service" ];
    wants = [ "freenet-node.service" ];
  };
  systemd.services.clover-search-seed = {
    after = [ "freenet-node.service" ];
    wants = [ "freenet-node.service" ];
  };
  systemd.services.clover-search-admin = {
    after = [ "freenet-node.service" ];
    wants = [ "freenet-node.service" ];
  };
  systemd.services.clover-search-render = {
    after = [ "freenet-node.service" ];
    wants = [ "freenet-node.service" ];
  };
  systemd.tmpfiles.rules = [
    "d /var/lib/clover-search-secrets 0700 root root -"
    "d /var/lib/sentry-relay-secrets 0700 root root -"
  ];

  # Remotely managed Cloudflare tunnel (ingress configured in the dashboard).
  # The NixOS cloudflared module only supports credentials-file tunnels, so a
  # plain unit; the token is a root-only file on the host, not in the store.
  systemd.services.cloudflared-tunnel = {
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.cloudflared}/bin/cloudflared tunnel --no-autoupdate run --token-file %d/token";
      Restart = "always";
      RestartSec = 5;
      DynamicUser = true;
      LoadCredential = "token:/etc/cloudflared/token";
    };
  };

  system.stateVersion = "27.05";
}
