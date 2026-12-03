# Sends raptop's Nexus logs to Loki on INTELi7 (containers/observability).
# Alloy reads the adapter's journal and the renderer files, and keeps what Loki
# has not taken on disk until INTELi7 is back.
{ lib, ... }:
{
  services.alloy = {
    enable = true;
    extraFlags = [
      # The disk buffer in loki.write is still an experimental Alloy feature.
      "--stability.level=experimental"
      "--disable-reporting"
      "--server.http.listen-addr=127.0.0.1:12345"
    ];
  };

  # Every .alloy file in /etc/alloy is loaded.
  environment.etc."alloy/nexus-files.alloy".source = ../../containers/observability/alloy/nexus-files.alloy;
  environment.etc."alloy/journal-raptop.alloy".source = ../../containers/observability/alloy/journal-raptop.alloy;

  systemd.services.alloy = {
    environment = {
      LOKI_URL = "http://192.168.1.37:3100/loki/api/v1/push";
      LOG_HOST = "RAPTOP";
      NEXUS_LOGS_DIR = "/home/ra/nexus-client/logs";
    };
    # The logs are in the home folder of ra, which only ra can read.
    serviceConfig = {
      DynamicUser = lib.mkForce false;
      User = "ra";
    };
  };
}
