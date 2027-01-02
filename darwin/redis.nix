{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.redis ];
}
