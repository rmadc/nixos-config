# Alloy on octopi

Sends the Docker logs of the `nexus-audio` Compose project (HOME) to Loki on
INTELi7, label `host=octopi`, `role` = the Compose service name. It reuses
`../observability/alloy/docker-octopi.alloy`, so the compose file must stay one
folder beside `observability/`.

```
docker compose up -d
```

- Alloy keeps unsent lines on disk in the volume `alloy-octopi-data`, and
  sends them when INTELi7 is back.
- The container is limited to 256 MB. The Docker socket is mounted read-only.
- Its own page is `http://127.0.0.1:12345` on octopi.
- Loki must be reachable at `http://192.168.1.37:3100`. Change `LOKI_URL` if
  INTELi7 gets another address.
