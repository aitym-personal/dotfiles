# dotfiles

My Mac, described as code. This repository contains the configuration of my
MacBook, built with [nix-darwin](https://github.com/nix-darwin/nix-darwin)
and Nix flakes: system settings, installed packages and apps, and their
configuration.

Everything is declared in [`flake.nix`](flake.nix) and explained in comments
next to the code. Exact versions of all dependencies are pinned in
[`flake.lock`](flake.lock). Secrets and personal files are never stored here:
they live in `~/.config/dotfiles` on the Mac.

## Set up a new Mac

You need an Apple Silicon Mac with the user `aitym` (an administrator), an
internet connection and an up to date macOS (*System Settings → General →
Software Update*). Do the steps in this order.

**1. Give your terminal two permissions.** Open *System Settings → Privacy &
Security* and turn your terminal app (*Terminal* by default) on in
*Full Disk Access* and in *App Management*. Then quit the terminal with ⌘Q
(closing the window is not enough) and open it again.

**2. Put your personal files in place.** Create `~/.config/dotfiles` and put
your files there, for example the exported Chrome bookmarks. The script in the
next step checks the folder, creates what it can (such as the Git signing key)
and tells you exactly what is missing. Never commit or share these files.

**3. Run the script.** It installs everything that is needed and applies the
configuration:

```sh
curl -fsSL -o /tmp/bootstrap.sh https://raw.githubusercontent.com/aitym-personal/dotfiles/main/bootstrap.sh
bash /tmp/bootstrap.sh
```

The script asks for your password and takes several minutes. Keep the window
open until it prints `Done.`. It skips what is already done, so running it again
is always safe.

If it prints `STOP:`, you must do something by hand. The lines under it say
exactly what. Do that, then run `bash /tmp/bootstrap.sh` again.

**4. Do what the script prints after `Done.`** The list of the last manual
steps (log out, first start of the apps, signing key on GitHub) comes from the
script, so it is always up to date. A restart of the Mac is not needed unless
macOS itself asks for it.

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

Some macOS settings take effect only after you log out and back in. Branch
names, commit messages and pull requests are described in
[CONTRIBUTING.md](CONTRIBUTING.md).

## Update

Update all dependencies and apply. Quit the apps first (⌘Q) so that they can be
replaced:

```sh
cd ~/Projects/github.com/aitym-personal/dotfiles
nix flake update
sudo darwin-rebuild switch --flake .#macbook
```

`flake.lock` changes: commit it with a pull request. macOS and the Command Line
Tools are updated in *System Settings → General → Software Update*.

## Undo

```sh
sudo darwin-rebuild --rollback      # back to the previous configuration
sudo nix-collect-garbage -d         # delete old configurations (no rollback after it)
```

## Use it for your own Mac

Fork this repository and make it yours. Search `flake.nix` and `bootstrap.sh`
for `aitym`, the e-mail address and `aitym-personal/dotfiles`, and replace them
with your own values. The platform is Apple Silicon (`aarch64-darwin`) only.

## Troubleshooting

Read the message of the failed command: it names the cause. The most common
ones:

- **`Unexpected files in /etc`**: rename each file named in the error with
  `sudo mv /etc/<file> /etc/<file>.before-nix-darwin` and apply again.
- **`permission denied when trying to update apps`** or
  **`Operation not permitted`**: your terminal lacks a permission from step 1.
  Turn it on, quit the terminal with ⌘Q, open it again and repeat the command.
- **`nix: command not found`** right after the script installed Nix: open a new
  terminal window.

## License

This project is licensed under the [MIT License](LICENSE).
