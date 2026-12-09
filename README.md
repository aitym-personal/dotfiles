# dotfiles

Declarative macOS configuration for my MacBook, built with
[nix-darwin](https://github.com/nix-darwin/nix-darwin) and Nix flakes.

## What's inside

- Nix flakes enabled system-wide
- System packages: `vim`
- Building and running Intel (`x86_64-darwin`) binaries via Rosetta 2
- Target: Apple Silicon (`aarch64-darwin`), configuration name `macbook`

## Requirements

- macOS on Apple Silicon
- [Rosetta 2](https://support.apple.com/en-us/102527) (needed to run Intel binaries):

  ```sh
  softwareupdate --install-rosetta --agree-to-license
  ```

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

### Intel binaries

Nix can build and run packages for both architectures:

```sh
nix run "nixpkgs#legacyPackages.aarch64-darwin.hello"   # native
nix run "nixpkgs#legacyPackages.x86_64-darwin.hello"    # Intel, via Rosetta
```

Both should print `Hello, world!`.

## License

[MIT](LICENSE) © 2026 Aitym Ramazanov. Contributions are welcome under the same license, see [CONTRIBUTING.md](CONTRIBUTING.md).

