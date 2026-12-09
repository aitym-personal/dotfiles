# dotfiles

Declarative macOS configuration for my MacBook, built with
[nix-darwin](https://github.com/nix-darwin/nix-darwin) and Nix flakes.

## What's inside

- Nix flakes enabled system-wide
- System packages: `vim`
- Linux builder: a lightweight NixOS VM that builds `aarch64-linux` packages locally
- Target: Apple Silicon (`aarch64-darwin`), configuration name `macbook`

## Requirements

- macOS on Apple Silicon
- [Nix](https://nixos.org/download/) with flakes:

  ```sh
  curl -sSfL https://artifacts.nixos.org/nix-installer | sh -s -- install --enable-flakes
  ```

## Installation

Clone the repository and apply the configuration for the first time
(`darwin-rebuild` is not installed yet, so it is run via `nix run`):

```sh
git clone https://github.com/aitym-personal/dotfiles.git ~/Projects/github.com/aitym-personal/dotfiles
cd ~/Projects/github.com/aitym-personal/dotfiles
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake .#macbook
```

Open a new terminal afterwards.

## Usage

```sh
# Apply changes after editing flake.nix
sudo darwin-rebuild switch --flake .#macbook

# Update inputs (nixpkgs, nix-darwin) and apply
nix flake update
sudo darwin-rebuild switch --flake .#macbook

# Roll back to the previous generation
sudo darwin-rebuild --rollback
```

New files must be tracked by git (`git add`), otherwise the flake does not see them.

### Linux builds

`nix.linux-builder.enable` runs a small NixOS virtual machine in the background
(launchd service `org.nixos.linux-builder`). Nix uses it automatically
for anything that has to be built for `aarch64-linux`.
The first `switch` after enabling it downloads the VM image, so it takes a while.

Check that it works:

```sh
nix build --impure --expr '(with import (builtins.getFlake "nixpkgs") { system = "aarch64-linux"; }; runCommand "foo" {} "uname -a > $out")'
cat result   # Linux ... aarch64 GNU/Linux
```

If the build fails with `platform mismatch`, check the builder:

```sh
cat /etc/nix/machines                      # should list ssh-ng://builder@linux-builder
sudo launchctl list | grep linux-builder   # the service should be running
```

## License

[MIT](LICENSE) © 2026 Aitym Ramazanov. Contributions are welcome under the same license, see [CONTRIBUTING.md](CONTRIBUTING.md).

