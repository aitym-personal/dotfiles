{
  launchd.user.agents.docker-desktop.serviceConfig = {
    ProgramArguments = [
      "/usr/bin/open"
      "-g"
      "-j"
      "-a"
      "/Applications/Docker.app"
    ];
    RunAtLoad = true;
  };
}
