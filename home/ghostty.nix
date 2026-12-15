{
  programs.ghostty = {
    enable = true;
    package = null;
    settings = {
      font-family = "JetBrainsMono Nerd Font Mono";
      font-size = 14;
      theme = "Apple System Colors Light";
      shell-integration-features = "ssh-env,ssh-terminfo";
      auto-update = "off";
      window-save-state = "always";
      macos-option-as-alt = "left";
      mouse-hide-while-typing = true;
      cursor-style-blink = false;
      window-padding-x = 8;
      window-padding-y = 8;
      window-padding-balance = true;
      notify-on-command-finish = "unfocused";
      notify-on-command-finish-action = "no-bell,notify";
      notify-on-command-finish-after = "30s";
    };
  };
}
