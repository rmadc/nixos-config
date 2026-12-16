# Gateway

One door for the lab sites on INTELi7: Caddy serves them over HTTPS, and
Authelia asks for a login first. Open `https://<name>.192-168-1-37.nip.io`:

| Name | Goes to |
|---|---|
| `auth` | The login page (Authelia) |
| `home` | Homepage, on INTELi7 |
| `grafana` | Grafana, on INTELi7 |
| `prometheus` | Prometheus, on INTELi7 |
| `jenkins` | Jenkins, on INTELi7 |
| `wazuh` | Wazuh dashboard, on INTELi7 (`:5601`) |
| `nexus` | HOME, on octopi (`:32127`) |
| `portainer` | Portainer, on octopi (`:9443`) |
| `dockgraph` | Dockgraph, on octopi (`:7800`) |
| `octopi` | The web page on octopi `:80` |

`nip.io` is a public DNS service that turns `anything.192-168-1-37.nip.io` into
`192.168.1.37`, so every device on the LAN finds the gateway without its own DNS.
It needs the PC to keep the address `192.168.1.37`, and a router that allows
public names to answer with private addresses.

## Set up

```powershell
Copy-Item .env.example .env
```

Fill the three secrets in `.env` (the command is in the file) and make
`secrets/users_database.yml` from `secrets/users_database.example.yml`. Neither
is in Git. Then:

```powershell
docker compose up -d
```

Users and password hashes live in `secrets/users_database.yml`. To add a user or
change a password, make a new argon2 hash (the command is in the example file)
and restart `authelia`. Failed logins are limited to 5 in 5 minutes, then banned
for 15.

## Trust the certificate

Caddy signs the certificates with its own authority, because a public authority
cannot issue them for private addresses. Until a device trusts the root
certificate, its browser warns. The public certificate is in this folder as
`caddy-root.crt` (SHA-256 5F:64:81:EB:85:07:00:3A:7D:2A:4C:9D:67:59:76:90:83:2F:00:5C:3C:48:6C:29:4A:53:5E:51:12:D7:95:54,
valid until 2036). The private key never leaves the volume. If the volume is
lost, Caddy makes a new authority: export it again with
`docker cp gateway-caddy-1:/data/caddy/pki/authorities/local/root.crt containers/gateway/caddy-root.crt`,
commit it and trust it on every device.

On Windows, as administrator: `certutil -addstore -f Root caddy-root.crt`. On a phone,
install the file as a CA certificate. The root is made for this Caddy and lives in
the `caddy-data` volume, so keep it with the backups.

## Other devices on the LAN

Windows blocks the ports until a rule allows them. As administrator:

```powershell
New-NetFirewallRule -DisplayName 'Nexus gateway' -Direction Inbound -Action Allow -Protocol TCP -LocalPort 80,443 -RemoteAddress LocalSubnet
```

## What it protects, and what it does not

- Grafana (`:3000`) and Homepage (`:3001`) are bound to `127.0.0.1`, so the
  gateway cannot be bypassed on INTELi7. Prometheus and Jenkins already were.
  Loki (`:3100`) stays open, because Alloy on each machine pushes to it.
- On octopi the original ports stay open, because HOME must be reachable by the
  phone and the speakers. The gateway gives them a login and TLS, but anyone on
  the LAN can still open `http://192.168.1.81:32127` directly. Closing those
  would need a NixOS firewall change on octopi.
- One factor (a password) only. Authelia also supports TOTP.
- Grafana, Jenkins, OctoPrint and Portainer keep their own logins behind this
  one.
