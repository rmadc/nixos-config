{ ... }:

let
  windowsKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK+xizOS98LAB6P4b12hX/5uIF+B+HPtP6U3+Jsf2lUt windows-to-tapepi";
in
{
  networking.hostName = "tapepi";
  users.users.ra = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
    openssh.authorizedKeys.keys = [ windowsKey ];
  };
  users.users.root.openssh.authorizedKeys.keys = [ windowsKey ];
  services.openssh.settings.PermitRootLogin = "prohibit-password";
  security.sudo.extraRules = [{
    users = [ "ra" ];
    commands = [{ command = "ALL"; options = [ "NOPASSWD" ]; }];
  }];
}
