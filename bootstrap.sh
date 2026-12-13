#!/usr/bin/env bash
# Bootstrap a clean Mac: Xcode Command Line Tools, Rosetta 2, Nix, the files in
# ~/.config/dotfiles and the nix-darwin configuration from this repository.
#
# Every step is mandatory. The script is safe to run again: finished steps are
# skipped. When you must do something by hand, it prints "STOP:", the exact
# instructions, and exits. Do what it says and run the script again.
#
# Personal files live in ~/.config/dotfiles (see "How it works" in the README):
# bookmarks.html is required; the signing key is created if missing; the Claude
# token is created by hand after the first start (see the last lines of output).
#
#   curl -fsSL -o /tmp/bootstrap.sh https://raw.githubusercontent.com/aitym-personal/dotfiles/main/bootstrap.sh
#   bash /tmp/bootstrap.sh

set -Eeuo pipefail

REPO="aitym-personal/dotfiles"
CONFIG="macbook"
EMAIL="ramazanov.aitym@gmail.com"
CONFIG_DIR="$HOME/.config/dotfiles"
NIX_DAEMON_SH="/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh"

step() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }
ok() { printf '    ok: %s\n' "$*"; }
note() { printf '    %s\n' "$*"; }

# A command failed without its own message: tell where, so that nothing fails silently.
trap 'printf "\nERROR: a command failed (line %s). Read the messages above, fix the cause and run the script again.\n" "$LINENO" >&2' ERR

# die "headline" "line" "line" ...: print a STOP block and exit.
die() {
  printf '\n\033[31mSTOP: %s\033[0m\n' "$1" >&2
  shift
  for line in "$@"; do printf '      %s\n' "$line" >&2; done
  printf '\n      Then run the script again: bash %s\n' "$0" >&2
  exit 1
}

# 0. Checks --------------------------------------------------------------------
step "0/7 Checking the system"
[ "$(uname -s)" = "Darwin" ] || die "This script runs on macOS only."
[ "$(uname -m)" = "arm64" ] || die "This configuration is for Apple Silicon (arm64) Macs only."
[ "$(id -u)" -ne 0 ] || die "Do not run this script with sudo." "Run it as your normal user."
[ "$(id -un)" = "aitym" ] || die "The configuration is for the user aitym, you are $(id -un)." \
  "Sign in as aitym (see \"Use it for your own Mac\" in the README to change the user)."
ok "macOS on Apple Silicon, user $(id -un)"
note "You will be asked for your password (sudo)."
sudo -v
# Keep the sudo ticket alive during the long steps; stop when the script ends.
(while kill -0 "$$" 2>/dev/null; do sudo -n true 2>/dev/null || exit; sleep 50; done) >/dev/null 2>&1 &
SUDO_KEEPALIVE_PID=$!
trap 'pkill -P "$SUDO_KEEPALIVE_PID" 2>/dev/null || true; kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true' EXIT

# 1. Xcode Command Line Tools --------------------------------------------------
step "1/7 Xcode Command Line Tools"
if xcode-select -p >/dev/null 2>&1 && [ -x /Library/Developer/CommandLineTools/usr/bin/git ]; then
  ok "installed ($(xcode-select -p))"
else
  xcode-select --install >/dev/null 2>&1 || true
  die "Command Line Tools are not installed yet." \
    "1. Click \"Install\" in the window that just appeared and accept the license." \
    "2. Wait until the installation finishes."
fi

# 2. Rosetta 2 -----------------------------------------------------------------
step "2/7 Rosetta 2"
if /usr/bin/arch -x86_64 /usr/bin/true >/dev/null 2>&1; then
  ok "installed"
else
  sudo softwareupdate --install-rosetta --agree-to-license
  /usr/bin/arch -x86_64 /usr/bin/true >/dev/null 2>&1 ||
    die "Rosetta 2 did not install." "Check your internet connection."
  ok "installed"
fi

# 3. Permissions for the terminal ---------------------------------------------
step "3/7 Permissions for the terminal"
# ~/Library/Safari is protected by macOS: ls fails with "Operation not permitted"
# without Full Disk Access. Any other result (even a missing folder) is not a
# permission problem.
fda_error="$(ls "$HOME/Library/Safari" 2>&1 >/dev/null || true)"
if [[ "$fda_error" != *"Operation not permitted"* ]]; then
  ok "Full Disk Access is on"
else
  open "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles" >/dev/null 2>&1 || true
  die "Your terminal has no Full Disk Access." \
    "1. In System Settings -> Privacy & Security, turn on BOTH lists for your terminal app:" \
    "   - Full Disk Access" \
    "   - App Management (nix-darwin cannot install Chrome and Zed without it)." \
    "   If the app is not in a list, click + and add it." \
    "2. Quit the terminal app completely with Cmd+Q and open it again."
fi
note "App Management cannot be checked by a script: make sure it is on for this terminal."

# 4. Nix -----------------------------------------------------------------------
step "4/7 Nix"
if [ -e "$NIX_DAEMON_SH" ]; then
  # shellcheck disable=SC1090
  . "$NIX_DAEMON_SH"
fi
if command -v nix >/dev/null 2>&1; then
  ok "installed ($(nix --version))"
else
  curl -sSfL https://artifacts.nixos.org/nix-installer | sh -s -- install --enable-flakes
  [ -e "$NIX_DAEMON_SH" ] || die "Nix did not install." "Read the messages above."
  # shellcheck disable=SC1090
  . "$NIX_DAEMON_SH"
  ok "installed ($(nix --version))"
fi

# 5. Files in ~/.config/dotfiles ----------------------------------------------
step "5/7 Files in $CONFIG_DIR"
mkdir -p "$CONFIG_DIR"
chmod 700 "$CONFIG_DIR"

if [ ! -f "$CONFIG_DIR/bookmarks.html" ]; then
  die "Chrome bookmarks are missing: $CONFIG_DIR/bookmarks.html" \
    "1. On your old Mac, in Chrome: Bookmarks -> Bookmark Manager -> ... -> Export bookmarks." \
    "2. Move the file to this Mac (AirDrop) and save it as" \
    "   $CONFIG_DIR/bookmarks.html"
fi
ok "bookmarks.html"

if [ -f "$CONFIG_DIR/ssh_key" ] && [ -f "$CONFIG_DIR/ssh_key.pub" ]; then
  ok "signing key"
elif [ -f "$CONFIG_DIR/ssh_key" ]; then
  ssh-keygen -y -f "$CONFIG_DIR/ssh_key" >"$CONFIG_DIR/ssh_key.pub"
  ok "signing key (public key rebuilt)"
else
  ssh-keygen -t ed25519 -C "$EMAIL" -N "" -f "$CONFIG_DIR/ssh_key"
  ok "signing key created"
fi
chmod 600 "$CONFIG_DIR"/*

chrome_dir="$HOME/Library/Application Support/Google/Chrome"
if [ -e "$chrome_dir/First Run" ]; then
  note "warning: Chrome was already started on this Mac, so it will NOT import the bookmarks"
  note "automatically. Import them by hand: chrome://settings/importData -> Bookmarks HTML file"
  note "(in the file dialog press Shift+Cmd+G and enter $CONFIG_DIR/bookmarks.html)."
fi

# 6. Move aside /etc files that nix-darwin wants to manage --------------------
step "6/7 Preparing /etc"
if [ ! -e /run/current-system ]; then
  for f in /etc/bashrc /etc/zprofile /etc/zshenv /etc/zshrc /etc/nix/nix.conf; do
    if [ -e "$f" ] && [ ! -L "$f" ] && [ ! -e "$f.before-nix-darwin" ]; then
      sudo mv "$f" "$f.before-nix-darwin"
      note "moved $f to $f.before-nix-darwin"
    fi
  done
  ok "done"
else
  ok "nix-darwin is already active"
fi

# 7. Apply the configuration ---------------------------------------------------
step "7/7 Applying the configuration (several minutes the first time)"
flake="github:$REPO#$CONFIG"
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "$(dirname "${BASH_SOURCE[0]}")/flake.nix" ]; then
  flake="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)#$CONFIG"
fi
note "flake: $flake"
if command -v darwin-rebuild >/dev/null 2>&1; then
  sudo darwin-rebuild switch --flake "$flake"
else
  sudo env "PATH=$PATH" nix run nix-darwin/master#darwin-rebuild -- switch --flake "$flake"
fi

for f in "/Library/Managed Preferences/com.google.Chrome.plist" \
  "/Library/Google/Google Chrome Initial Preferences" \
  "$HOME/.config/git/allowed_signers"; do
  [ -e "$f" ] || die "The apply finished, but this file is missing: $f" \
    "Read the messages above, see Troubleshooting in the README."
done
ok "Chrome policies, Chrome initial preferences and Git allowed signers are in place"

pbcopy <"$CONFIG_DIR/ssh_key.pub"
cat <<EOF

Done. What is left to do by hand, in this order:

  1. Log out and log back in (Apple menu -> Log Out). Do not restart the Mac.
  2. Open Chrome from the Dock. Check the bookmarks and chrome://policy
     before you sign in to Chrome.
  3. Open Zed from the Dock and wait until the nix extension is installed.
     Then in a NEW terminal window:
         claude setup-token
         pbpaste > $CONFIG_DIR/claude_oauth_token
         chmod 600 $CONFIG_DIR/claude_oauth_token
     (copy the printed token before pbpaste.) In Zed: Agent Panel -> + -> Claude Code.
  4. Add the signing key on GitHub: Settings -> SSH and GPG keys -> New SSH key,
     Key type: Signing Key. The public key is in your clipboard now; if you copied
     something else, run:  pbcopy < $CONFIG_DIR/ssh_key.pub
EOF
