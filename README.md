# NixOS configuration

This repository can hold configurations for multiple NixOS hosts. The commands
below use `octopi` as an example and are run on that Pi unless otherwise stated.
Its flake entry selects `hosts/octopi/configuration.nix`, which imports the
hardware and Buster container modules and enables Docker and Compose.

## Layout and shared settings

| Path | Contents |
| --- | --- |
| `flake.nix` | One `nixosConfigurations` entry per host |
| `modules/common.nix` | Settings shared by all hosts |
| `hosts/<name>/` | Host configuration, including its hardware configuration |
| `containers/` | Docker Compose projects, applied separately from NixOS |

Each host's `configuration.nix` imports `../../modules/common.nix`. It sets the
time zone, enables NetworkManager, SSH and flakes, and installs Git.

- Put a setting in `modules/common.nix` only if every host should have it. A
  change there affects all hosts, so preview each one before deploying it.
- Keep users, SSH keys, sudo rules, boot loader, firewall, network profiles,
  hardware settings and `system.stateVersion` in the host's directory.
- NixOS merges lists such as `environment.systemPackages`: a host adds its own
  packages without repeating the shared ones.
- A new host needs its directory, the shared import and a `flake.nix` entry.

`raptop` also enables compressed swap in RAM (`zramSwap.enable`). It gives
headroom during memory peaks but adds no physical memory. Check it with
`swapon --show` or `zramctl`.

## Making changes

`main` is protected: make changes on a branch and merge them through a pull
request. Jenkins must report a passing check first. See the
[Jenkins lab](containers/jenkins/README.md), including what the check does not
cover.

## First checkout

On a host where `/etc/nixos` does **not** already exist, clone the repository:

```sh
sudo git clone https://github.com/rmadc/nixos-config.git /etc/nixos
```

A normal NixOS installation already has an `/etc/nixos` directory. Inspect and
back up that directory before replacing it with a checkout; cloning into a
non-empty directory will fail. Do not overwrite its configuration blindly. This
repository's `octopi` hardware configuration is specific to that machine; a
new host needs its own hardware configuration and flake entry.

The current `octopi` already has the repository checked out at `/etc/nixos`;
do not clone it again. Git commands below use `sudo` because that checkout is
owned by root.

## Adopt the checkout on raptop

Use this once on a host whose `/etc/nixos` still holds the installer-generated
files. Do not rebuild from those files after switching to this repository: they
may select a different bootloader. Skip this section if `/etc/nixos` is already
a Git checkout.

Move the old directory aside and clone the repository:

```sh
sudo mv /etc/nixos /etc/nixos.pre-flake
sudo git clone https://github.com/rmadc/nixos-config.git /etc/nixos
```

Build and preview without activating. Run the build outside the checkout: it
creates a `result` link in the current directory.

```sh
cd /tmp
sudo nixos-rebuild build --flake /etc/nixos#raptop
nix store diff-closures /run/current-system ./result
sudo nixos-rebuild dry-activate --flake /etc/nixos#raptop
```

After reviewing the output, deploy with the script described below. Keep the
`/etc/nixos.pre-flake` backup until the deployed system has survived a reboot.
Then it can be deleted.

## Update and deploy

For example, on `octopi`, run:

```sh
sudo /etc/nixos/scripts/deploy.sh
```

The script checks that the checkout has no uncommitted or untracked changes,
then pulls the current branch with `git pull --ff-only`. It stops if the pull
fails. It prints the resulting commit and runs `nixos-rebuild switch`; the
system is built before activation, and a failed build stops the deployment.
Review upstream changes before running it because it deploys the latest commit
on the current branch automatically.

The script works out the repository location from its own path and selects the
flake configuration using the machine's short hostname. For example, on
`octopi` it deploys `nixosConfigurations.octopi`. Each machine needs a matching
entry in `flake.nix`. For a checkout elsewhere, use that checkout's script path.
If the checkout has local changes or the pull cannot fast-forward, inspect and
resolve that state before continuing.

When upgrading from a checkout that has the older script without automatic
pulling, pull once manually before using the command above:

```sh
sudo git -C /etc/nixos pull --ff-only
```

## Check what is running

```sh
readlink -f /run/current-system
nixos-version --configuration-revision
sudo git -C /etc/nixos rev-parse HEAD
```

The running generation records its configuration commit in
`system.configurationRevision`. Compare it with the checkout's `HEAD` to check
whether the current checkout is deployed. A revision ending in `-dirty` means
the build used uncommitted changes and cannot be reproduced from a commit
alone.

## Containers

The Buster installation runs as the `octopi-buster` systemd-nspawn service.
NixOS enables Docker; OctoPrint and the Telegram jobs are managed separately
with Docker Compose. `deploy.sh` pulls and applies NixOS configuration only:
it does **not** build or apply either Compose project. Existing containers start
after boot via Docker's `unless-stopped` policy.

- [Octopi operations, migration and recovery](docs/octopi-operations.md)
- [OctoPrint Compose and migration notes](containers/octoprint/README.md)
- [Telegram jobs, data and secrets](containers/telegram/README.md)
- [Portainer web UI for Docker](containers/portainer/README.md)
- [DockGraph topology viewer](containers/dockgraph/README.md)

## Reports and scripts

- [`docs/closure-size-2026-12-03.md`](docs/closure-size-2026-12-03.md): what takes space on raptop and octopi.
- `scripts/flake-age.ps1`: shows each flake input with its revision and age, from `flake.lock`.
