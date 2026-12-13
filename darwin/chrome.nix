{
  pkgs,
  lib,
  identity,
  ...
}:
let
  policies = pkgs.writeText "com.google.Chrome.plist" (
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
  bookmarks = lib.escapeShellArg "${identity.personalDir}/bookmarks.html";
  initialPreferences = lib.escapeShellArg "/Library/Google/Google Chrome Initial Preferences";
in
{
  environment.systemPackages = [ pkgs.google-chrome ];

  system.activationScripts.postActivation.text = ''
    echo "installing Chrome policies..." >&2
    mkdir -p "/Library/Managed Preferences"
    install -m 644 -o root -g wheel ${policies} "/Library/Managed Preferences/com.google.Chrome.plist"
    killall cfprefsd 2>/dev/null || true
    if [ -f ${bookmarks} ]; then
      echo "Chrome will import bookmarks on its first start..." >&2
      mkdir -p /Library/Google
      ${lib.getExe pkgs.jq} -n --arg f ${bookmarks} '{distribution: {import_bookmarks_from_file: $f}}' > ${initialPreferences}
      chmod 644 ${initialPreferences}
    else
      echo "warning: ${bookmarks} not found, Chrome will start without bookmarks" >&2
      rm -f ${initialPreferences}
    fi
  '';
}
