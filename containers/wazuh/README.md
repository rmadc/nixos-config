# Wazuh

A single-node Wazuh (SIEM) lab on INTELi7 with Docker Desktop: manager, indexer
and dashboard. The compose file and configs are the official ones from
`wazuh-docker`; this folder holds only the local changes.

## Set up

```powershell
git clone https://github.com/wazuh/wazuh-docker.git -b v4.14.11 C:\Users\Ra\Code\wazuh-docker
```

```powershell
docker compose -f C:\Users\Ra\Code\wazuh-docker\single-node\generate-indexer-certs.yml run --rm generator
```

```powershell
pwsh set-passwords.ps1
```

`set-passwords.ps1` makes random passwords in `.env`, writes their hashes to
`secrets/`, starts the stack and loads the users. Git ignores both. It records
the deployed commits and file hashes in `secrets/deployed.txt`.

## Start it again

Run this from this folder:

```powershell
docker compose --env-file .env -f C:\Users\Ra\Code\wazuh-docker\single-node\docker-compose.yml -f compose.override.yaml up -d
```

## Open it

`https://wazuh.192-168-1-37.nip.io` through the gateway, or
`https://127.0.0.1:5601` on INTELi7. Log in as `admin` with
`WAZUH_ADMIN_PASSWORD` from `.env`.

If the browser shows error 500 after a password change, delete the cookies of
that address.

## Limits

- Every port is bound to `127.0.0.1`, so only agents on INTELi7 can connect.
- Caddy does not check the dashboard's certificate.
