# TapePi: Raspberry Pi 3B+ SD bootstrap

This procedure adapts an existing NixOS AArch64 SD image from a Linux distribution on WSL2.
It adds a public key for initial root SSH access; the booted host still needs
its own repository-managed configuration. Never put a private key in an image.
The tested source image is `nixos-image-sd-card-26.05.14561.b349185bb79c-aarch64-linux.img`.
Its SSH service permits root public-key access and NetworkManager uses DHCP.
Other images may have different defaults. TapePi booted and accepted root SSH over Ethernet with DHCP, and its repository configuration was subsequently applied.

On Windows, generate a key if needed:

```powershell
.\scripts\new-ssh-key.ps1 -HostName tapepi
```

In that WSL distribution, copy the image without overwriting an existing copy:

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

## Connect Wi-Fi

NetworkManager manages Wi-Fi. On TapePi, list networks and connect, replacing the SSID with the actual network name:

```bash
nmcli device wifi list
nmcli --ask device wifi connect "YOUR_SSID" ifname wlan0
ip -4 -br addr show wlan0
```

Enter the Wi-Fi password at the prompt. NetworkManager stores the connection profile locally on the Pi, outside this repository. Do not commit the password. TapePi uses DHCP; the router reservation assigns Wi-Fi `192.168.1.45` and Ethernet `192.168.1.44`.

If the reservation is changed, reconnect Wi-Fi to request a new lease:

```bash
nmcli device disconnect wlan0
nmcli device connect wlan0
ip -4 -br addr show wlan0
```

Disconnecting Wi-Fi interrupts a session using that interface. With Ethernet and Wi-Fi connected to the same subnet, the lower-metric Ethernet route was preferred and the Wi-Fi address was unreachable from Windows. Disconnecting Ethernet allowed access to `192.168.1.45` over Wi-Fi.

## Unused hardware and filesystems

TapePi does not use a cellular modem, ZFS, onboard Bluetooth, or cameras. Its host configuration disables ModemManager and ZFS support, disables the Pi 3B+ Bluetooth device in its device tree, and prevents the legacy Pi camera and USB webcam modules from loading. These settings require a reboot to take effect. Wi-Fi uses a separate device; the shared HDMI, composite-video, and analogue-audio drivers are left enabled.
