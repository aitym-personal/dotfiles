{ pkgs, ... }:
{
  fonts.packages = with pkgs.nerd-fonts; [
    jetbrains-mono
    fira-code
    caskaydia-cove
    iosevka
    meslo-lg
  ];
}
