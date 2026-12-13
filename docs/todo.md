# To do

Ideas that were chosen but not started, newest first.

## OpenBao (secrets manager)

Keep the lab's secrets in one place instead of loose `.env` files on one PC.
OpenBao is the open source fork of HashiCorp Vault, so the concepts carry over
to Vault in a job. Do it when there is room for more scope.

- Start with one secret of one service before moving the rest.
- Plan how it is unsealed after a restart and how it is backed up.

## k3s with Argo CD (GitOps)

Run a small Kubernetes cluster (k3s) and let Argo CD deploy from this
repository, so a merged pull request becomes a deployment without a manual
switch or `docker compose up`. It is the largest of the ideas, and the best
interview story: declarative deployment from Git with a visible diff.

- It does not fit octopi, which has 1.8 GB of RAM and other workloads. Run it on
  INTELi7, which has 32 GB, in Docker Desktop's Kubernetes or a k3s container.
- Start with one app that is easy to move, such as Homepage, before touching the
  log stack.
- Decide what Argo CD owns. NixOS hosts stay with `nixos-rebuild`.
- Add the Trivy Operator once the cluster runs. The Trivy stage in Jenkins
  scans an image when a pull request changes it. The operator scans what is
  running in the cluster, so it also reports CVEs published after the merge. It
  writes reports as cluster resources, which Grafana can chart and alert on.
  Optional follow-up: sign scanned images with cosign and admit only signed
  images.

## Not chosen yet

- Restic with Backrest: scheduled, encrypted backups with a tested restore. It
  builds on `containers/observability/backup.ps1`.
- CrowdSec: blocks abusive IP addresses from the logs, useful once something
  faces the internet.
- A container registry (Zot or Harbor) with Renovate for automatic version
  updates of the pinned images.
- Windows exporter on INTELi7 (needs one administrator run, see
  `containers/prometheus/README.md`).
- Alerts to a phone: a Telegram bot token for Grafana's contact point.
