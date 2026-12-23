# Octopi operations and migration handoff

This records the migration checkpoint from 2026-11-25, with the legacy container's status updated
on 2026-12-13. Runtime state can change; inspect
the host before acting. Never overwrite the original OctoPrint SD card, its
backup image, or the extracted root filesystem archive. The original archive
was identified as `D:\SD-images\octopi-rootfs_69eed6d7.tar.xz` on INTELi7;
verify that path and the backup image location before relying on either.

## Host and deployment

- Raspberry Pi 4 Model B rev 1.1, 2 GB RAM, hostname `octopi`, static Ethernet
  address `192.168.1.81`. The Windows SSH alias `octoprint` connects as `ra`.
- The NixOS flake checkout is `/etc/nixos`. The `octopi` flake entry imports
  `hosts/octopi/configuration.nix`, its hardware module, and
  `hosts/octopi/buster-container.nix`. Docker and Compose are enabled there.
- On the Pi, `sudo /etc/nixos/scripts/deploy.sh` checks for a clean checkout,
  fast-forward pulls, and switches NixOS using the short hostname. It does not
  build images or run Compose. See the root README for checkout and revision
  commands. Git edits should normally be made on INTELi7 and pushed first.
- `ra` is in the Docker group, which effectively grants root-level host access.
  SSH public keys are declared in the host configuration; private keys do not
  belong in Git. The SSH alias and its private key are Windows configuration,
  not supplied by this repository.

## Running services

| Component | Definition | Startup and operational state |
| --- | --- | --- |
| Legacy container | `hosts/octopi/buster-container.nix` | Stopped and masked on 2026-12-13; retained rootfs at `/var/lib/machines/octopi-buster`. |
| OctoPrint | `octopi/octoprint/compose.yaml` in [homelab-compose](https://github.com/rmadc/homelab-compose) | Official `octoprint/octoprint:1.11.8`, HTTP port 80, `octoprint-data` volume. |
| Telegram jobs | `compose.yaml` in a private repository | Three separately built services. |
| Portainer | `containers/portainer/compose.yaml` | `portainer/portainer-ce:lts`, HTTPS UI on port 9443 (LAN), `portainer-data` volume. Needs the NixOS firewall rule. Deployed and running; the admin user was created in the UI on 2026-11-24. |
| DockGraph | `containers/dockgraph/compose.yaml` | `dockgraph/dockgraph:0.5.0`, read-only topology viewer, LAN port 7800, no password (home-lab choice), no volume. Needs the NixOS firewall rule. |

Docker is enabled at boot; the legacy container's systemd unit is masked. The six Docker
containers use `restart: unless-stopped`; Docker restarts existing containers,
but does not automatically create them from Git on a fresh host. A manually
stopped container can remain stopped. NixOS deploys do not apply Compose edits.

```sh
systemctl status octopi-buster docker
docker ps -a
docker volume ls
docker compose -p octoprint ps
docker compose -p telegram ps
```

To apply reviewed Compose changes, use the relevant project directory and
`docker compose up -d`; use `docker compose up -d --build` for Telegram code or
Dockerfile changes. These
commands may recreate containers: do not do that during a print. Never use
`down -v` as routine cleanup; it removes named volumes.

## Names and the floating address

`modules/ra-mad-dns.nix` runs dnsmasq (the `ra.mad` records) and keepalived on
octopi as the backup half of a pair with naked. naked holds the floating address
`192.168.1.10` while its dnsmasq answers; if that stops, octopi takes the address
within a few seconds. The plan and the reasons are in the Nexus Audio repository,
`docs/delivery-plan.md`; naked's side is in `homelab-ansible`.

- The records are `modules/ra.mad.hosts`, a copy of the file in `homelab-ansible`.
  Keep them identical: `pwsh scripts/check-dns-records.ps1`. A name missing on one
  server is a final "does not exist" answer, so edit both and apply both before
  anything starts using a new name.
- Port 53 (TCP and UDP) and the VRRP protocol (112) are open in the firewall.
- octopi's own lookups still use the operator's resolvers (the NetworkManager
  profile); they do not depend on the floating address.
- Check after a switch: `systemctl status dnsmasq keepalived`, then
  `dig @192.168.1.81 naked.ra.mad`. The address `192.168.1.10` appears on
  `end0` only while naked is down or its dnsmasq is not answering.

## OctoPrint

The official image tag is `1.11.8`. An image tag can be republished, so a tag alone
does not guarantee an identical future image. The experimental custom image and
OctoPrint 2.x lab image were not the deployed service. A successful Cura print and printer
power-off/power-on reconnect were observed. On 2026-11-24 the Pi rebooted with
the printer off: the legacy container and the OctoPrint and three Telegram containers
started, OctoPrint responded on HTTP, and the printer connected after it was
powered on. Portainer and DockGraph were added after that reboot; their startup
after a reboot has not been verified. Webcam setup is deferred.

The original legacy-container settings and profiles were copied into
`octoprint-data` at `/octoprint/octoprint`; uploads, generated web assets and
old logs were excluded. OctoPrint regenerates web assets. Its web user `octo`,
settings, printer profiles, scripts, plugin data, new uploads, and generated
files now live in this volume. Installed Python plugins live in
`/octoprint/plugins` in the same volume, so recreating a container while
preserving the volume keeps them. Web-installed plugin versions are not
declared in Git. At the checkpoint: PrettyGCode 2.6.0, SmartPreheat 0.0.6,
Tempsgraph 0.3.7, and the local `convert_TF_SD.py` plugin were loaded. The
latter rewrites TF to SD in printer responses; whether this firmware still
needs it has not been established. UI Customizer was not reinstalled.

OctoPrint's in-app restart command was corrected to
`s6-svc -r /var/run/s6/services/octoprint` and tested. The old legacy host
reboot and shutdown commands were removed from its settings; the web UI does
not provide NixOS host power control. These settings live in the volume, not
in the Compose file. The legacy container's OctoPrint and HAProxy services were disabled;
the old self-signed HTTPS endpoint is no longer provided.

The host `/dev` is mounted read-only at `/host-dev` and the container permits
character devices with USB ACM major 166. This makes changing devices visible
but exposes host device names and permits ACM devices generally, not solely
the printer. The selected additional serial path is
`/host-dev/serial/by-id/usb-marlinfw.org_Marlin_USB_Device_0F00300FAF4A10485D67AA23F50020C4-if00`.
The path is device-specific. Confirm the correct printer before changing it.

## Telegram data and recovery

The jobs' private repository describes schedules, file-backed secrets and volumes.
The Compose definitions and job scripts are in Git; the files under
`/var/lib/telegram-jobs/secrets/` and volumes `TG-hb-status`,
`TG-mark-as-read` and `TG-moon-clock` are not. The two Telethon sessions are
separate authorizations for the same Telegram account. `TG-hb-status` includes
`hb_status.log`, which is application result history; operational logs go to
Docker. The old volumes `TG-data`, `TG-moon`, `TG-logs` and earlier
`octopi-telegram_*` volumes were removed during cleanup after containing
historical copies of data, logs and sessions. Do not assume those copies remain.

The moon job tracks messages in its state and deletes selected tracked messages
between 36 and 48 hours old, intentionally retaining some representatives.
Previously observed old messages were no longer tracked and had passed the
deletion window. Their desired cleanup policy remains undecided; do not assume
all old messages are unwanted or delete them automatically.

Rebuilding Telegram images uses a floating Python slim base image
and its distribution's package repositories even though job requirements are pinned.
Rebuilding later can therefore yield different image contents. Back up the
current image digests if exact deployments matter.

## Legacy container and remaining work

The legacy container was stopped and its service masked on 2026-12-13. Its retained filesystem
is at `/var/lib/machines/octopi-buster`; `/home/ra/buster` is a convenience
symlink to it. The guest SSH service on port 2222 is unavailable while the legacy container
is stopped. The `ra` account has traversal access to `/var/lib/machines` and
read/traversal access to the existing legacy tree via POSIX ACLs (set on
2026-12-13); no write access was added. Newly created files may need their own
ACLs. The retained tree can contain credentials and other private data.

When running, the legacy container shares the host network; it is not network-isolated.
Its cron, `erika-watchdog` and `erika-telegram` services were running at the
checkpoint. The six obsolete FTX lending-rate cron entries were commented out
in the legacy container's `/etc/crontab`; scripts and logs remain. A pre-change copy is at
`/etc/crontab.before-ftx-disabled-20261124` inside the legacy container. These are guest
filesystem changes, not declarations in the NixOS repository.
The Erika watchdog was previously configured to reach the Windows INTELi7
service at `192.168.1.37`; its remote allowlist was adjusted for both the
original Pi and the NixOS Pi. Verify the live Windows configuration rather
than assuming that local, uncommitted code changes were deployed.

The custom Pi Music Link OctoPrint plugin was a navbar shortcut to a multiroom
coordinator, not the coordinator itself. It was not reinstalled. The previously
identified dashboard `http://octoprint:32125` did not respond at the checkpoint;
the cause and both audio setups remain to be investigated separately. Keep the
audio services separate from the OctoPrint container.

A built-in OctoPrint backup made from the legacy container for migration comparison is at
`/home/pi/octoprint-comparison-20261124.zip` inside the legacy container, with uploads and
timelapses excluded. Comparison found all 29 backed-up files in the copied
Docker data, though some runtime files subsequently changed.

On 2026-11-25 the Docker inventory contained only the six running containers
listed above, their six images, the five named volumes `TG-hb-status`,
`TG-mark-as-read`, `TG-moon-clock`, `octoprint-data`, and `portainer-data`,
and the default and active project networks. The stopped test containers and
their old volumes and images had been removed. Inspect live state before
assuming this remains current; build cache is separate from these objects.

## Known issue: the SD card stalls under write bursts

On 2026-12-20 octopi hung after about 19 days of uptime. The console printed
`task kworker/0:2 blocked for more than N seconds`, with N growing past 700.
SSH accepted the connection but never sent its banner, the local resolver gave
no answers, and no key press helped. The floating DNS address stayed up on
naked. Only a power cycle brought octopi back, and the containers started by
themselves.

What the journal shows. Its last line, at 20:49:48, is the Nix daemon accepting
a `nix-shell` that was about to fetch and unpack two tools into `/nix/store`.
Nothing is logged after that, because the journal lives on the card that hung.
There are no kernel warnings in the 40 minutes before, and no card or file
system errors in that boot or the one before. The call trace that would name
what the thread waited on scrolled off the console and is lost.

What is not known. The write burst from unpacking the store paths is the likely
trigger, but it is not proven; the benchmarks that were meant to run next may
never have started. Memory was not the cause: octopi has 2 GB of RAM, no swap,
and about 1 GB of it was cache.

The card is a 32 GB SD card made in 04/2022. It carries Docker, the Nix store,
the journal and the OctoPrint data. When it stalls, everything that touches the
disk stalls with it, including logins. Memory settings such as swap, an
out-of-memory killer or a memory guarantee for `sshd` would not have prevented
this.

Until the storage changes:

- Do not run benchmarks, large downloads, `nix-shell` fetches or tree-wide
  reads such as `du` on the store on octopi. Do that work on another machine.
- Keep each rebuild to what it needs, and expect it to write to the card.
- After a hang, read the previous boot with `journalctl -k -b -1`. If it ends
  abruptly, the disk hung before it could log.

The fix is to boot from a USB SSD. The Pi 4 can boot from USB once its
bootloader allows it, and a rev 1.1 board may need a one-time bootloader update;
check this before relying on it. Copy the card to the SSD byte for byte, keep
the root partition ID, and remove the card before the first boot from the SSD,
because two drives with the same ID confuse the system. Use a USB 3 port and an
adapter known to work with the Pi 4.

## Backups and fresh-host recovery

Git alone cannot recover the system. Maintain separate protected, preferably
off-device backups of:

- The original SD image, original archive and legacy-container rootfs, including
  `/var/lib/machines/octopi-buster` and any changes made after extraction.
- `octoprint-data` and all required `TG-*` named volumes, including historical
  result data and Telethon session files. Container images are not backups.
- `portainer-data`, if the Portainer configuration and admin account should be
  restored rather than set up again.
- `/var/lib/telegram-jobs/secrets/`, SSH private keys and other credentials;
  store them securely outside Git. Session files are credentials too.

For consistent backups of live databases and session files, stop the relevant
jobs or use a verified application-consistent snapshot. Restore and test on a
separate target before relying on a backup; do not run duplicate active bots or
two OctoPrint instances connected to one printer. Preserve file ownership,
permissions and symlinks. OctoPrint's built-in Backup & Restore can exclude
uploads and reinstall repository plugins, but may install newer plugin versions
and can retain machine-specific settings that need review.

On a replacement host: restore host-specific NixOS hardware configuration and
network access; deploy NixOS and Docker; restore the required secrets and
volumes; check paths, permissions and device identity; then apply the Compose
projects and validate each service. Restore the legacy container separately if its remaining
services are still required. No automated full-host recovery procedure has yet
been tested.
