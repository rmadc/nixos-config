# Publishes which NixOS generation a host runs, for Prometheus. node_exporter
# reads the file with its textfile collector. The file is written each time the
# system is activated: at boot and at every switch.
{ config, pkgs, ... }:
let
  dir = "/var/lib/node-exporter-textfiles";
in
{
  services.prometheus.exporters.node.extraFlags = [
    "--collector.textfile.directory=${dir}"
  ];

  system.activationScripts.nixosMetrics = {
    text = ''
      ${pkgs.coreutils}/bin/mkdir -p ${dir}
      link=$(${pkgs.coreutils}/bin/readlink /nix/var/nix/profiles/system || true)
      gen=$(echo "$link" | ${pkgs.gnused}/bin/sed -E 's/^system-([0-9]+)-link$/\1/')
      case "$gen" in ""|*[!0-9]*) gen=0 ;; esac
      built=$(${pkgs.coreutils}/bin/stat -c %Y /nix/var/nix/profiles/system 2>/dev/null || echo 0)
      tmp=${dir}/.nixos.prom.$$
      {
        echo '# HELP nixos_info The NixOS version of the running configuration.'
        echo '# TYPE nixos_info gauge'
        echo 'nixos_info{nixos_version="${config.system.nixos.version}"} 1'
        echo '# HELP nixos_generation_number Number of the system generation.'
        echo '# TYPE nixos_generation_number gauge'
        echo "nixos_generation_number $gen"
        echo '# HELP nixos_generation_built_timestamp_seconds When the generation was created.'
        echo '# TYPE nixos_generation_built_timestamp_seconds gauge'
        echo "nixos_generation_built_timestamp_seconds $built"
      } > "$tmp"
      ${pkgs.coreutils}/bin/mv "$tmp" ${dir}/nixos.prom
    '';
  };
}
