# libp2p-rtc's lag collector (https://github.com/free-network/libp2p-rtc/tree/trunk/collector):
# nodes send anonymous lag reports to its onion service (address in
# /var/lib/private/rtc-collector/onion-address); nothing to open in the firewall.
# The Cloudflare tunnel (ingress in the dashboard) serves
#   libp2p-rtc-lag.mkg20001.net -> http://localhost:7702
{ libp2p-rtc, ... }:

{
  services.rtc-collector = {
    enable = true;
    package = libp2p-rtc.packages.x86_64-linux.default;
    httpListen = "127.0.0.1:7702";
  };
}
