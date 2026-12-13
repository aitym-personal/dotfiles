{ pkgs, lib, ... }:
{
  programs.mcp = {
    enable = true;
    servers = {
      context7.command = lib.getExe pkgs.context7-mcp;
      nixos.command = lib.getExe pkgs.mcp-nixos;
    };
  };
}
