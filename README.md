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

Needed for Apple's `git` (used in "Make changes" below), Homebrew
and builds outside Nix:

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

**Homebrew cannot replace an app (if Homebrew is enabled)**
Allow your terminal in *System Settings → Privacy & Security → App Management*,
then restart the terminal.

## License

This project is licensed under the [MIT License](LICENSE).

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for details.
