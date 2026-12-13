{
  pkgs,
  lib,
  config,
  identity,
  ...
}:
{
  environment.systemPackages = [ pkgs.google-chrome ];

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
      bookmarks = "${config.users.users.${identity.username}.home}/.config/dotfiles/bookmarks.html";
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
}
