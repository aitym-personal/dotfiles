#!/usr/bin/env bash
# Bootstrap a clean Mac: Xcode Command Line Tools, Rosetta 2, Homebrew, Nix, the files in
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
# Personal settings (user name, e-mail, host name, ...) are not set here: they
# are read from identity.nix in step 4, once Nix is available.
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
step "0/8 Checking the system"
[ "$(uname -s)" = "Darwin" ] || die "This script runs on macOS only."
[ "$(uname -m)" = "arm64" ] || die "This configuration is for Apple Silicon (arm64) Macs only."
[ "$(id -u)" -ne 0 ] || die "Do not run this script with sudo." "Run it as your normal user."
ok "macOS on Apple Silicon, user $(id -un)"
note "You will be asked for your password (sudo)."
sudo -v
# Keep the sudo ticket alive during the long steps; stop when the script ends.
(while kill -0 "$$" 2>/dev/null; do sudo -n true 2>/dev/null || exit; sleep 50; done) >/dev/null 2>&1 &
SUDO_KEEPALIVE_PID=$!
disown "$SUDO_KEEPALIVE_PID"
IDENTITY_TMP=""
trap 'pkill -P "$SUDO_KEEPALIVE_PID" 2>/dev/null || true; kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true; [ -z "$IDENTITY_TMP" ] || rm -f "$IDENTITY_TMP"' EXIT

# 1. Xcode Command Line Tools --------------------------------------------------
step "1/8 Xcode Command Line Tools"
if xcode-select -p >/dev/null 2>&1 && [ -x /Library/Developer/CommandLineTools/usr/bin/git ]; then
  ok "installed ($(xcode-select -p))"
else
  xcode-select --install >/dev/null 2>&1 || true
  die "Command Line Tools are not installed yet." \
    "1. Click \"Install\" in the window that just appeared and accept the license." \
    "2. Wait until the installation finishes."
fi

# 2. Rosetta 2 -----------------------------------------------------------------
step "2/8 Rosetta 2"
if /usr/bin/arch -x86_64 /usr/bin/true >/dev/null 2>&1; then
  ok "installed"
else
  sudo softwareupdate --install-rosetta --agree-to-license
  /usr/bin/arch -x86_64 /usr/bin/true >/dev/null 2>&1 ||
    die "Rosetta 2 did not install." "Check your internet connection."
  ok "installed"
fi

# 3. Homebrew -----------------------------------------------------------------
step "3/8 Homebrew"
if [ -x /opt/homebrew/bin/brew ]; then
  ok "installed ($(/opt/homebrew/bin/brew --version | head -n 1))"
else
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  [ -x /opt/homebrew/bin/brew ] || die "Homebrew did not install." "Read the messages above."
  ok "installed ($(/opt/homebrew/bin/brew --version | head -n 1))"
fi

# 4. Permissions for the terminal ---------------------------------------------
step "4/8 Permissions for the terminal"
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
step "5/8 Nix"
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

# Personal settings: the only source is identity.nix (next to this script in a
# clone, otherwise downloaded from the repository).
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "$(dirname "${BASH_SOURCE[0]}")/flake.nix" ]; then
  REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  IDENTITY_FILE="$REPO_DIR/identity.nix"
  FLAKE_BASE="$REPO_DIR"
else
  IDENTITY_TMP="$(mktemp)"
  IDENTITY_FILE="$IDENTITY_TMP"
  curl -fsSL -o "$IDENTITY_FILE" "https://raw.githubusercontent.com/$REPO/main/identity.nix"
  FLAKE_BASE="github:$REPO"
fi
identity() { nix --extra-experimental-features nix-command eval --raw --file "$IDENTITY_FILE" "$1"; }
USERNAME="$(identity username)"
EMAIL="$(identity email)"
GITHUB_USER="$(identity githubUser)"
CONFIG="$(identity hostname)"
CONFIG_DIR="$(identity personalDir)"
[ "$(id -un)" = "$USERNAME" ] || die "The configuration is for the user $USERNAME, you are $(id -un)." \
  "Sign in as $USERNAME (see \"Use it for your own Mac\" in the README to change the user)."
ok "settings from identity.nix: user $USERNAME, host $CONFIG"

# 5. Files in ~/.config/dotfiles ----------------------------------------------
step "6/8 Files in $CONFIG_DIR"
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
step "7/8 Preparing /etc"
PENDING_MARK="$CONFIG_DIR/.first-run-pending"
FIRST_RUN=0
if [ ! -e /run/current-system ] || [ -e "$PENDING_MARK" ]; then
  FIRST_RUN=1
  touch "$PENDING_MARK"
fi
for f in /etc/bashrc /etc/zprofile /etc/zshenv /etc/zshrc /etc/nix/nix.conf; do
  if [ -e "$f" ] && [ ! -L "$f" ]; then
    backup="$f.before-nix-darwin"
    [ ! -e "$backup" ] || backup="$backup.$(date +%Y%m%d%H%M%S)"
    sudo mv "$f" "$backup"
    note "moved $f to $backup"
  fi
done
ok "done"

# 7. Apply the configuration ---------------------------------------------------
step "8/8 Applying the configuration (several minutes the first time)"
flake="$FLAKE_BASE#$CONFIG"
note "flake: $flake"
# The installer enabled flakes in /etc/nix/nix.conf, but step 6 moved that file
# aside, so enable them for this command (sudo drops the environment, pass it on).
nix_config="experimental-features = nix-command flakes"
if command -v darwin-rebuild >/dev/null 2>&1; then
  sudo env "PATH=$PATH" "NIX_CONFIG=$nix_config" "$(command -v darwin-rebuild)" switch --flake "$flake"
else
  sudo env "PATH=$PATH" "NIX_CONFIG=$nix_config" nix run --inputs-from "$FLAKE_BASE" nix-darwin#darwin-rebuild -- switch --flake "$flake"
fi

for f in "/Library/Managed Preferences/com.google.Chrome.plist" \
  "/Library/Google/Google Chrome Initial Preferences" \
  "$HOME/.config/git/allowed_signers"; do
  [ -e "$f" ] || die "The apply finished, but this file is missing: $f" \
    "Read the messages above, see Troubleshooting in the README."
done
ok "Chrome policies, Chrome initial preferences and Git allowed signers are in place"

# Finish: what is left to do by hand, only the steps that are still needed ------
# Is this Mac's key already on GitHub as an authentication key and as a signing
# key? Ask GitHub for both lists of GITHUB_USER. Any failure (no network, rate
# limit) counts as "not there": the step is shown again.
github_has_key() {
  local keys key
  keys="$(curl -fsS --max-time 10 "https://api.github.com/users/$GITHUB_USER/$1" 2>/dev/null)" || return 1
  key="$(cut -d' ' -f2 "$CONFIG_DIR/ssh_key.pub")"
  [[ "$keys" == *"$key"* ]]
}

todo=()
rm -f "$PENDING_MARK"
if [ "$FIRST_RUN" = 1 ]; then
  todo+=("Log out and log back in (Apple menu -> Log Out). Do not restart the Mac." \
    "Open Chrome from the Dock. Check the bookmarks and chrome://policy before you sign in to Chrome." \
    "Open Zed from the Dock and wait until the nix extension is installed.")
fi
if [ ! -s "$CONFIG_DIR/claude_oauth_token" ]; then
  todo+=("Create the Claude token. In a NEW terminal window run: claude setup-token
     then copy the printed token and run:
     pbpaste > $CONFIG_DIR/claude_oauth_token
     chmod 600 $CONFIG_DIR/claude_oauth_token
     In Zed: Agent Panel -> + -> Claude Code.")
fi
if ! github_has_key keys || ! github_has_key ssh_signing_keys; then
  pbcopy <"$CONFIG_DIR/ssh_key.pub" || true
  todo+=("Add the SSH key on GitHub: Settings -> SSH and GPG keys -> New SSH key,
     Do it twice with the same key: once with Key type: Authentication Key (to push)
     and once with Key type: Signing Key (to sign commits). The public key is in
     your clipboard now; if you copied
     something else, run: pbcopy < $CONFIG_DIR/ssh_key.pub")
fi

if [ "${#todo[@]}" -eq 0 ]; then
  printf '\nDone. Nothing is left to do by hand.\n'
else
  printf '\nDone. What is left to do by hand, in this order:\n\n'
  n=1
  for item in "${todo[@]}"; do
    printf '  %s. %s\n' "$n" "$item"
    n=$((n + 1))
  done
fi
