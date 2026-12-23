# Metrics for Prometheus and logs for Loki, both on INTELi7, the same way as
# raptop: Prometheus pulls node_exporter, Alloy pushes the journal.
{ ... }:
{
  imports = [ ../../modules/nixos-metrics.nix ];

  services.prometheus.exporters.node = {
    enable = true;
    port = 9100;
    enabledCollectors = [ "systemd" ];
  };

  # The metrics page has no authentication, so only INTELi7 and
  # the two cluster nodes may reach it.
  networking.firewall.extraCommands = ''
    iptables -A nixos-fw -p tcp -s 192.168.1.37,192.168.1.48,192.168.1.52 --dport 9100 -j nixos-fw-accept
  '';

  services.alloy = {
    enable = true;
    extraFlags = [
      # The disk buffer in loki.write is still an experimental Alloy feature.
      "--stability.level=experimental"
      "--disable-reporting"
      "--server.http.listen-addr=127.0.0.1:12345"
    ];
  };

  environment.etc."alloy/journal.alloy".source = ../../containers/observability/alloy/journal-pitufa.alloy;
}
