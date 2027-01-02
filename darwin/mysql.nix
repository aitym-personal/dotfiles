{
  pkgs,
  lib,
  identity,
  ...
}:
let
  mysql = pkgs.mysql84;
  dataDir = "${identity.home}/.local/share/mysql";
  socket = "${dataDir}/mysql.sock";
  logFile = "${identity.home}/Library/Logs/mysql.log";
  marker = "${dataDir}/.setup-sha256";

  config = pkgs.writeText "my.cnf" ''
    [mysqld]
    basedir=${mysql}
    datadir=${dataDir}
    socket=${socket}
    log-error=${logFile}
    port=3306
    bind-address=0.0.0.0
    mysqlx=OFF
    skip-name-resolve
  '';

  start = pkgs.writeShellScript "mysql-start" ''
    mkdir -p ${lib.escapeShellArg dataDir}
    if [ ! -d ${lib.escapeShellArg "${dataDir}/mysql"} ]; then
      ${mysql}/bin/mysqld --defaults-file=${config} --initialize-insecure
    fi
    exec ${mysql}/bin/mysqld --defaults-file=${config}
  '';

  dml = [
    "SELECT"
    "INSERT"
    "UPDATE"
    "DELETE"
    "EXECUTE"
  ];
  ddl = [
    "CREATE"
    "DROP"
    "ALTER"
    "INDEX"
    "REFERENCES"
    "CREATE VIEW"
    "SHOW VIEW"
    "TRIGGER"
    "CREATE ROUTINE"
    "ALTER ROUTINE"
    "CREATE TEMPORARY TABLES"
  ];

  schemas = [
    "mafia_api"
    "mafia_admin"
  ];
  accounts = [
    {
      name = "mafia_app_user";
      schema = "mafia_api";
      privileges = dml;
    }
    {
      name = "mafia_app_migrator";
      schema = "mafia_api";
      privileges = dml ++ ddl;
    }
    {
      name = "mafia_admin_user";
      schema = "mafia_admin";
      privileges = dml;
    }
    {
      name = "mafia_admin_migrator";
      schema = "mafia_admin";
      privileges = dml ++ ddl;
    }
  ];

  rootPassword = "password";

  passwordFile = name: "${identity.personalDir}/mysql_${name}_password";

  setup = pkgs.writeShellScript "mysql-setup" ''
    set -eu
    client() { ${mysql}/bin/mysql --user=root --socket=${lib.escapeShellArg socket} "$@"; }

    password() {
      file="$1"
      if [ ! -s "$file" ]; then
        (umask 077; ${pkgs.openssl}/bin/openssl rand -hex 24 > "$file")
        chown ${identity.username} "$file"
      fi
      value="$(tr -d '\n' < "$file")"
      case "$value" in
        "" | *[!A-Za-z0-9]*)
          echo "error: $file must contain only letters and digits" >&2
          exit 1
          ;;
      esac
      printf '%s' "$value"
    }

    tries=0
    until ${mysql}/bin/mysqladmin --user=root --socket=${lib.escapeShellArg socket} --connect-timeout=2 ping >/dev/null 2>&1; do
      tries=$((tries + 1))
      if [ "$tries" -ge 60 ]; then
        echo "error: MySQL did not start in 60 seconds, see ${logFile}" >&2
        exit 1
      fi
      sleep 1
    done

    sql=""
    add() { sql="$sql$1"$'\n'; }

    root_password=${lib.escapeShellArg rootPassword}
    add "ALTER USER 'root'@'localhost' IDENTIFIED BY '$root_password';"
    ${lib.concatMapStringsSep "\n" (s: ''add "CREATE DATABASE IF NOT EXISTS \`${s}\`;"'') schemas}
    ${lib.concatMapStringsSep "\n" (a: ''
      account_password="$(password ${lib.escapeShellArg (passwordFile a.name)})"
      add "DROP USER IF EXISTS '${a.name}'@'%';"
      add "CREATE USER '${a.name}'@'%' IDENTIFIED BY '$account_password';"
      add "GRANT ${lib.concatStringsSep ", " a.privileges} ON \`${a.schema}\`.* TO '${a.name}'@'%';"
    '') accounts}

    sum="$(printf '%s' "$sql" | shasum -a 256 | cut -d' ' -f1)"
    if [ -f ${lib.escapeShellArg marker} ] && [ "$(cat ${lib.escapeShellArg marker})" = "$sum" ]; then
      exit 0
    fi

    if client -e 'SELECT 1' >/dev/null 2>&1; then
      printf '%s' "$sql" | client
    else
      printf '%s' "$sql" | client --password="$root_password"
    fi
    printf '%s' "$sum" > ${lib.escapeShellArg marker}
    chown ${identity.username} ${lib.escapeShellArg marker}
  '';
in
{
  environment.systemPackages = [ mysql ];

  launchd.daemons.mysql.serviceConfig = {
    ProgramArguments = [ "${start}" ];
    UserName = identity.username;
    RunAtLoad = true;
    KeepAlive = true;
  };

  system.activationScripts.postActivation.text = ''
    echo "setting up MySQL..." >&2
    ${setup} || echo "warning: MySQL setup failed, see above" >&2
  '';
}
