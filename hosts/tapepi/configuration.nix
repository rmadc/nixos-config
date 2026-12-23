{ lib, modulesPath, ... }:

{
  imports = [
    (modulesPath + "/installer/sd-card/sd-image-aarch64.nix")
    ../../modules/common.nix
    ./first-boot.nix
    ./nexus-speaker.nix
  ];

  # This SD-card host does not use ZFS or a camera. Keep the shared video and
  # audio drivers: they also provide the HDMI and analogue outputs.
  networking.modemmanager.enable = false;
  boot.supportedFilesystems.zfs = lib.mkForce false;
  boot.blacklistedKernelModules = [ "bcm2835_v4l2" "uvcvideo" ];

  # Disable only the onboard Bluetooth node; Wi-Fi uses a separate device.
  hardware.deviceTree.overlays = [{
    name = "tapepi-disable-bluetooth";
    filter = "bcm2837-rpi-3-b-plus.dtb";
    dtsText = ''
      /dts-v1/;
      /plugin/;
      / {
        compatible = "raspberrypi,3-model-b-plus";
        fragment@0 {
          target-path = "/soc/serial@7e201000/bluetooth";
          __overlay__ { status = "disabled"; };
        };
      };
    '';
  }];
  system.stateVersion = "26.05";
}
