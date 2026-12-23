# Homepage

One start page for the Nexus lab, on INTELi7. Open `http://localhost:3001` on
this PC, or `https://home.192-168-1-37.nip.io` from anywhere on the LAN through
the gateway (`containers/gateway`), which asks for a login. Port 3001 is bound
to `127.0.0.1`, so the gateway cannot be bypassed. Everything it shows is in the
YAML files of `config/`, so changes go through Git like the rest.

```
docker compose up -d
```

| File | Contents |
|---|---|
| `compose.yaml` | Homepage v2.9.1, port 3001, Docker socket mounted read-only |
| `config/settings.yaml` | Title, dark theme, layout of the four groups |
| `config/widgets.yaml` | Top bar: UTC and Madrid clocks, resources of the Docker VM, search |
| `config/services.yaml` | The cards |
| `config/bookmarks.yaml` | Links to the repositories and docs |
| `config/custom.css` | Background and card hover effect |

## What the cards read

- **Machine cards** (octopi, RAPTOP, THINKPAD, INTEL): CPU, memory, disk and
  uptime from Prometheus (`inteli7/prometheus` in `homelab-compose`), plus a ping. INTEL shows
  dashes until `windows_exporter` is installed on it.
- **Log cards**: lines in the last hour, error lines and the song start SLI
  from Loki, with links to the Grafana dashboards.
- **HOME cards**: state, volume, connected phones, group health, sync reference
  and per-speaker volume from HOME's `/api/state` on octopi. The pairing code in
  that response is not mapped to any widget, so it is never shown.
- **Song store card**: a status dot from the store's `/health` on octopi and the
  number of songs it cached in 30 days, counted from its log lines in Loki.
- **Code cards**: open pull requests and issues and the last push of the two
  repositories, from the public GitHub API without a token (60 requests an hour,
  refreshed every 5 minutes).
- **Service cards**: a status dot from a site monitor or ping.
  Prometheus, Loki and Grafana are reached through `host.docker.internal`,
  because they run as other Compose projects on this PC.
- **Jenkins and Docker cards**: container state from the Docker socket.

Homepage only shows status. It cannot start or stop anything.
