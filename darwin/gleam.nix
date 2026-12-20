{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.gleam
    pkgs.beamPackages.erlang
    pkgs.beamPackages.rebar3
  ];
}
