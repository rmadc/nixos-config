# PITUFA: Raspberry Pi 4 (1 GB) booting from a USB SSD. See bootstrap.md.
{ lib, modulesPath, ... }:

let
  windowsKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEbG3zAXbUH68urAWi3pe6pRjp9ln0y29xr9wBOb6sox windows-to-pitufa";
  # Semaphore, through homelab-ansible, switches this host with it.
  ansibleKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICOs7E9iVByjaMZVU0m6m8ZU4nqJJkD2MR8PM9zera8b ansible-nodes";
in
{
  imports = [
    (modulesPath + "/installer/sd-card/sd-image-aarch64.nix")
    ../../modules/common.nix
    ./monitoring.nix
  ];

  networking.hostName = "pitufa";

  users.users.ra = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
    openssh.authorizedKeys.keys = [ windowsKey ansibleKey ];
  };

  security.sudo.extraRules = [{
    users = [ "ra" ];
    commands = [{ command = "ALL"; options = [ "NOPASSWD" ]; }];
  }];

  # Root logs in only with the key baked into the first image, and only until
  # this configuration is applied. After that, log in as ra.
  services.openssh.settings.PermitRootLogin = "no";

  # The USB-to-SATA adapter (JMicron, 152d:1561) stalls in UAS mode with
  # "uas: abort handler". The quirk makes the kernel use plain usb-storage for
  # that one device. Keep it here: every apply regenerates the boot entries.
  boot.kernelParams = [ "usb-storage.quirks=152d:1561:u" ];

  # No cellular modem, no ZFS.
  networking.modemmanager.enable = false;
  boot.supportedFilesystems.zfs = lib.mkForce false;

  system.stateVersion = "26.05";
}
