{ pkgs, lib, ... }:
{
  home.activation.setDefaultBrowser = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.defaultbrowser}/bin/defaultbrowser chrome
  '';
}
