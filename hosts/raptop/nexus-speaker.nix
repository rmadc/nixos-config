# Makes raptop a Nexus Audio speaker. The client's files are installed separately
# by scripts/deploy-client-linux.ps1 in the nexus-audio repository.
{ pkgs, ... }:
{
  systemd.services.nexus-adapter = {
    description = "Nexus Audio speaker adapter";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" "sound.target" ];
    # Nothing to start until the first deploy has installed the client.
    unitConfig.ConditionPathExists = "/home/ra/nexus-client/start-nexus-adapter.sh";
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      User = "ra";
      # The sound card, without adding the user to the group everywhere.
      SupplementaryGroups = [ "audio" ];
      # The renderer asks for real-time priority for its audio thread.
      LimitRTPRIO = 20;
      ExecStart = "/bin/sh /home/ra/nexus-client/start-nexus-adapter.sh";
      Restart = "always";
      RestartSec = 2;
    };
  };

  # HOME reaches the adapter here.
  networking.firewall.allowedTCPPorts = [ 32129 ];

  # A speaker must stay awake, also with the lid closed.
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
    IdleAction = "ignore";
  };
  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  # Wi-Fi power saving is a likely cause of the delay spikes seen on raptop.
  networking.networkmanager.wifi.powersave = false;

  # Keeps the mixer levels across reboots. alsa-utils is for setting them.
  hardware.alsa.enablePersistence = true;
  environment.systemPackages = [ pkgs.alsa-utils ];
}
