{
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      add_newline = true;
      format = "$username$hostname$directory$git_branch$git_state$git_status$custom$nix_shell$all$line_break$character";
      right_format = "$status$cmd_duration$time";

      username = {
        show_always = true;
        style_user = "bold blue";
        style_root = "bold red";
        format = "[$user]($style)";
      };

      hostname = {
        ssh_only = false;
        style = "bold green";
        format = "[@$hostname]($style) ";
      };

      directory = {
        style = "bold purple";
        truncation_length = 3;
        truncation_symbol = "…/";
        read_only = " ";
        format = "[$path]($style)[$read_only]($read_only_style) ";
      };

      git_branch = {
        symbol = " ";
        style = "bold blue";
        format = "on [$symbol$branch]($style) ";
      };

      git_status = {
        style = "bold red";
        format = "([$all_status$ahead_behind]($style) )";
        conflicted = "=$count";
        ahead = "⇡$count";
        behind = "⇣$count";
        diverged = "⇕⇡$ahead_count⇣$behind_count";
        untracked = "?$count";
        stashed = "≡$count";
        modified = "!$count";
        staged = "+$count";
        renamed = "»$count";
        deleted = "✘$count";
      };

      custom.git_clean = {
        when = ''git rev-parse --is-inside-work-tree >/dev/null 2>&1 && test -z "$(git status --porcelain 2>/dev/null)"'';
        format = "[✔](bold green) ";
      };

      nix_shell = {
        symbol = " ";
        style = "bold blue";
        format = "via [$symbol$state]($style) ";
      };

      cmd_duration = {
        min_time = 3000;
        style = "bold bright-black";
        format = "[took $duration]($style) ";
      };

      status = {
        disabled = false;
        style = "bold red";
        format = "[✘ $status]($style) ";
      };

      time = {
        disabled = false;
        time_format = "%H:%M:%S";
        style = "bright-black";
        format = "[ $time]($style)";
      };

      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[❯](bold red)";
      };
    };
  };
}
