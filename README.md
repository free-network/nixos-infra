# nixos-infra

NixOS configurations of free-network hosts.

| Host | What |
|---|---|
| `freenet-prod-mkg` | incus container: Freenet node (seeded from the latest release), [clover-search](https://github.com/free-network/clover-search) crawl/publish/seed, the [fedlink](https://github.com/free-network/fedlink) bridge for `freenet-fedlink.com`, [bumblebee](https://github.com/free-network/bumblebee) (GitHub ↔ Hive mirrors) for `bumblebee-mirror.dev`, a public [libp2p-rtc](https://github.com/free-network/libp2p-rtc) relay on port 4001 and its lag collector (onion service, dashboards on `localhost:7702` via the tunnel), and [libp2p-nodetrust](https://github.com/mkg20001/rust-libp2p-nodetrust) (DNS, proof and issue servers) for `nt.libp2p-nodetrust.dev` with its start page on `libp2p-nodetrust.dev` |

Secrets are never in this repo or the Nix store; hosts read them from root-only files
(e.g. `/var/lib/clover-search-secrets/`).

Operating `freenet-prod-mkg`: see the `clover-update` skill in clover-search, and
the `fedlink-update` skill in fedlink for the bridge.
