# Observability lab: logs

Loki stores logs, Grafana shows them, and Alloy reads the Nexus Audio log files
on INTELi7 and sends them to Loki. It runs in Docker Desktop on INTELi7, like the
[Prometheus lab](https://github.com/rmadc/homelab-compose/tree/main/inteli7/prometheus/README.md). Nexus Audio writes the logs; this
folder only collects them. The log names and line format are described in the
Logs section of `docs/operations.md` in the `nexus-audio` repository.

## Run

Create `containers/observability/.env` from `.env.example` and set a password.
Git ignores `.env`.

```powershell
Copy-Item containers/observability/.env.example containers/observability/.env
```

From the repository root, do a dry run, then start the services:

```powershell
docker compose -f containers/observability/compose.yaml up -d --dry-run
```

```powershell
docker compose -f containers/observability/compose.yaml up -d
```

Loki answers `http://localhost:3100/ready` about 15 seconds after it starts. Its
image has no shell, so the compose file has no healthcheck for it.

## Look

| Page | Shows |
|---|---|
| http://localhost:3000 | Grafana. Sign in as `admin` with the password in `.env`. |
| http://localhost:3000/d/nexus-start-timing | Start timing: track ready after prepare, command time, where songs came from, `TIMING` lines, errors and mutes |
| http://localhost:3000/explore | Free queries on the Loki data source |
| http://localhost:12345 | Alloy's own page, with the state of each component |

## Dashboard files

Grafana loads the dashboards from `grafana/dashboards/` and picks up a changed
file within about half a minute, without a restart.

That needs `updateIntervalSeconds` above 10 in
`grafana/provisioning/dashboards/dashboards.yaml`. With 10 or less, the default,
Grafana does not look at the files: it waits for the file system to report a
change. The folder is a Windows drive mounted into a Linux container, and those
reports do not cross that mount. The container shows the new file while Grafana
keeps the old dashboard, until a restart. A larger value makes Grafana read the
folder on a timer instead.

Reproduced in a disposable Grafana with the same image: with the default, neither
an edited nor a replaced file was loaded; with 30, an edit was loaded after about
24 seconds. A change to `dashboards.yaml` itself still needs a restart.

## What is collected

| Label | Values |
|---|---|
| `host` | The machine: `INTEL` here |
| `role` | `adapter`, `renderer`, `renderer-errors`, `incidents` |

The video ID and similar details stay in the line, not in a label, so the
number of streams stays small.

Every Nexus log line begins with a UTC stamp such as `2026-12-03T14:12:07.274Z`.
Alloy uses it as the time of the entry. A line without that stamp, such as one
written before the stamp existed, is not sent. A line that continues the one
before it (the rows under an incident header) stays in the same entry.

`TIMING` lines hold JSON, which a query can read with `regexp`, `line_format`
and `json`. The dashboard shows how.

## Settings

| Setting | Value | Where |
|---|---|---|
| Retention | 30 days | `loki/config.yaml`, `retention_period` |
| Old samples accepted | 30 days, so a machine that was off can send its backlog | `loki/config.yaml`, `reject_old_samples_max_age` |
| Ports | Loki 3100, Grafana 3000, Alloy 12345 | `compose.yaml` |
| Logs folder | `NEXUS_LOGS_DIR`, default `C:/Users/Ra/Code/nexus-wasapi-lab/logs` | `compose.yaml` |

Loki and Grafana have no encryption. Loki has no authentication. Docker Desktop
publishes their ports on every interface of INTELi7, so keep them on the home
LAN. Windows Firewall decides which other machines can reach them.

## Limits

- This is a lab. It runs while INTELi7 is on and Docker Desktop is running. Logs
  of other machines stay on those machines while it is off. They reach Loki once
  those machines send them, within the 30 days.
- The Nexus renderer log is overwritten at each renderer start, so it only holds
  the current run.
- INTELi7, THINKPAD and RAPTOP are collected. The config for octopi is here and
  runs from `containers/alloy-octopi/` (see below).
- Grafana alerts (`grafana/provisioning/alerting/log-silence.yaml`) show in Grafana
  when a machine sends no logs: octopi after 1 hour, the speakers after 12
  hours. `stack-down.yaml` alerts when Loki, Grafana or Prometheus stop
  answering the lab Prometheus, or a machine stops answering it. They have no
  contact point, so nothing is sent out. Grafana cannot alert that Grafana
  itself is down, and nothing watches INTEL being off.

## Backup

`backup.ps1` writes `loki-data-<UTC time>.tar.gz` and
`grafana-data-<UTC time>.tar.gz` (plus `caddy-data-` and `authelia-data-` for the
gateway, which keep the root certificate and its private key, so keep the
archives private) to `~\Backups\observability` (or `-Destination`)
and keeps the last 7 of each. Loki is stopped for a few seconds during the copy;
Alloy on each machine sends the lines it held afterwards. Dashboards and alerts
come from this repository, so the Grafana archive only holds its own database
and settings. Nothing runs the script on a schedule yet. Keep the archives on
another disk than Docker's.

To restore, stop the stack, then unpack an archive into its volume:

```powershell
docker compose down
docker run --rm -v observability_loki-data:/v -v ${PWD}:/b alpine sh -c "rm -rf /v/* && tar xzf /b/loki-data-<time>.tar.gz -C /v"
docker compose up -d
```

## Alloy configs

| File | For | Reads | State |
|---|---|---|---|
| `alloy/nexus-files.alloy` | Any speaker | The Nexus log files, from `NEXUS_LOGS_DIR`, host label from `LOG_HOST` | Runs on INTELi7 in `compose.yaml`, and on THINKPAD through `install-alloy-windows.ps1` |
| `alloy/install-alloy-windows.ps1` | A Windows speaker | Installs Alloy v1.22.0 (SHA-256 checked) in `~\alloy` and starts it at logon as the task `Nexus Alloy` | Ran on THINKPAD on 2026-12-03 |
| `alloy/journal-raptop.alloy` | RAPTOP | The `nexus-adapter.service` journal | Runs on RAPTOP through `hosts/raptop/log-shipping.nix` |
| `alloy/docker-octopi.alloy` | octopi | The Docker logs of the `nexus-audio` Compose project | Runs on octopi through `containers/alloy-octopi/` once deployed |

The Windows install needs one elevated run, to register the Windows Event Log
source `Alloy` that Alloy writes to when its output is redirected. Copy the
script and `nexus-files.alloy` to the PC, then run:

```powershell
pwsh install-alloy-windows.ps1 -LokiUrl http://192.168.1.37:3100/loki/api/v1/push -LogHost THINKPAD
```

Alloy's own log is `~\alloy\logs\alloy.log`, and its page is
`http://127.0.0.1:12345` on that PC.

Each file needs `LOKI_URL` (for the others, `http://192.168.1.37:3100/loki/api/v1/push`)
and `LOG_HOST`. `alloy validate` checks the syntax, not that the run works.

## Catch-up when INTELi7 is off

Alloy keeps its read position in each file, and `loki.write` keeps the lines
Loki has not taken in a write-ahead log on disk (`wal`). When Loki is back, they
are sent with the time in the line. Loki accepts them for up to 30 days.

Tested on INTELi7 on 2026-12-03: with Loki stopped, a line was written to
`adapter.log`. After Loki started again the line arrived with its own time.
That was Alloy and Loki on one PC. A remote machine has not been tried. The
`wal` is an experimental Alloy feature, which is why `compose.yaml` runs Alloy
with `--stability.level=experimental`; the other machines need the same flag.
