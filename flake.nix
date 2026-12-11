{
  description = "Personal dotfiles: nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs }:
  let
    configuration = { pkgs, ... }: {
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

      system.defaults.controlcenter.BatteryShowPercentage = true;

      system.defaults.NSGlobalDomain."com.apple.swipescrolldirection" = false;

      nix.settings.experimental-features = "nix-command flakes";

      system.configurationRevision = self.rev or self.dirtyRev or null;

      system.stateVersion = 6;

      nixpkgs.hostPlatform = "aarch64-darwin";

      security.pam.services.sudo_local.touchIdAuth = true;

      nix.linux-builder.enable = true;
    };
  in
  {
    darwinConfigurations."macbook" = nix-darwin.lib.darwinSystem {
      modules = [ configuration ];
    };
  };
}
