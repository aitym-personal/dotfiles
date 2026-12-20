{
  pkgs,
  lib,
  config,
  ...
}:
{
  programs.zed-editor = {
    enable = true;
    package = null;
    userSettings = {
      theme = {
        mode = "system";
        light = "One Light";
        dark = "One Dark";
      };
      base_keymap = "Zed";
      buffer_font_family = "JetBrainsMono Nerd Font Mono";
      buffer_font_size = 21;
      buffer_line_height.custom = 2.5;
      cursor_shape = "block";
      cursor_blink = false;
      terminal = {
        font_family = "JetBrainsMono Nerd Font Mono";
        font_size = 18;
        line_height.custom = 1.34;
        cursor_shape = "block";
        blinking = "off";
      };
      vim_mode = false;
      session.trust_all_worktrees = true;
      telemetry = {
        diagnostics = false;
        metrics = false;
      };
      restore_on_startup = "empty_tab";
      on_new_window = "empty_tab";
      title_bar.show_onboarding_banner = false;
      autosave.after_delay.milliseconds = 1000;
      languages.Nix = {
        language_servers = [
          "nixd"
          "!nil"
        ];
        formatter.external.command = lib.getExe pkgs.nixfmt;
      };
      lsp.nixd.binary.path = lib.getExe pkgs.nixd;
      agent_servers."Claude Code" = {
        type = "custom";
        command = lib.getExe pkgs.claude-agent-acp;
        env.CLAUDE_CODE_EXECUTABLE = lib.getExe config.programs.claude-code.package;
      };
    };
    extensions = [
      "nix"
      "gleam"
      "erlang"
    ];
    enableMcpIntegration = true;
  };
}
