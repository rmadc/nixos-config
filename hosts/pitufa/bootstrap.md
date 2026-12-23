# PITUFA: Raspberry Pi 4 (1 GB) bootstrap from a USB SSD

PITUFA boots from a USB SSD with no SD card. The Pi 4 bootloader must allow USB
boot; check the bootloader date with `vcgencmd bootloader_version` on a running
system. The SSD goes in a blue USB 3 port.

1. Make a copy of the generic 64-bit Arm SD image used for TapePi and add a new
   public key for root, as in `hosts/tapepi/sd-bootstrap.md`. The key is
   `~/.ssh/id_ed25519_pitufa` and the SSH profile is `pitufa` (`192.168.1.50`).
2. Write the copy to the SSD. Writing erases the SSD. Check the drive and its
   size before you start.
3. Boot with Ethernet connected and no SD card. The router hands out the
   address by DHCP.
4. From the repository, apply this configuration while root can still log in.
   The first apply creates `ra`, turns root login off and renames the host:

   ```bash
   nixos-rebuild switch --flake .#pitufa --target-host root@pitufa
   ```

5. Log in as `ra`, then remove the bootstrap key that the image kept in root's
   home, because the config only turns off root's SSH login:

   ```bash
   ssh ra@pitufa "sudo rm -f /root/.ssh/authorized_keys"
   ```

Later applies use `scripts/deploy.sh` on the host, or
`nixos-rebuild switch --flake .#pitufa --target-host ra@pitufa --use-remote-sudo`.
If the first boot logs `uas: abort handler`, the adapter needs UAS turned off.
The image's boot entry and `configuration.nix` both carry the quirk for the
adapter used here (`152d:1561`); another adapter has another ID.
Not tested yet: the first boot from the SSD and the first apply.
