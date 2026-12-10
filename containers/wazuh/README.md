# Wazuh

A single-node Wazuh (SIEM) lab on INTELi7 with Docker Desktop: manager, indexer
and dashboard. The compose file and configs come from `single-node/` of
[wazuh-docker](https://github.com/wazuh/wazuh-docker), tag v4.14.11 (commit
`5eb6bcd0`), under GPLv2. The head of `compose.yaml` lists the local changes.

## Set up

Run these from this folder:

```powershell
docker compose -f generate-indexer-certs.yml run --rm generator
```

```powershell
pwsh set-passwords.ps1
```

`set-passwords.ps1` makes random passwords in `.env`, writes their hashes to
`secrets/`, starts the stack and loads the users. It records the deployed commit
and file hashes in `secrets/deployed.txt`. Git ignores `.env`, `secrets/` and
the certificates.

## Start it again

```powershell
docker compose up -d
```

## Upgrade

Compare `single-node/` of the new release with this folder, copy over what
changed and keep the local changes.

## Open it

`https://wazuh.192-168-1-37.nip.io` through the gateway, or
`https://127.0.0.1:5601` on INTELi7. Log in as `admin` with
`WAZUH_ADMIN_PASSWORD` from `.env`.

If the browser shows error 500 after a password change, delete the cookies of
that address.

## Limits

- Every port is bound to `127.0.0.1`, so only agents on INTELi7 can connect.
- Caddy does not check the dashboard's certificate.
