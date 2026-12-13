{
  pkgs,
  lib,
  identity,
  ...
}:
{
  programs.claude-code = {
    enable = true;
    package = pkgs.claude-code.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        wrapProgram $out/bin/claude --run ${lib.escapeShellArg ''
          f="${identity.personalDir}/claude_oauth_token"
          if [ -z "''${CLAUDE_CODE_OAUTH_TOKEN:-}" ] && [ -r "$f" ]; then
            export CLAUDE_CODE_OAUTH_TOKEN="$(cat "$f")"
          fi
        ''}
      '';
    });
    enableMcpIntegration = true;
    mutableSettings = true;
    settings.permissions = {
      defaultMode = "default";
      deny = map (cmd: "Bash(${cmd}:*)") [
        "git commit"
        "git push"
        "git tag"
        "git merge"
        "git rebase"
        "git reset"
        "git revert"
        "git cherry-pick"
        "git am"
        "gh"
      ];
    };
  };
}
