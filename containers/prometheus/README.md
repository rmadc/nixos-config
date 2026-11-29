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

The `node-exporter` service in `compose.yaml` is only a practice target. It does
not report the real INTELi7 host.

## Concepts

- **Scrape:** Prometheus reads a target's `/metrics` page on a schedule, here
  every 15 seconds.
- **Target:** an address that Prometheus scrapes. `prometheus.yml` lists them.
- **Label:** a `name="value"` pair that separates results of the same metric.
  `{handler="/metrics"}` in a query keeps only the matching results.
- **`up`:** 1 if the last scrape of a target worked, 0 if it failed.
