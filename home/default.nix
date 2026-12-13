{
  imports = [
    ./chrome.nix
    ./git.nix
    ./zed.nix
    ./claude-code.nix
    ./mcp.nix
  ];

  home.stateVersion = "26.11";
}
