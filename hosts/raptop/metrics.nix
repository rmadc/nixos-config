# Host and systemd metrics for Prometheus on INTELi7 (homelab-compose, inteli7/prometheus).
# The metrics page has no authentication, so only INTELi7 and the
# two cluster nodes may reach it.
{ ... }:
{
  services.prometheus.exporters.node = {
    enable = true;
    port = 9100;
    enabledCollectors = [ "systemd" ];
  };

  networking.firewall.extraCommands = ''
    iptables -A nixos-fw -p tcp -s 192.168.1.37,192.168.1.48,192.168.1.52 --dport 9100 -j nixos-fw-accept
  '';
}
