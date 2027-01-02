{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.mysql84 ];
}
