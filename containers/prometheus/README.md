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

## Concepts

- **Scrape:** Prometheus reads a target's `/metrics` page on a schedule, here
  every 15 seconds.
- **Target:** an address that Prometheus scrapes. `prometheus.yml` lists them.
- **Label:** a `name="value"` pair that separates results of the same metric.
  `{handler="/metrics"}` in a query keeps only the matching results.
- **`up`:** 1 if the last scrape of a target worked, 0 if it failed.
