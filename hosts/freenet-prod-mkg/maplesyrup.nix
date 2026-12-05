# maplesyrup.space: the Matrix homeserver (Continuwuity) for the maplesyrup
# Matrix <-> Freenet River bridge, and its static website.
# The Cloudflare tunnel (ingress in the dashboard) serves
#   maplesyrup.space         -> http://localhost:80   (nginx: site + .well-known/matrix)
#   backend.maplesyrup.space -> http://localhost:6167 (Continuwuity)
# Both listen on loopback only; no firewall ports are opened for them.
{ ... }:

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
      listen = [
        { addr = "127.0.0.1"; port = 80; }
        { addr = "[::1]"; port = 80; }
      ];
      root = ./maplesyrup-site;
      locations."/.well-known/matrix/".extraConfig = ''
        default_type application/json;
        add_header Access-Control-Allow-Origin "*";
      '';
    };
  };
}
