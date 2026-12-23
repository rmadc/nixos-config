# To do

Ideas that were chosen but not started, newest first.

## Alloy stops slowly on raptop

A reboot of raptop waits a long time for Alloy to stop (seen by the owner,
2026-12-21). Not confirmed, raptop did not answer when checked. Likely cause:
Alloy keeps retrying to send its last lines to Loki after the network is gone,
until systemd kills it. To confirm: `journalctl -b -1 -u alloy` on raptop.
Likely fix: `TimeoutStopSec = "10s"` on the service in
`hosts/raptop/log-shipping.nix`; unsent lines are buffered on disk (`wal`).

## Finish the repository split

Each machine or tool now deploys from its own repository. The map is in the
README of [homelab-compose](https://github.com/rmadc/homelab-compose). Left to do:

- Move the stacks still under `containers/` to `homelab-compose`, when there is
  another reason to change them. They read their files from a developer
  checkout, which should not run anything. Prometheus moves to the cluster
  instead, because INTELi7 sleeps.
- Before the observability stack moves, move the three Alloy files that
  `hosts/raptop/log-shipping.nix` and `hosts/pitufa/monitoring.nix` read from
  `containers/observability/alloy/` into those host folders.
- Settle the unpushed `work/dockhand-intel` branch, which Dockhand on INTELi7
  runs from.
- Rename this repository to `homelab-nixos`.

## Nexus on the cluster

Argo CD deploys Headlamp and Longhorn from
[homelab-k8s](https://github.com/rmadc/homelab-k8s). Jenkins is written there but
not registered, and Nexus is not there yet. The
plan and its open questions are in the nexus-audio repository,
`docs/delivery-plan.md`. octopi stays on plain Docker: it has too little memory
for k3s.

## Speakers with Ansible

`homelab-ansible` (private) sets up the machines that do not run NixOS. The
speaker rollout is not part of it yet.

## Not chosen yet

- Restic with Backrest: scheduled, encrypted backups with a tested restore. It
  builds on `containers/observability/backup.ps1`.
- OpenBao or Vault: one place for secrets instead of `.env` files.
- CrowdSec: blocks abusive IP addresses from the logs, useful once something
  faces the internet.
- A container registry (Zot or Harbor) with Renovate for automatic version
  updates of the pinned images.
- Windows exporter on INTELi7 (needs one administrator run, see
  `inteli7/prometheus/README.md` in `homelab-compose`).
- Alerts to a phone: a Telegram bot token for Grafana's contact point.
