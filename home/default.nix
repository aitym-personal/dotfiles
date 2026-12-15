{
  imports = [
    ./chrome.nix
    ./claude-code.nix
    ./ghostty.nix
    ./git.nix
    ./mcp.nix
    ./ssh.nix
    ./starship.nix
    ./zed.nix
    ./zsh.nix
  ];

  home.stateVersion = "26.11";
}
