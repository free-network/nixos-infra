# bumblebee-mirror.dev: Bumblebee, the GitHub <-> Hive mirror
# (github.com/free-network/bumblebee), with its status page on Freenet.
# The Cloudflare tunnel (ingress in the dashboard) serves
#   bumblebee-mirror.dev -> http://localhost:8470   (web UI, OAuth callback, /webhook)
# It listens on loopback only; no firewall ports are opened for it.
#
# Secrets are root-only files in /var/lib/bumblebee-secrets, never in the Nix
# store, handed to the service with LoadCredential: the GitHub App's
# client-secret, private-key.pem and webhook-secret (App "bumblebee-mirror").
{ ... }:

let
  secrets = "/var/lib/bumblebee-secrets";
in
{
  services.bumblebee = {
    enable = true;
    settings = {
      listen = "127.0.0.1:8470";
      public_url = "https://bumblebee-mirror.dev";
      node = "127.0.0.1:7509";
      poll_interval = "5m";
      status_page.enable = true;
    };
    github = {
      appId = 6071627;
      clientId = "Iv23liW6GLm9RcSnoZuT";
      clientSecretFile = "${secrets}/client-secret";
      privateKeyFile = "${secrets}/private-key.pem";
      webhookSecretFile = "${secrets}/webhook-secret";
    };
  };

  systemd.services.bumblebee = {
    after = [ "freenet-node.service" ];
    wants = [ "freenet-node.service" ];
  };
  systemd.tmpfiles.rules = [ "d ${secrets} 0700 root root -" ];
}
