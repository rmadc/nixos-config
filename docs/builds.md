# Building the NixOS systems

Status: designed, not built. It needs Jenkins in the cluster first.

## The aim

Machines download their system instead of building it. Semaphore then only
switches, octopi never builds, and a configuration that does not build is
caught before it reaches a machine.

```
merge to main
  -> Jenkins pod in the cluster (amd64)
       evaluates every host
       builds the amd64 host itself
       sends arm64 builds to pitufa over SSH (Nix remote builder)
  -> results pushed to an Attic cache in the cluster
  -> Semaphore switches a machine, which only downloads
```

Evaluation does not depend on the processor, so the amd64 pod can do it for
arm64 hosts too. Only the build steps need arm64 hardware. The switch runs with
`--max-jobs 0`, so a missing result fails the job instead of building on the
machine. Pull requests are built as a check.

## Who does what

The steps live in a `Jenkinsfile` in this repository. Jenkins notices a merge by
checking GitHub every few minutes, as GitHub cannot reach the LAN, and starts an
agent pod that runs Nix and is removed afterwards. Argo CD keeps Jenkins and
Attic installed and takes no part in the builds. Nothing is switched without a
run started by hand in Semaphore.

## Why this shape

- Local first, chosen over GitHub Actions with a hosted cache.
- No deployment framework: Nix's remote builders cover it.
- tapepi is never used to build.

## pitufa's three jobs

Arm builder, third k3s server and backup server. Watch these:

- Memory is tight for a k3s server plus builds and backups.
- etcd is sensitive to slow disks. Run builds and backups at low CPU and disk
  priority, and keep ordinary pods off her.
- A backup on her disk is one copy in the same house. Important data needs
  another elsewhere. No backups exist today.

## Before octopi can be switched by Semaphore

- Add it to the Ansible inventory and to the job's machine list.
- Give Semaphore's SSH key access.
- Semaphore runs in a container on octopi, so run the switch as its own service
  there: a restart of Docker must not kill it halfway.

## Open

- Attic describes itself as an early prototype. Losing the cache only means
  building again.
- How machines trust the cache (its signing key) is not designed yet.
- If the cluster is down, nothing new can be built or downloaded from the cache.
