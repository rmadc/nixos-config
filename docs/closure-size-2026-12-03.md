# Closure size of raptop and octopi, 2026-12-03

Measured read-only on both hosts with `nix path-info -rs /run/current-system`.
Nothing was installed or changed. The sizes are the unpacked size of each store
path in the running system.

| | raptop | octopi |
|---|---|---|
| System closure | 3,119 MB | 3,035 MB |
| Disk | 6.2 GB used of 31 GB (21%) | 20 GB used of 29 GB (74%), 7.2 GB free |
| Dead store paths (garbage) | 4,421 | 254 |
| Automatic garbage collection | none | none |

## Largest paths

| MB | Path | raptop | octopi |
|---:|---|:-:|:-:|
| 825 | `linux-firmware` | yes | yes |
| 398 | `grafana-alloy` | yes | no |
| 197 | `source` (the nixpkgs flake source) | yes | yes |
| 188 | `linux` (kernel) | no | yes |
| 144 / 126 | `linux-modules` | 144 | 126 |
| 128 / 132 | `python3` | 128 | 132 |
| 104 + 90 + 81 | `moby`, `containerd`, `docker-buildx` | no | 275 |
| 67 / 68 | `libqmi` | yes | yes |

## What stands out

- **`linux-firmware` is 26% of both systems.** It holds firmware for every
  device Linux knows. Most of it is probably unused on these two machines. Trimming it
  would be the largest saving, perhaps 700 MB each. It has not been tried: it needs
  a build, and a switch on a machine whose Wi-Fi or GPU firmware could vanish.
- **`grafana-alloy` is 398 MB** on raptop. It is the nixpkgs build of Alloy 1.16.0,
  which includes its web UI. This is the price of the log shipper there.
- **`source` (197 MB) looks like a copy of nixpkgs** that the flake build keeps
  in the system, probably for `nix` commands. I did not check why it is there.
- **`libqmi` (about 68 MB)** is a mobile modem library. It is probably pulled in
  by NetworkManager and ModemManager. I did not check what requires it
  (`nix why-depends` would show), nor whether either host has a modem.
- **No garbage collection runs.** raptop has 4,421 dead paths waiting. octopi,
  where the SD card is at 74%, has 254 and needs the room most. A weekly
  `nix.gc` with `--delete-older-than 14d` would keep both in check.

## Not yet done

None of the savings above are applied. Each is a change to a host
configuration, so it needs a build, a look at the result, and a switch that
you approve.
