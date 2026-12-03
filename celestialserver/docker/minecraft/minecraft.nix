{ pkgs, ... }:
let
  backupDir = "/srv/backups/minecraft";
  keepBackups = 7;
in
{
  local.composeStacks.minecraft = {
    files."docker-compose.yml" = ./docker-compose.yml;
  };

  # Server data, owned by the container's UID/GID (juna:users)
  systemd.tmpfiles.rules = [
    "d /srv/minecraft 0750 1000 100 -"
    # Custom datapacks, re-copied on every rebuild/boot (a symlink into
    # /nix/store wouldn't resolve inside the container). Run `reload` in the
    # server console (or restart it) to apply changes.
    "d /srv/minecraft/world 0750 1000 100 -"
    "d /srv/minecraft/world/datapacks 0750 1000 100 -"
    "C+ /srv/minecraft/world/datapacks/no-passive-drops - - - - ${./datapacks/no-passive-drops}"
    "d ${backupDir} 0750 root root -"
  ];

  # Daily world backup, keeping the newest ${keepBackups}.
  # Restore: stop minecraft.service, replace /srv/minecraft/world with
  #   tar --zstd -xf <backup> -C /srv/minecraft
  # then start it again.
  systemd.services.minecraft-backup = {
    description = "Back up the Minecraft world";
    after = [ "minecraft.service" ];
    path = with pkgs; [
      docker
      gnutar
      zstd
      coreutils
      findutils
    ];
    serviceConfig = {
      Type = "oneshot";
      Nice = 10;
      IOSchedulingClass = "idle";
    };
    script = ''
      set -euo pipefail
      rcon() { docker exec minecraft rcon-cli "$@" || true; }

      # If the server is running, flush the world to disk and pause autosaving
      # so the files don't change while tar reads them.
      if [ "$(docker inspect -f '{{.State.Running}}' minecraft 2>/dev/null)" = true ]; then
        trap 'rcon save-on' EXIT
        rcon save-off
        rcon "save-all flush"
      fi

      name="world-$(date +%F_%H%M).tar.zst"
      tar --zstd -cf "${backupDir}/.$name.tmp" -C /srv/minecraft world
      mv "${backupDir}/.$name.tmp" "${backupDir}/$name"

      # Keep only the newest backups.
      ls -1t "${backupDir}"/world-*.tar.zst | tail -n +${toString (keepBackups + 1)} | xargs -r rm --
    '';
  };

  systemd.timers.minecraft-backup = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-* 04:00:00";
      Persistent = true; # catch up if the server was off at 04:00
    };
  };

  # Docker publishes the port itself; listed here so it's explicit.
  networking.firewall.allowedTCPPorts = [ 25565 ];
}
