{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.mkcert ];
}
