{ identity, ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."github.com" = {
      IdentityFile = "${identity.personalDir}/ssh_key";
      IdentitiesOnly = true;
    };
  };
}
