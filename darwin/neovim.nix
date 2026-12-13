{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.neovim ];

  environment.variables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  environment.shellAliases = {
    vi = "nvim";
    vim = "nvim";
  };
}
