# The Dockhand agent: it lets Dockhand on INTELi7 manage the Compose stacks of
# this machine. It is declared here because Dockhand cannot install its own agent.
#
# Its token is not in Git. Create the file once, as root, mode 600:
#   /var/lib/dockhand-agent/env   containing   TOKEN=<token from Dockhand>
{ ... }:
let
  # The same path inside the agent and on this machine. Docker resolves the file
  # mounts of a stack here, so a different path inside would mount empty folders.
  stacks = "/var/lib/dockhand-stacks";
in
{
  systemd.tmpfiles.rules = [ "d ${stacks} 0700 root root -" ];

  virtualisation.oci-containers.backend = "docker";
  virtualisation.oci-containers.containers.dockhand-agent = {
    image = "ghcr.io/finsys/hawser:0.2.54";
    environment = {
      DOCKHAND_SERVER_URL = "ws://192.168.1.37:3002/api/hawser/connect";
      AGENT_NAME = "octopi";
      LOG_LEVEL = "warn";
      STACKS_DIR = stacks;
    };
    environmentFiles = [ "/var/lib/dockhand-agent/env" ];
    volumes = [
      "/var/run/docker.sock:/var/run/docker.sock"
      "${stacks}:${stacks}"
    ];
  };
}
