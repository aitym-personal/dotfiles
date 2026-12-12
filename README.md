# dotfiles

My Mac, described as code. This repository contains the full configuration
of my MacBook, built with [nix-darwin](https://github.com/nix-darwin/nix-darwin)
and Nix flakes: system settings, Finder and Dock preferences, installed
packages, apps and background services.

Everything is declared in [`flake.nix`](flake.nix). Exact versions of all
dependencies are pinned in [`flake.lock`](flake.lock), so the result is the
same on every machine.

## Set up a new Mac

A clean Mac needs only two steps.

**1. Install Nix:**

```sh
curl -sSfL https://artifacts.nixos.org/nix-installer | sh -s -- install --enable-flakes
```

Then open a new terminal.

**2. Apply the configuration straight from GitHub:**

```sh
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake github:aitym-personal/dotfiles#macbook
```

That's it. Open a new terminal again, and log out and back in once,
because some macOS settings only apply after a new login.

`macbook` is the configuration name. All available names are listed under
`darwinConfigurations` in `flake.nix`.

### Optional: Chrome bookmarks

To get your bookmarks in Chrome on a new Mac, export them as HTML
(Chrome: *Bookmarks → Bookmark Manager → ⋮ → Export bookmarks*) and save
the file as `~/.config/dotfiles/bookmarks.html` before step 2. Never
commit this file. Start Chrome after step 2: it imports the file on its
first launch.

This works only before Chrome is opened for the first time. On a Mac where
Chrome is already in use, import the file by hand at
`chrome://settings/importData`.

To run the first-launch import again, start Chrome with a fresh profile.
Quit Chrome (⌘Q), delete its data and apply again. This erases the local
profile: history, open tabs, passwords and everything that is not synced
to your Google account.

```sh
rm -rf ~/Library/"Application Support"/Google/Chrome
cd ~/Projects/github.com/aitym-personal/dotfiles
sudo darwin-rebuild switch --flake .#macbook
```

Then open Chrome. Check the bookmarks before you turn on sync.

### Optional: Rosetta 2

Only needed to run apps built for Intel Macs:

```sh
softwareupdate --install-rosetta --agree-to-license
```

### Optional: Command Line Tools

Needed for Homebrew and builds outside Nix. `git` itself comes from Nix
after step 2:

```sh
xcode-select --install
```

Check: `xcode-select -p` prints `/Library/Developer/CommandLineTools`.

Updates come through *System Settings → General → Software Update*,
like macOS updates. Check for them after every macOS upgrade.
`xcode-select --install` does not update tools that are already installed.

## Make changes

Get a local copy:

```sh
git clone https://github.com/aitym-personal/dotfiles.git ~/Projects/github.com/aitym-personal/dotfiles
cd ~/Projects/github.com/aitym-personal/dotfiles
```

Edit `flake.nix`, then apply:

```sh
sudo darwin-rebuild switch --flake .#macbook
```

Most changes apply right away. Some macOS settings, such as the scroll
direction, take effect only after you log out and back in.

## Sign commits

Git signs every commit and tag with an SSH key. Name, email and signing
settings are in `programs.git` in `flake.nix`. The key itself is never
committed and never copied to the Nix store. It lives in
`~/.config/dotfiles/`:

| File                             | What it is   |
|----------------------------------|--------------|
| `~/.config/dotfiles/ssh_key`     | private key  |
| `~/.config/dotfiles/ssh_key.pub` | public key   |

Without the key, `git commit` fails. Create it once per Mac, or copy both
files from your old Mac:

```sh
mkdir -p ~/.config/dotfiles
ssh-keygen -t ed25519 -C "ramazanov.aitym@gmail.com" -N "" -f ~/.config/dotfiles/ssh_key
chmod 600 ~/.config/dotfiles/ssh_key
```

`-N ""` creates the key without a passphrase, so commits from editors such
as Zed work too. Drop `-N ""` to set a passphrase; then Git asks for it on
every commit.

Apply the configuration again. It writes
`~/.config/git/allowed_signers`, which lets Git check your own signatures:

```sh
sudo darwin-rebuild switch --flake .#macbook
```

Add the public key on GitHub as a **Signing Key**: copy it with
`pbcopy < ~/.config/dotfiles/ssh_key.pub`, then open
*Settings → SSH and GPG keys → New SSH key*, choose *Key type: Signing Key*
and paste. The commit email must be verified in your GitHub account.

Check a commit:

```sh
git log --show-signature -1
```

It prints `Good "git" signature for ramazanov.aitym@gmail.com`. On GitHub
the commit shows *Verified*.

To sign commits made before the key was set up, rewrite them. Do this
only for commits that are not pushed yet. `--reset-author` also fixes
the author email:

```sh
git rebase --exec 'git commit --amend --no-edit --reset-author -S' origin/main
```

## AI in Zed

Zed is the main editor. AI settings are in `programs.zed-editor`,
`programs.claude-code` and `programs.mcp` in `flake.nix`. No API keys or
tokens are stored in this repository.

Claude works through your Claude subscription (Pro or Max), not through
API keys. In the Agent Panel (⌘?) choose *+ → Claude Code* once. Zed
remembers the last agent, so new threads start with Claude Code after that.
The built-in Zed Agent is not configured. The `claude` command in the
terminal is the same Claude Code with the same login.

To sign in without a browser on every new Mac, create a long-lived
subscription token once and save it in a file that is never committed:

```sh
claude setup-token
pbpaste > ~/.config/dotfiles/claude_oauth_token   # copy the printed token first
chmod 600 ~/.config/dotfiles/claude_oauth_token
```

Claude Code reads this file on every start, in Zed and in the terminal.
Without the file, run `/login` in a Claude Code thread or `claude` in the
terminal and sign in with your Claude account.

Claude only suggests changes: every file edit and command needs your
approval, and commands that change Git history (`git commit`, `git push`,
`git reset` and similar) or use `gh` are blocked. Review the changes and
commit them yourself. The rules are in `programs.claude-code.settings`.

Zed and Claude Code get the same MCP servers. They need no keys:

| Server     | What it does                               |
|------------|--------------------------------------------|
| `context7` | up-to-date documentation for libraries     |
| `nixos`    | NixOS, Home Manager and nix-darwin options |

## Nix in Zed

Zed installs the `nix` extension on its first start. `.nix` files get
[nixd](https://github.com/nix-community/nixd) for completion and errors,
and [nixfmt](https://github.com/NixOS/nixfmt) formats them on save. Both
come from Nix, so nothing else needs to be installed. The settings are in
`programs.zed-editor` in `flake.nix`.

## Update

Get the latest versions of all dependencies and apply them:

```sh
nix flake update
sudo darwin-rebuild switch --flake .#macbook
```

## Undo and clean up

```sh
# Go back to the previous configuration
sudo darwin-rebuild --rollback

# Delete old configurations and free disk space
sudo nix-collect-garbage -d
```

## Use it for your own Mac

Feel free to fork this repository and use it as a starting point.
Replace `aitym-personal/dotfiles` with your repository and `macbook`
with your configuration name in the commands above, and review `flake.nix`:
it contains settings that are specific to me, such as the user name.

## Troubleshooting

**`Unexpected files in /etc, aborting activation`**
nix-darwin does not overwrite files it did not create. Rename the file named
in the error and apply again:

```sh
sudo mv /etc/<file> /etc/<file>.before-nix-darwin
```

**`does not provide attribute ... darwinConfigurations`**
Add the configuration name to the command: `--flake .#macbook`.

**New settings are not visible**
Open a new terminal. Some macOS settings need a logout and login.

**Linux builds fail (if the Linux builder is enabled)**
The builder is a small virtual machine that needs up to a minute to start
after `switch`. Check it:

```sh
sudo launchctl list | grep linux-builder   # the service is running
sudo ssh linux-builder uname -a            # prints Linux ... aarch64
```

Restart it if needed:

```sh
sudo launchctl kickstart -k system/org.nixos.linux-builder
```

**`Operation not permitted` in `~/Library/Application Support/Google/Chrome`**
macOS protects this folder, so `ls` fails and the bookmarks step cannot
write Chrome's settings. Allow your terminal in
*System Settings → Privacy & Security → Full Disk Access*, quit the terminal
completely (⌘Q) and open it again, then apply once more.

**`permission denied when trying to update apps, aborting activation`**
macOS does not let your terminal change apps in `/Applications`. Allow it in
*System Settings → Privacy & Security → App Management*, quit the terminal
completely (⌘Q) and open it again, then apply once more:

```sh
sudo darwin-rebuild switch --flake .#macbook
```

**`Couldn't load public key /Users/aitym/.config/dotfiles/ssh_key`**
or **`fatal: failed to write commit object`**
The signing key is missing. Create it as described in "Sign commits",
or copy it from your old Mac.

**Git uses a different name, email or key than `flake.nix`**
Settings in `~/.gitconfig` override the ones from `flake.nix`. See where a
value comes from with `git config --show-origin --get user.email`, then
move the file away and keep your settings in `flake.nix`:

```sh
mv ~/.gitconfig ~/.gitconfig.before-nix-darwin
```

**Claude Code in Zed asks to log in again**
Check that `~/.config/dotfiles/claude_oauth_token` exists and holds the
token from `claude setup-token`. The token is valid for one year; create
a new one when it expires.

**An MCP server shows an error in Zed**
Open the log with *zed: open log*.

**Homebrew cannot replace an app (if Homebrew is enabled)**
Allow your terminal in *System Settings → Privacy & Security → App Management*,
then restart the terminal.

## License

This project is licensed under the [MIT License](LICENSE).

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for details.
