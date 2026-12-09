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

### Optional: Rosetta 2

Only needed to run apps built for Intel Macs:

```sh
softwareupdate --install-rosetta --agree-to-license
```

### If the repository is private

Nix needs a GitHub token to download a private repository.
Log in with the GitHub CLI (it opens the browser) and pass the token to step 2:

```sh
nix run nixpkgs#gh -- auth login
sudo nix run nix-darwin/master#darwin-rebuild -- switch \
  --flake github:aitym-personal/dotfiles#macbook \
  --option access-tokens "github.com=$(nix run nixpkgs#gh -- auth token)"
```

## Make changes

Clone the repository once:

```sh
git clone https://github.com/aitym-personal/dotfiles.git ~/Projects/github.com/aitym-personal/dotfiles
cd ~/Projects/github.com/aitym-personal/dotfiles
```

Edit `flake.nix`, then apply:

```sh
sudo darwin-rebuild switch --flake .#macbook
```

New files must be added to git (`git add`), otherwise Nix does not see them.

## Update

```sh
nix flake update
sudo darwin-rebuild switch --flake .#macbook
git add flake.lock
git commit -m "chore: update flake inputs"
```

`nix flake update --commit-lock-file` is not used: it creates a multi-line
commit message, which the repository's commit rules do not allow.

## Undo and clean up

```sh
# Go back to the previous configuration
sudo darwin-rebuild --rollback

# Delete old configurations and free disk space
sudo nix-collect-garbage -d
```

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

**Homebrew cannot replace an app (if Homebrew is enabled)**
Allow your terminal in *System Settings → Privacy & Security → App Management*,
then restart the terminal.

## License

[MIT](LICENSE) © 2026 Aitym Ramazanov. Contributions are welcome under the same
license, see [CONTRIBUTING.md](CONTRIBUTING.md).

