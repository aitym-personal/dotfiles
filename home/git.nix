{
  lib,
  config,
  identity,
  ...
}:
{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = identity.fullName;
        email = identity.email;
      };
      gpg.ssh.allowedSignersFile = "${config.xdg.configHome}/git/allowed_signers";
    };
    signing = {
      format = "ssh";
      key = "${config.home.homeDirectory}/.config/dotfiles/ssh_key";
      signByDefault = true;
    };
  };

  home.activation.gitAllowedSigners = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    pub="${config.programs.git.signing.key}.pub"
    out="${config.programs.git.settings.gpg.ssh.allowedSignersFile}"
    if [ -f "$pub" ]; then
      run mkdir -p "$(dirname "$out")"
      if [ -z "''${DRY_RUN:-}" ]; then
        printf '%s namespaces="git" %s\n' ${lib.escapeShellArg config.programs.git.settings.user.email} "$(cut -d ' ' -f 1,2 "$pub")" > "$out"
      fi
    else
      warnEcho "Git signing key $pub not found: commits will fail until you create it (see README)"
    fi
  '';
}
