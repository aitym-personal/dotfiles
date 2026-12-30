{
  pkgs,
  lib,
  config,
  ...
}:
let
  settings = {
    AnalyticsEnabled = false;
    AutoStart = true;
    DesktopTerminalEnabled = true;
    EnableDefaultDockerSocket = true;
    NotificationsShowGeneral = false;
    NotificationsShowPromotional = false;
    NotificationsShowAnnouncement = false;
    NotificationsShowSurvey = false;
  };
  settingsFile = "${config.home.homeDirectory}/Library/Group Containers/group.com.docker/settings-store.json";
  declared = pkgs.writeText "docker-desktop-settings.json" (builtins.toJSON settings);
in
{
  home.activation.dockerDesktopSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    file=${lib.escapeShellArg settingsFile}
    run mkdir -p "$(dirname "$file")"
    if [ -z "''${DRY_RUN:-}" ]; then
      current='{}'
      if [ -s "$file" ]; then
        current="$(cat "$file")"
      fi
      printf '%s' "$current" | ${lib.getExe pkgs.jq} --slurpfile declared ${declared} '. + $declared[0]' > "$file.tmp"
      mv "$file.tmp" "$file"
    fi
  '';
}
