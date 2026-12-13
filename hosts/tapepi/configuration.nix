{ modulesPath, ... }:

{
  imports = [
    (modulesPath + "/installer/sd-card/sd-image-aarch64.nix")
    ../../modules/common.nix
    ./first-boot.nix
    ./nexus-speaker.nix
  ];

  system.stateVersion = "26.05";
}
