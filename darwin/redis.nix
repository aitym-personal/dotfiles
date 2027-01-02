{
  pkgs,
  lib,
  identity,
  ...
}:
let
  redis = pkgs.redis;
  dataDir = "${identity.home}/.local/share/redis";
  logFile = "${identity.home}/Library/Logs/redis.log";

  accounts = [
    {
      name = "redis_root_user";
      password = "redis_root_password";
      rules = "~* &* +@all";
    }
    {
      name = "redis_app_user";
      password = "redis_app_password";
      rules = "~* &* +@all -@admin -@dangerous +info";
    }
  ];

  users = lib.concatMapStringsSep "\n" (
    a: "user ${a.name} on #${builtins.hashString "sha256" a.password} ${a.rules}"
  ) accounts;

  config = pkgs.writeText "redis.conf" ''
    port 6379
    bind 127.0.0.1
    dir ${dataDir}
    logfile ${logFile}
    user default off
    ${users}
  '';

  start = pkgs.writeShellScript "redis-start" ''
    mkdir -p ${lib.escapeShellArg dataDir}
    exec ${redis}/bin/redis-server ${config}
  '';
in
{
  environment.systemPackages = [ redis ];

  launchd.daemons.redis.serviceConfig = {
    ProgramArguments = [ "${start}" ];
    UserName = identity.username;
    RunAtLoad = true;
    KeepAlive = true;
  };
}
