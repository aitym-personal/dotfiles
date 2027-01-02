{ pkgs, ... }:
let
  dockerBin = "/Applications/Docker.app/Contents/Resources/bin";
  start = pkgs.writeShellScript "dbgate-start" ''
    export PATH=${dockerBin}:/usr/bin:/bin
    tries=0
    until docker info >/dev/null 2>&1; do
      tries=$((tries + 1))
      if [ "$tries" -ge 300 ]; then
        echo "error: Docker did not start in 10 minutes" >&2
        exit 1
      fi
      sleep 2
    done
    if docker container inspect dbgate >/dev/null 2>&1; then
      docker start dbgate
    else
      docker run -d --name dbgate --restart unless-stopped \
        -p 127.0.0.1:3000:3000 -v dbgate-data:/root/.dbgate dbgate/dbgate
    fi
  '';
in
{
  launchd.user.agents.dbgate.serviceConfig = {
    ProgramArguments = [ "${start}" ];
    RunAtLoad = true;
  };
}
