{
  imports = [
    ./chrome.nix
    ./claude-code.nix
    ./git.nix
    ./mcp.nix
    ./ssh.nix
    ./zed.nix
  ];

  home.stateVersion = "26.11";
}
