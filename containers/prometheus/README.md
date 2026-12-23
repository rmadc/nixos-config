# Prometheus lab

A learning lab on INTELi7 with Docker Desktop. Prometheus collects metrics from
itself.

## Run

From the repository root, do a dry run, then start the service:

```powershell
docker compose -f containers/prometheus/compose.yaml up -d --dry-run prometheus
```

```powershell
docker compose -f containers/prometheus/compose.yaml up -d prometheus
```

## Look

| Page | Shows |
|---|---|
| http://localhost:9090/targets | Each target and whether its last scrape worked |
| http://localhost:9090/metrics | The raw metrics that Prometheus exposes about itself |
| http://localhost:9090/query | Results of PromQL queries |

The endpoint link on the targets page does not open in the Windows browser.
Prometheus replaces `localhost` in the link with its own hostname, which is the
container ID. Scraping is not affected. Use the `/metrics` URL above.

## What is kept

Only what answers "what is wrong with this machine or program?": about 40 metrics
per machine and 10 per program. `prometheus.yml` lists them; everything else is
dropped before it is stored. To keep something new, add a rule there and restart
the service. What was not kept cannot be recovered.

Samples are kept for one year or 30 GB, whichever comes first. They are in an
anonymous Docker volume: never recreate the stack with `-V` or `down -v`.

## Pi host metrics

`hosts/octopi/configuration.nix` is where `node_exporter` runs as a NixOS service
on `octopi`, with the `systemd` collector for service states. A NixOS deploy
applies it.

The metrics page has no authentication or encryption. The Pi firewall accepts
port 9100 only from INTELi7, at `192.168.1.37`. If that address changes, access
stops until the rule is updated, so reserve the address in the router.

This lab is not fully realistic: Prometheus runs in Docker Desktop on INTELi7, so
it collects nothing while that PC is off or asleep. In production it would run on
an always-on server.

## Windows PCs

`install-windows-exporter.ps1` installs `windows_exporter` (v0.32.2, SHA-256 checked) as a
service on port 9182, with the collectors cpu, memory, logical_disk, net, os and
system. Run it as administrator on the PC. A firewall rule lets only INTELi7
(`192.168.1.37`, and `127.0.0.1` for Prometheus in Docker) reach the port.
THINKPAD ran it on 2026-12-03. `prometheus.yml` has the job `windows` with INTEL
and THINKPAD.

## Concepts

- **Scrape:** Prometheus reads a target's `/metrics` page on a schedule, here
  every 15 seconds.
- **Target:** an address that Prometheus scrapes. `prometheus.yml` lists them.
- **Label:** a `name="value"` pair that separates results of the same metric.
  `{handler="/metrics"}` in a query keeps only the matching results.
- **`up`:** 1 if the last scrape of a target worked, 0 if it failed.
