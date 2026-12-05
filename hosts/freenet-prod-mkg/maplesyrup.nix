# maplesyrup.space: the Matrix homeserver (Continuwuity) for the maplesyrup
# Matrix <-> Freenet River bridge, and its static website.
# The Cloudflare tunnel (ingress in the dashboard) serves
#   maplesyrup.space         -> http://localhost:80   (nginx: site + .well-known/matrix)
#   backend.maplesyrup.space -> http://localhost:6167 (Continuwuity)
#   web.maplesyrup.space     -> http://localhost:80   (nginx: FluffyChat web)
# All listen on loopback only; no firewall ports are opened for them.
{ pkgs, ... }:

let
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
    };
    virtualHosts."web.maplesyrup.space" = {
      listen = loopback80;
      root = pkgs.fluffychat-web;
      locations."= /config.json".alias = fluffychatConfig;
    };
  };
}
