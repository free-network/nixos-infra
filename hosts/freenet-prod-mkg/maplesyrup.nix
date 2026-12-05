# maplesyrup.space: the maplesyrup Matrix <-> Freenet River bridge
# (github.com/free-network/maplesyrup), its homeserver (Continuwuity) and
# website.
# The Cloudflare tunnel (ingress in the dashboard) serves
#   maplesyrup.space         -> http://localhost:80   (nginx: site, .well-known/matrix,
#                                                      bridge media links /_maplesyrup/)
#   backend.maplesyrup.space -> http://localhost:6167 (Continuwuity)
#   web.maplesyrup.space     -> http://localhost:80   (nginx: FluffyChat web)
# All listen on loopback only; no firewall ports are opened for them.
#
# Secrets are root-only files in /var/lib/maplesyrup-secrets, never in the
# Nix store: master.key (`maplesyrup generate-key`), as_token, hs_token.
{ config, lib, pkgs, ... }:

let
  secrets = "/var/lib/maplesyrup-secrets";
  # The bridge's own config with the tokens read straight from the secrets
  # (by root, in Continuwuity's pre-start), to generate the registration.
  registrationConfig = (pkgs.formats.toml { }).generate "maplesyrup-registration.toml"
    (lib.recursiveUpdate config.services.maplesyrup.settings {
      matrix.as_token_file = "${secrets}/as_token";
      matrix.hs_token_file = "${secrets}/hs_token";
    });
  loopback80 = [
    { addr = "127.0.0.1"; port = 80; }
    { addr = "[::1]"; port = 80; }
  ];
  fluffychatConfig = pkgs.writeText "fluffychat-config.json" (builtins.toJSON {
    defaultHomeserver = "maplesyrup.space";
    # The site's amber (#c8741a) as the Material seed colour.
    colorSchemeSeedInt = 4291327002;
  });
in

{
  services.matrix-continuwuity = {
    enable = true;
    settings.global = {
      server_name = "maplesyrup.space";
      address = [ "127.0.0.1" "::1" ];
      port = [ 6167 ];
      # Delegation also served by Continuwuity itself, for clients that ask
      # backend.maplesyrup.space directly.
      well_known = {
        client = "https://backend.maplesyrup.space";
        server = "backend.maplesyrup.space:443";
      };
    };
  };

  # Registers (or re-registers, same id) the bridge's appservice on every
  # start, so the registration always matches the config and the tokens. A
  # root pre-start writes it as an extra config file with `admin_execute`
  # (the service's syscall filter forbids pipes, so no shell plumbing in it).
  systemd.services.continuwuity.serviceConfig = {
    ExecStartPre = "+${pkgs.writeShellScript "continuwuity-maplesyrup-registration" ''
      set -euo pipefail
      f=/run/continuwuity/maplesyrup-appservice.toml
      reg=$(${lib.getExe config.services.maplesyrup.package} generate-registration -c ${registrationConfig})
      fence='```'
      q="'"; lit="$q$q$q" # a TOML literal string: the YAML needs no escaping
      [[ $reg != *"$lit"* ]]
      umask 077
      printf '[global]\nadmin_execute = [%sappservices register\n%s\n%s\n%s%s]\n' "$lit" "$fence" "$reg" "$fence" "$lit" > $f
      chown ${config.services.matrix-continuwuity.user} $f
    ''}";
    ExecStart = lib.mkForce "${lib.getExe config.services.matrix-continuwuity.package} -c /run/continuwuity/maplesyrup-appservice.toml";
  };

  services.maplesyrup = {
    enable = true;
    masterKeyFile = "${secrets}/master.key";
    asTokenFile = "${secrets}/as_token";
    hsTokenFile = "${secrets}/hs_token";
    settings = {
      matrix = {
        homeserver_url = "http://127.0.0.1:6167";
        server_name = "maplesyrup.space";
        # Served through nginx on maplesyrup.space below.
        media_url_base = "https://maplesyrup.space";
      };
      # Users from any Matrix server may use the bridge.
      permissions = {
        "*" = "user";
        "@clover:maplesyrup.space" = "admin";
      };
    };
  };
  systemd.services.maplesyrup = {
    after = [ "continuwuity.service" "freenet-node.service" ];
    wants = [ "continuwuity.service" "freenet-node.service" ];
  };
  systemd.tmpfiles.rules = [ "d ${secrets} 0700 root root -" ];

  services.nginx = {
    enable = true;
    recommendedGzipSettings = true;
    virtualHosts."maplesyrup.space" = {
      default = true;
      listen = loopback80;
      root = ./maplesyrup-site;
      locations."/.well-known/matrix/".extraConfig = ''
        default_type application/json;
        add_header Access-Control-Allow-Origin "*";
      '';
      # Matrix files linked from River (only this path of the bridge).
      locations."/_maplesyrup/media/".proxyPass = "http://127.0.0.1:29330";
    };
    virtualHosts."web.maplesyrup.space" = {
      listen = loopback80;
      root = pkgs.fluffychat-web;
      locations."= /config.json".alias = fluffychatConfig;
    };
  };
}
