# Jenkins checks

The [`Jenkinsfile`](Jenkinsfile) checks pull requests and `main` of this
repository and reports the result to GitHub. It deploys nothing. Jenkins runs on
the cluster and is defined in
[homelab-k8s](https://github.com/rmadc/homelab-k8s), under `apps/jenkins`.

The `Scan images` stage runs Trivy on every pinned image in the Compose files,
every afternoon on `main` (around 15:00, Europe/Madrid), and in builds whose
changes include a Compose file. It fails the build on a CRITICAL vulnerability
that has a fix, unless `.trivyignore.yaml` accepts it with a reason and an
expiry date.

A passing check covers only what the `Jenkinsfile` runs. It does not validate
the Compose files or the NixOS configurations. A pull request can change its own
checks, so review changes to the `Jenkinsfile` carefully.

[`CONCEPTS.md`](CONCEPTS.md) is a reminder of the Jenkins concepts practised.
