# Local names under ra.mad, served by dnsmasq, and the floating address
# 192.168.1.10 that moves between this machine (backup) and naked (primary).
# keepalived drops the address when dnsmasq stops answering, so the other
# machine takes over.
#
# The records are modules/ra.mad.hosts, a copy of
# homelab-ansible/roles/dns/files/ra.mad.hosts. naked serves the same file.
# Keep the two identical (scripts/check-dns-records.ps1): if they differ, a
# name that is missing on one server is a final "does not exist" answer.
{ pkgs, lib, ... }:
let
  # DHCP from this machine, next to naked's. Turn on only together with
  # switching off the router's default pool.
  dhcp = true;
  domain = "ra.mad";
  vip = "192.168.1.10";
  own = "192.168.1.81";
  interface = "end0";

  # Succeeds only if the local resolver answers for the floating address's name.
  checkDns = pkgs.writeShellScript "check-dns" ''
    ${pkgs.dig}/bin/dig +short +time=1 +tries=1 @127.0.0.1 dns.${domain} A \
      | ${pkgs.gnugrep}/bin/grep -qx ${vip}
  '';
in
{
  services.dnsmasq = {
    enable = true;
    # Do not make this machine's own lookups go through dnsmasq.
    resolveLocalQueries = false;
    settings = {
      # By address, not interface: the floating address may not be on this
      # machine yet (ip_nonlocal_bind below), and dnsmasq must answer on it the
      # moment it arrives.
      listen-address = [ "127.0.0.1" own vip ];
      bind-interfaces = true;
      no-resolv = true;
      no-hosts = true;
      # The operator's resolvers, as handed out by the router.
      server = [ "80.58.61.250" "80.58.61.254" ];
      domain = domain;
      local = "/${domain}/";
      addn-hosts = "${./ra.mad.hosts}";
      # The cluster's name and everything under it goes to the API's floating
      # address. homelab-ansible's dns_wildcards has the same entry.
      address = "/clusterfuck.ra.mad/192.168.1.11";
      local-ttl = 60;
      neg-ttl = 60;
      cache-size = 1000;
    } // lib.optionalAttrs dhcp {
      # Dynamic leases. naked has its own, separate range.
      dhcp-range = "192.168.1.160,192.168.1.199,255.255.255.0,24h";
      dhcp-option = [ "option:router,192.168.1.1" "option:dns-server,${vip}" ];
      # MAC addresses stay out of this public repository. The file is copied
      # here from the private homelab-ansible repository.
      dhcp-hostsfile = "/var/lib/dnsmasq/reservations";
      # Let naked answer first.
      dhcp-reply-delay = 2;
    };
  };

  boot.kernel.sysctl."net.ipv4.ip_nonlocal_bind" = 1;

  # keepalived runs the health check as this user and ignores the check if it
  # does not exist, which would let a machine with a dead dnsmasq keep the
  # floating address.
  users.users.keepalived_script = {
    isSystemUser = true;
    group = "keepalived_script";
  };
  users.groups.keepalived_script = { };

  services.keepalived = {
    enable = true;
    vrrpScripts.check_dns = {
      script = "${checkDns}";
      interval = 2;
      fall = 2;
      rise = 2;
    };
    vrrpInstances.DNS = {
      state = "BACKUP";
      inherit interface;
      virtualRouterId = 53;
      priority = 100;
      virtualIps = [ { addr = "${vip}/24"; } ];
      trackScripts = [ "check_dns" ];
    };
  };

  networking.firewall = {
    allowedTCPPorts = [ 53 ];
    allowedUDPPorts = [ 53 ] ++ lib.optional dhcp 67;
    # VRRP (protocol 112) between the two machines.
    extraCommands = ''
      iptables -A nixos-fw -p 112 -j nixos-fw-accept
    '';
  };
}
