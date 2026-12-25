# fedlink: the Freenet <-> ActivityPub bridge (github.com/free-network/fedlink).
# The Cloudflare tunnel (ingress in the dashboard) serves
#   freenet-fedlink.com and *.freenet-fedlink.com -> http://localhost:9090
#   admin.freenet-fedlink.com (behind Cloudflare Access) -> http://localhost:9100
# keeping the Host header; "admin" is a subdomain the bridge never gives out.
{ fedlink, pkgs, ... }:

{
  services.fedlink-bridge = {
    enable = true;
    settings = {
      domain = "freenet-fedlink.com";
      # The public side: ActivityPub, webfinger, the account pages.
      bind = "127.0.0.1:9090";
      # The admin UI and API: no authentication of its own, loopback only.
      admin_bind = "127.0.0.1:9100";
      node = "ws://127.0.0.1:7509/v1/contract/command?encodingProtocol=native";
      # The portal page people get accounts on, published on Freenet.
      portal = "${fedlink.packages.${pkgs.stdenv.hostPlatform.system}.fedlink-portal}";
      # Apps besides the portal whose personas register with the bridge
      # (a meta contract each): Radica.
      client_apps = [
        { name = "Radica"; path = "/v1/contract/web/Ex88TLL48HQPA6CuYQuhc2zKFjcEdUeHbreNBrfVL2Sw/"; }
      ];
      # LLM moderation of portal names and profiles (an OpenAI-compatible API).
      # Its key is OPENAI_API_KEY in the root-only env file below.
      moderation = {
        model = "deepseek-flash";
        api_base = "https://api.deepseek.com/v1";
      };
    };
  };

  systemd.services.fedlink-bridge = {
    after = [ "freenet-node.service" ];
    wants = [ "freenet-node.service" ];
    # Secrets are root-only files on the host, never in the Nix store.
    serviceConfig.EnvironmentFile = "/var/lib/fedlink-secrets/moderation.env";
  };
  systemd.tmpfiles.rules = [ "d /var/lib/fedlink-secrets 0700 root root -" ];
}
