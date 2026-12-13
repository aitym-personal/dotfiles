{
  description = "Personal dotfiles: nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, home-manager }:
  let
    configuration = { pkgs, lib, config, ... }: {
      nixpkgs.config.allowUnfree = true;

      environment.systemPackages =
        [
          pkgs.neovim
          pkgs.google-chrome
          pkgs.zed-editor
        ];

      environment.variables = {
        EDITOR = "nvim";
        VISUAL = "nvim";
      };

      environment.shellAliases = {
        vi = "nvim";
        vim = "nvim";
      };

      system.primaryUser = "aitym";

      system.defaults.WindowManager = {
        StandardHideWidgets = true;
        StageManagerHideWidgets = true;
        EnableStandardClickToShowDesktop = false;
      };

      system.defaults.dock = {
        persistent-apps = [
          "/System/Applications/Apps.app"
          "${pkgs.google-chrome}/Applications/Google Chrome.app"
          "${pkgs.zed-editor}/Applications/Zed.app"
          "/System/Applications/Utilities/Terminal.app"
          "/System/Applications/Music.app"
          "/System/Applications/App Store.app"
          "/System/Applications/System Settings.app"
        ];
        show-recents = false;
      };

      system.activationScripts.postActivation.text =
        let
          chromePolicies = pkgs.writeText "com.google.Chrome.plist" (
            lib.generators.toPlist { escape = true; } {
              UrlKeyedAnonymizedDataCollectionEnabled = false;
              PrivacySandboxPromptEnabled = false;
              PrivacySandboxAdTopicsEnabled = false;
              PrivacySandboxSiteEnabledAdsEnabled = false;
              PrivacySandboxAdMeasurementEnabled = false;
              PromotionalTabsEnabled = false;
              DefaultBrowserSettingEnabled = false;
              ShowHomeButton = true;
              BookmarkBarEnabled = true;
              TranslateEnabled = false;
            }
          );
          bookmarks = "${config.users.users.aitym.home}/.config/dotfiles/bookmarks.html";
          initialPreferences = "/Library/Google/Google Chrome Initial Preferences";
        in
        ''
          echo "installing Chrome policies..." >&2
          mkdir -p "/Library/Managed Preferences"
          install -m 644 -o root -g wheel ${chromePolicies} "/Library/Managed Preferences/com.google.Chrome.plist"
          killall cfprefsd 2>/dev/null || true
          if [ -f ${lib.escapeShellArg bookmarks} ]; then
            echo "Chrome will import bookmarks on its first start..." >&2
            mkdir -p /Library/Google
            ${pkgs.jq}/bin/jq -n --arg f ${lib.escapeShellArg bookmarks} '{distribution: {import_bookmarks_from_file: $f}}' > ${lib.escapeShellArg initialPreferences}
            chmod 644 ${lib.escapeShellArg initialPreferences}
          else
            echo "warning: ${bookmarks} not found, Chrome will start without bookmarks" >&2
            rm -f ${lib.escapeShellArg initialPreferences}
          fi
        '';

      system.defaults.controlcenter.BatteryShowPercentage = true;

      system.defaults.NSGlobalDomain."com.apple.swipescrolldirection" = false;

      nix.settings.experimental-features = "nix-command flakes";

      system.configurationRevision = self.rev or self.dirtyRev or null;

      system.stateVersion = 6;

      nixpkgs.hostPlatform = "aarch64-darwin";

      security.pam.services.sudo_local.touchIdAuth = true;

      nix.linux-builder.enable = true;

      users.users.aitym.home = "/Users/aitym";

      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
    };

    homeConfiguration = { pkgs, lib, config, ... }: {
      home.stateVersion = "26.11";

      home.activation.setDefaultBrowser = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run ${pkgs.defaultbrowser}/bin/defaultbrowser chrome
      '';

      programs.git = {
        enable = true;
        settings = {
          user = {
            name = "Aitym Ramazanov";
            email = "ramazanov.aitym@gmail.com";
          };
          gpg.ssh.allowedSignersFile = "${config.xdg.configHome}/git/allowed_signers";
        };
        signing = {
          format = "ssh";
          key = "${config.home.homeDirectory}/.config/dotfiles/ssh_key";
          signByDefault = true;
        };
      };

      home.activation.gitAllowedSigners = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        pub="${config.programs.git.signing.key}.pub"
        out="${config.programs.git.settings.gpg.ssh.allowedSignersFile}"
        if [ -f "$pub" ]; then
          run mkdir -p "$(dirname "$out")"
          if [ -z "''${DRY_RUN:-}" ]; then
            printf '%s namespaces="git" %s\n' ${lib.escapeShellArg config.programs.git.settings.user.email} "$(cut -d ' ' -f 1,2 "$pub")" > "$out"
          fi
        else
          warnEcho "Git signing key $pub not found: commits will fail until you create it (see README)"
        fi
      '';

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
            language_servers = [ "nixd" "!nil" ];
            formatter.external.command = lib.getExe pkgs.nixfmt;
          };
          lsp.nixd.binary.path = lib.getExe pkgs.nixd;
          agent_servers."Claude Code" = {
            type = "custom";
            command = lib.getExe pkgs.claude-agent-acp;
            env.CLAUDE_CODE_EXECUTABLE = lib.getExe config.programs.claude-code.package;
          };
        };
        extensions = [ "nix" ];
        enableMcpIntegration = true;
      };

      programs.claude-code = {
        enable = true;
        package = pkgs.claude-code.overrideAttrs (old: {
          postInstall = (old.postInstall or "") + ''
            wrapProgram $out/bin/claude --run ${lib.escapeShellArg ''
              f="$HOME/.config/dotfiles/claude_oauth_token"
              if [ -z "''${CLAUDE_CODE_OAUTH_TOKEN:-}" ] && [ -r "$f" ]; then
                export CLAUDE_CODE_OAUTH_TOKEN="$(cat "$f")"
              fi
            ''}
          '';
        });
        enableMcpIntegration = true;
        mutableSettings = true;
        settings.permissions = {
          defaultMode = "default";
          deny = map (cmd: "Bash(${cmd}:*)") [
            "git commit"
            "git push"
            "git tag"
            "git merge"
            "git rebase"
            "git reset"
            "git revert"
            "git cherry-pick"
            "git am"
            "gh"
          ];
        };
      };

      programs.mcp = {
        enable = true;
        servers = {
          context7.command = lib.getExe pkgs.context7-mcp;
          nixos.command = lib.getExe pkgs.mcp-nixos;
        };
      };
    };
  in
  {
    darwinConfigurations."macbook" = nix-darwin.lib.darwinSystem {
      modules = [
        configuration
        home-manager.darwinModules.home-manager
        { home-manager.users.aitym = homeConfiguration; }
      ];
    };
  };
}
