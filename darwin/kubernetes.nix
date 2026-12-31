{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.k3d
    pkgs.kubectl
  ];
}
