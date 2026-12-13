# TapePi: Raspberry Pi 3B+ SD bootstrap

This procedure adapts an existing NixOS AArch64 SD image using Ubuntu on WSL2.
It adds a public key for initial root SSH access; the booted host still needs
its own repository-managed configuration. Never put a private key in an image.
The tested source image is `nixos-image-sd-card-26.05.14561.b349185bb79c-aarch64-linux.img`.
Its SSH service permits root public-key access and NetworkManager uses DHCP.
Other images may have different defaults. TapePi booted and accepted root SSH over Ethernet with DHCP; the repository configuration has not yet been applied.

On Windows, generate a key if needed:

```powershell
.\scripts\new-ssh-key.ps1 -HostName tapepi
```

In Ubuntu WSL, copy the image without overwriting an existing copy:

```bash
cd /mnt/d/SD-images/nixos
test ! -e nixos-26.05-tapepi.img && \
  cp --reflink=auto nixos-image-sd-card-26.05.14561.b349185bb79c-aarch64-linux.img nixos-26.05-tapepi.img
fdisk -l nixos-26.05-tapepi.img
LOOP=$(sudo losetup --find --show --partscan "$PWD/nixos-26.05-tapepi.img")
echo "$LOOP"
lsblk "$LOOP"
```

Confirm partition 2 is the large Linux filesystem before mounting it. Replace
the public key path if the Windows user or key name differs. These commands
replace the copy's root authorized keys; do not use them on an image whose
existing keys must be preserved.

```bash
sudo mkdir -p /mnt/tapepi-image
sudo mount "${LOOP}p2" /mnt/tapepi-image
sudo install -d -m 700 /mnt/tapepi-image/root/.ssh
sudo install -m 600 /mnt/c/Users/Ra/.ssh/id_ed25519_tapepi.pub /mnt/tapepi-image/root/.ssh/authorized_keys
sudo ls -la /mnt/tapepi-image/root/.ssh
sync
sudo umount /mnt/tapepi-image
sudo losetup --detach "$LOOP"
```

In Rufus select the prepared `.img` and the correct SD card. Writing erases
the card. Select DD image mode if prompted. Eject after writing and connect
Ethernet before boot. The initial hostname is not yet `tapepi`; set it in the
host configuration after first SSH access.

The image edit only provides initial root access. The first repository-managed
configuration is `hosts/tapepi/configuration.nix`, which imports
`hosts/tapepi/first-boot.nix` for hostname, user and SSH access. The shared
module enables NetworkManager and SSH. Apply the committed configuration only
after reviewing it; validate the new user login before removing root access.
