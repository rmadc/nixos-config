# Observability lab: logs

Loki stores logs, Grafana shows them, and Alloy reads the Nexus Audio log files
on INTELi7 and sends them to Loki. It runs in Docker Desktop on INTELi7, like the
[Prometheus lab](../prometheus/README.md). Nexus Audio writes the logs; this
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
- Only the INTELi7 files are collected so far. THINKPAD, RAPTOP and octopi need
  Alloy on those machines, pointing at `http://192.168.1.37:3100`.
- Nothing watches Loki or Grafana. If they are down, nothing sends an alert.
