{ pkgs, ... }:
{
  system.defaults.dock = {
    persistent-apps = [
      "/System/Applications/Apps.app"
      "${pkgs.google-chrome}/Applications/Google Chrome.app"
      "${pkgs.zed-editor}/Applications/Zed.app"
      "${pkgs.ghostty-bin}/Applications/Ghostty.app"
      "/Applications/Rex.app"
      "/System/Applications/Music.app"
      "/System/Applications/App Store.app"
      "/System/Applications/System Settings.app"
    ];
    show-recents = false;
  };
}
