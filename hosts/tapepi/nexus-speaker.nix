# The client files are installed separately by the Nexus Audio deployment script.
{ pkgs, ... }:
{
  systemd.services.nexus-adapter = {
    description = "Nexus Audio speaker adapter";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" "sound.target" ];
    unitConfig.ConditionPathExists = "/home/ra/nexus-client/start-nexus-adapter.sh";
    unitConfig.StartLimitIntervalSec = 0;
    environment.NEXUS_ALSA_DEVICE = "plughw:CARD=Headphones,DEV=0";
    serviceConfig = {
      User = "ra";
      SupplementaryGroups = [ "audio" ];
      LimitRTPRIO = 20;
      ExecStart = "/bin/sh /home/ra/nexus-client/start-nexus-adapter.sh";
      Restart = "always";
      RestartSec = 2;
    };
  };
  networking.firewall.allowedTCPPorts = [ 32129 ];
  hardware.alsa.enablePersistence = true;
  environment.systemPackages = [ pkgs.alsa-utils ];
}
