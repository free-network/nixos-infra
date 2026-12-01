# nixos-infra

NixOS configurations of free-network hosts.

| Host | What |
|---|---|
| `freenet-prod-mkg` | incus container: Freenet node (seeded from the latest release) and [clover-search](https://github.com/free-network/clover-search) crawl/publish/seed |

Secrets are never in this repo or the Nix store; hosts read them from root-only files
(e.g. `/var/lib/clover-search-secrets/`).

Operating `freenet-prod-mkg`: see the `clover-update` skill in clover-search.
