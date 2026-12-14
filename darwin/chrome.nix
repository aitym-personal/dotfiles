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
  policiesTarget = "/Library/Managed Preferences/com.google.Chrome.plist";
  installPolicies = pkgs.writeShellScript "install-chrome-policies" ''
    if ! cmp -s ${policies} ${lib.escapeShellArg policiesTarget}; then
      mkdir -p "/Library/Managed Preferences"
      install -m 644 -o root -g wheel ${policies} ${lib.escapeShellArg policiesTarget}
      killall cfprefsd 2>/dev/null || true
    fi
  '';
  bookmarks = lib.escapeShellArg "${identity.personalDir}/bookmarks.html";
  initialPreferences = lib.escapeShellArg "/Library/Google/Google Chrome Initial Preferences";
in
{
  environment.systemPackages = [ pkgs.google-chrome ];

  launchd.daemons.chrome-policies.serviceConfig = {
    ProgramArguments = [ "${installPolicies}" ];
    RunAtLoad = true;
    WatchPaths = [ "/Library/Managed Preferences" ];
  };

  system.activationScripts.postActivation.text = ''
    echo "installing Chrome policies..." >&2
    ${installPolicies}
    mkdir -p /Library/Google
    if [ -f ${bookmarks} ]; then
      echo "Chrome will import bookmarks on its first start..." >&2
      ${lib.getExe pkgs.jq} -n --arg f ${bookmarks} '{distribution: {skip_first_run_ui: true, import_bookmarks_from_file: $f}}' > ${initialPreferences}
      chmod 644 ${initialPreferences}
    else
      echo "warning: ${bookmarks} not found, Chrome will start without bookmarks" >&2
      ${lib.getExe pkgs.jq} -n '{distribution: {skip_first_run_ui: true}}' > ${initialPreferences}
      chmod 644 ${initialPreferences}
    fi
  '';
}
