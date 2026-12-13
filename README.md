# dotfiles

My Mac, described as code. This repository contains the configuration of my
MacBook, built with [nix-darwin](https://github.com/nix-darwin/nix-darwin)
and Nix flakes: system settings, the Dock, installed packages and apps, Git,
Zed and Claude Code, and background services.

Everything is declared in [`flake.nix`](flake.nix). Exact versions of all
dependencies are pinned in [`flake.lock`](flake.lock), so the result is the
same on every machine. Secrets and personal files are the only exception:
they are never stored here. They live in `~/.config/dotfiles` on the Mac
(see step 5 of the setup).

## Set up a new Mac

Every step below is mandatory. Do them in this order and do not go to the
next step until the **Check** of the current one passes. Run the commands in
the built-in *Terminal* app (*Applications → Utilities → Terminal*). If you
use another terminal app, give *it* the permissions from step 3 instead.

Words used in this guide:

- **Quit Terminal** means press ⌘Q (closing the window is not enough), then
  open Terminal again. macOS applies new permissions only to an app that
  was started after they were given.
- **Log out** means *Apple menu → Log Out aitym…* (⇧⌘Q), then sign in again.
- A **restart of the Mac** is never needed by this guide. Restart only if
  macOS itself asks for it after a Software Update.

At a glance:

| Step | What                               | Quit Terminal after? | Log out after? |
|------|------------------------------------|----------------------|----------------|
| 1    | Command Line Tools                 | no                   | no             |
| 2    | Rosetta 2                          | no                   | no             |
| 3    | Permissions for Terminal           | **yes**              | no             |
| 4    | Nix                                | open a new window    | no             |
| 5    | Files in `~/.config/dotfiles`      | no                   | no             |
| 6    | Apply the configuration            | no                   | no             |
| 7    | Log out                            | –                    | **yes**        |
| 8    | First start of Chrome              | no                   | no             |
| 9    | First start of Zed, Claude token   | no                   | no             |
| 10   | GitHub signing key                 | no                   | no             |

### Before you start

- An Apple Silicon Mac, signed in as the user `aitym` (the name is set in
  `flake.nix`). The user must be an administrator. You need an internet
  connection for the whole setup.
- macOS is up to date: *System Settings → General → Software Update*. Install
  everything offered and let macOS restart if it asks. Do this first, so that
  no restart interrupts the setup later.
- Chrome has **not** been opened on this Mac yet. It imports the bookmarks
  only on its very first start. If it was opened, see
  [Import Chrome bookmarks again](#import-chrome-bookmarks-again) after step 6.
- Have these files ready from your old Mac or a password manager:
  `bookmarks.html`, `ssh_key` and `ssh_key.pub` (see step 5). If you have no
  signing key, step 5 creates a new one.

### 1. Command Line Tools

```sh
xcode-select --install
```

Click *Install* in the window that opens, accept the license and wait until
it finishes. If the command says that the tools are already installed, go
on.

Check: `xcode-select -p` prints `/Library/Developer/CommandLineTools`.

### 2. Rosetta 2

Rosetta 2 runs apps built for Intel Macs.

```sh
sudo softwareupdate --install-rosetta --agree-to-license
```

Enter your password. Nothing is shown while you type it.

Check: `/usr/bin/arch -x86_64 /usr/bin/true && echo ok` prints `ok`.

### 3. Permissions for Terminal

Open *System Settings → Privacy & Security* and turn **Terminal** on in both
of these lists. Each change asks for your password or Touch ID. If Terminal
is not in a list, click **+** and add
`/System/Applications/Utilities/Terminal.app`.

| List                | What for                                                                                                                  |
|---------------------|---------------------------------------------------------------------------------------------------------------------------|
| *App Management*    | nix-darwin installs and updates Chrome and Zed in `/Applications/Nix Apps`. Without it the apply fails with `permission denied when trying to update apps`. |
| *Full Disk Access*  | macOS protects Chrome's data folder. Without it deleting the Chrome profile (see "Import Chrome bookmarks again") fails with `Operation not permitted`. |

macOS may offer *Quit & Reopen*. Either way: **Quit Terminal** now.

The same two permissions are needed for every other app from which you run
`darwin-rebuild`, for example Zed's built-in terminal.

Check: `ls ~/Library/Safari` lists files and prints no error. If it prints
`Operation not permitted`, Full Disk Access is not active: quit Terminal
again and check the switch. There is no such command for *App Management*;
check by eye that the switch is on.

### 4. Nix

```sh
curl -sSfL https://artifacts.nixos.org/nix-installer | sh -s -- install --enable-flakes
```

The installer shows a plan and asks for confirmation: answer `y`. It asks
for your password. When it finishes, close the window and open a new
Terminal window (no need to quit the app).

Check: `nix --version` prints a version. If it prints
`command not found`, see [Troubleshooting](#troubleshooting).

### 5. Files in `~/.config/dotfiles`

Create the folder that holds all personal files. Never commit these files
and never share them:

```sh
mkdir -p ~/.config/dotfiles
chmod 700 ~/.config/dotfiles
```

| File                                    | Needed | What it is and who reads it                                                                                          |
|-----------------------------------------|--------|----------------------------------------------------------------------------------------------------------------------|
| `~/.config/dotfiles/bookmarks.html`     | yes    | Chrome bookmarks. Step 6 writes `/Library/Google/Google Chrome Initial Preferences`, so that Chrome imports them on its first start. Without the file the apply prints a warning and Chrome starts without bookmarks. |
| `~/.config/dotfiles/ssh_key`            | yes    | Private SSH key that signs Git commits. Git reads it on every commit.                                                |
| `~/.config/dotfiles/ssh_key.pub`        | yes    | Public key of the pair. Step 6 builds `~/.config/git/allowed_signers` from it. You add it on GitHub in step 10.      |
| `~/.config/dotfiles/claude_oauth_token` | yes    | Long-lived Claude subscription token. You create it in step 9. `claude` reads it on every start.                     |
| `~/.config/dotfiles/github-repo.url`    | no     | A browser shortcut to this repository. No configuration reads it. You can delete it or leave it.                      |

`~/.config/git/allowed_signers` (outside this folder) is generated in step 6.
Do not edit it by hand.

**Bookmarks.** On your old Mac, in Chrome: *Bookmarks → Bookmark Manager →
⋮ → Export bookmarks*. Move the file to this Mac (AirDrop, for example) and
save it as `~/.config/dotfiles/bookmarks.html`.

**Signing key.** Copy `ssh_key` and `ssh_key.pub` from your old Mac into the
folder, or create a new pair:

```sh
ssh-keygen -t ed25519 -C "ramazanov.aitym@gmail.com" -N "" -f ~/.config/dotfiles/ssh_key
```

`-N ""` creates the key without a passphrase, so commits from editors such
as Zed work too. Drop `-N ""` to set a passphrase; then Git asks for it on
every commit.

Restrict the files:

```sh
chmod 600 ~/.config/dotfiles/*
```

Check: `ls -l ~/.config/dotfiles` lists `bookmarks.html`, `ssh_key` and
`ssh_key.pub`, each starting with `-rw-------`.

### 6. Apply the configuration

```sh
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake github:aitym-personal/dotfiles#macbook
```

Enter your password. The first run downloads a lot and takes several
minutes. Keep the window open until the prompt comes back. The configuration
is taken from GitHub, so the repository must be reachable.

The apply sets Chrome as the default browser. macOS protects this setting
and may show a window that asks you to confirm the change. If it appears,
choose the button that switches to Google Chrome, not the one that keeps the
old browser. The window may be hidden behind the Terminal window. If you do
not confirm it, the apply still finishes, and you can set Chrome as the
default browser in *System Settings → Desktop & Dock → Default web browser*. After the apply, `sudo` accepts Touch ID.

If it fails, find the message in [Troubleshooting](#troubleshooting), fix the
cause and run the same command again. It is safe to repeat. A common
first-run error is `Unexpected files in /etc, aborting activation`.

Check:

- the output has no line `Git signing key … not found`;
- `ls ~/.config/git/allowed_signers` finds the file;
- `plutil -p "/Library/Managed Preferences/com.google.Chrome.plist"` prints the
  seven Chrome policies, all `false` (see [Chrome policies](#chrome-policies));
- `cat "/Library/Google/Google Chrome Initial Preferences"` prints a line with
  `import_bookmarks_from_file`. (If the file does not exist, the apply could
  not find `~/.config/dotfiles/bookmarks.html`: put it there, see step 5, and
  apply again before you open Chrome.)

`macbook` is the configuration name. All available names are listed under
`darwinConfigurations` in `flake.nix`.

### 7. Log out

**Log out** and sign in again. Some macOS settings, such as the scroll
direction, apply only after a new login, and new terminals get the new tools
only after it. Do not restart the Mac.

The Linux builder (a small virtual machine) needs up to a minute to start
after the apply and after login.

### 8. First start of Chrome

Open Chrome from the Dock. Do this before anything else touches Chrome: it
imports the bookmarks only on its very first start.

Check: the bookmarks are there (*Bookmarks → Bookmark Manager*, ⌥⌘B), and
Chrome is the default browser (*System Settings → Desktop & Dock → Default web
browser*; if it is not, choose Google Chrome there). Chrome itself shows no
prompt and no welcome page. Only then sign in to Chrome and turn on
sync. If the bookmarks are missing, see
[Import Chrome bookmarks again](#import-chrome-bookmarks-again).

Also open `chrome://policy`: it must list the seven policies from
[Chrome policies](#chrome-policies). The four `PrivacySandbox…` policies show
the status *Deprecated*, which is normal; `UrlKeyedAnonymizedDataCollectionEnabled`
shows *OK*.

### 9. First start of Zed and the Claude token

1. Open Zed from the Dock. On its first start Zed installs the `nix`
   extension, which needs internet. Wait until it is done.
2. In Terminal run:

   ```sh
   claude setup-token
   ```

   It opens the browser. Sign in with your Claude account (Pro or Max).
   The terminal prints a token: select it and copy it (⌘C).
3. Save the token from the clipboard and check the file:

   ```sh
   pbpaste > ~/.config/dotfiles/claude_oauth_token
   chmod 600 ~/.config/dotfiles/claude_oauth_token
   test -s ~/.config/dotfiles/claude_oauth_token && echo ok
   ```

4. In Zed open the Agent Panel (⌘?, or *command palette → `agent: toggle
   focus`*), choose *+ → Claude Code* and send a message in a new thread.

Check: the thread answers and does not ask you to log in. If it does, see
[Troubleshooting](#troubleshooting). More about the AI setup is in
[AI in Zed](#ai-in-zed).

### 10. GitHub signing key

Copy the public key and add it on GitHub:

```sh
pbcopy < ~/.config/dotfiles/ssh_key.pub
```

Open *GitHub → Settings → SSH and GPG keys → New SSH key*, choose
*Key type: Signing Key* and paste. The email `ramazanov.aitym@gmail.com`
must be verified in your GitHub account.

Check, without touching any real repository:

```sh
cd "$(mktemp -d)" && git init -q && git commit -q --allow-empty -m test && git log --show-signature -1
```

It prints `Good "git" signature for ramazanov.aitym@gmail.com`. On GitHub a
commit made with this key shows *Verified*.

The setup is complete.

### Import Chrome bookmarks again

Use this only if step 8 did not import the bookmarks, for example because
Chrome had been opened before step 6. The simple way is to import by hand
at `chrome://settings/importData`.

Chrome reads `/Library/Google/Google Chrome Initial Preferences` only when it
creates a new profile. To run the import again, start Chrome with a fresh
profile. This erases the local profile: history, open tabs, passwords and
everything that is not synced to your Google account. Quit Chrome (⌘Q), then run:

```sh
rm -rf ~/Library/"Application Support"/Google/Chrome
```

The command needs *Full Disk Access* for Terminal (step 3). Open Chrome and
check the bookmarks before you turn on sync. If the file in `/Library/Google`
is missing, put `bookmarks.html` in place (step 5) and apply the configuration
before you open Chrome.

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

The configuration does not set up GitHub access for `git push`. Set it up
yourself (for example, add an SSH key on GitHub as an *Authentication Key*).
Branch names, commit messages and pull requests are described in
[CONTRIBUTING.md](CONTRIBUTING.md).

## Sign commits

Git signs every commit and tag with an SSH key. Name, email and signing
settings are in `programs.git` in `flake.nix`. The key itself is never
committed and never copied to the Nix store: it is the pair `ssh_key` and
`ssh_key.pub` in `~/.config/dotfiles/`.

Without the key, `git commit` fails. The key is created or copied in step 5
of [Set up a new Mac](#set-up-a-new-mac) and added on GitHub in step 10. If
you put the key in place after step 6, apply the configuration again: that
writes `~/.config/git/allowed_signers`, which lets Git check your own
signatures.

```sh
sudo darwin-rebuild switch --flake .#macbook
```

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
API keys. In the Agent Panel choose *+ → Claude Code* once. Zed remembers
the last agent, so new threads start with Claude Code after that. The
built-in Zed Agent is not configured. The `claude` command in the terminal
is the same Claude Code with the same login.

The long-lived subscription token from step 9 lets Claude Code sign in
without a browser on every new Mac. It lives in
`~/.config/dotfiles/claude_oauth_token`, which is never committed. Claude
Code reads this file on every start, in Zed and in the terminal.

Claude only suggests changes: every file edit and command needs your
approval, and commands that change Git history (`git commit`, `git push`,
`git reset` and similar) or use `gh` are blocked. Review the changes and
commit them yourself. The rules are in `programs.claude-code.settings`.

Zed and Claude Code get the same MCP servers. They need no keys:

| Server     | What it does                               |
|------------|--------------------------------------------|
| `context7` | up-to-date documentation for libraries     |
| `nixos`    | NixOS, Home Manager and nix-darwin options |

## Zed first start

`programs.zed-editor` in `flake.nix` writes `~/.config/zed/settings.json` before
you open Zed for the first time, so Zed starts with these settings already set
and shows no choices to make:

| Setting                                  | Effect                                                            |
|------------------------------------------|-------------------------------------------------------------------|
| `restore_on_startup = "empty_tab"`       | At start Zed opens an empty tab instead of the welcome launchpad. |
| `on_new_window = "empty_tab"`            | A new window opens an empty tab too.                              |
| `title_bar.show_onboarding_banner = false` | No onboarding banner in the title bar.                          |
| `theme`, `base_keymap`, `vim_mode`       | The choices from Zed's welcome page: system theme (One Light / One Dark), Zed keymap, Vim mode off. |
| `telemetry`                              | Crash reports and usage metrics are off.                          |
| `session.trust_all_worktrees = true`     | Zed does not ask whether to trust a project folder.               |

Zed also changes `settings.json` itself, for example when you change the font
size, so the file can contain keys that are not in `flake.nix`. Settings from
`flake.nix` win after every apply.

Check: open Zed. It shows an empty tab, not the launchpad. If it shows the
launchpad, check that `~/.config/zed/settings.json` contains
`"restore_on_startup": "empty_tab"`, apply the configuration and restart Zed
(⌘Q).

## Nix in Zed

Zed installs the `nix` extension on its first start. `.nix` files get
[nixd](https://github.com/nix-community/nixd) for completion and errors,
and [nixfmt](https://github.com/NixOS/nixfmt) formats them on save. Both
come from Nix, so nothing else needs to be installed. The settings are in
`programs.zed-editor` in `flake.nix`.

## Chrome first start

What the configuration does so that a new Chrome starts without extra windows
and with your bookmarks. Three separate mechanisms work together, all set up by
the apply in step 6:

| What you get on the first start            | How it is done                                                                                         | Where in `flake.nix`                      |
|--------------------------------------------|--------------------------------------------------------------------------------------------------------|-------------------------------------------|
| Your bookmarks are imported                | A system file with the setting `import_bookmarks_from_file` (see below).                               | `system.activationScripts.postActivation` |
| No welcome page, no *What's New* page      | The policy `PromotionalTabsEnabled = false` (see [Chrome policies](#chrome-policies)).                 | `system.activationScripts.postActivation` |
| No "make Chrome the default browser" prompt, Chrome is the default browser | The policy `DefaultBrowserSettingEnabled = false` stops Chrome's own prompt; the apply itself sets Chrome as the default browser. | `system.activationScripts.postActivation`, `home.activation.setDefaultBrowser` |

**Bookmarks import.** Chrome reads
`/Library/Google/Google Chrome Initial Preferences` once, when it creates a
profile for the first time. The apply writes this file (as root, so that it
works even when the Chrome folder in your home is protected) with one setting:
`import_bookmarks_from_file`, the path to `~/.config/dotfiles/bookmarks.html`.

- If `bookmarks.html` is missing, the apply prints a warning and removes the
  file. Chrome then starts without bookmarks.
- Changes to the file have no effect on a profile that already exists. To
  import again, see [Import Chrome bookmarks again](#import-chrome-bookmarks-again).
- Check: `cat "/Library/Google/Google Chrome Initial Preferences"` prints the
  path of your `bookmarks.html`.

**Not handled.** Chrome's offer to sign in and turn on sync is not switched off:
no setting for it is configured here. Decline it, or sign in after you have
checked the bookmarks (step 8).

## Chrome policies

`flake.nix` turns off one kind of Chrome data collection (URL-keyed anonymized
data), the Privacy Sandbox (ad topics, site-suggested ads, ad measurement and
the Privacy Sandbox prompt), the welcome and promotional tabs, and Chrome's
own default browser prompt. These are Chrome *policies*, seven keys in total:

| Policy                                     | Value   |
|--------------------------------------------|---------|
| `UrlKeyedAnonymizedDataCollectionEnabled`  | `false` |
| `PrivacySandboxPromptEnabled`              | `false` |
| `PrivacySandboxAdTopicsEnabled`            | `false` |
| `PrivacySandboxSiteEnabledAdsEnabled`      | `false` |
| `PrivacySandboxAdMeasurementEnabled`       | `false` |
| `PromotionalTabsEnabled`                   | `false` |
| `DefaultBrowserSettingEnabled`             | `false` |

- `PromotionalTabsEnabled = false`: Chrome does not open the welcome page and
  the *What's New* page on the first start and after updates. Only the new tab
  page opens.
- `DefaultBrowserSettingEnabled = false`: Chrome never checks whether it is the
  default browser and never asks to become it. According to Google's policy
  description, Chrome also disables its own *Make default* button. The default
  browser is set by the apply instead (see step 6). If you ever need to change
  it, use *System Settings → Desktop & Dock → Default web browser*.

Chrome on macOS applies a policy only if macOS marks it as *managed*. The
usual preferences of a user, in `~/Library/Preferences`, are not managed,
so Chrome ignores them. That is why the apply writes the policies to
`/Library/Managed Preferences/com.google.Chrome.plist`, a file that only
root can change. Chrome reads it at startup.

What you see because of this:

- Chrome shows *Managed by your organization* in its menu and on
  `chrome://management`. Nobody manages your Mac; this is how Chrome
  reports any policy.
- `chrome://policy` lists the policies with the source *Platform*, the
  applies-to value *Machine* and the level *Mandatory*. After a change in
  `flake.nix`, apply and restart Chrome, or press *Reload policies* on that
  page.
- The matching switches in Chrome's settings are locked.

To change a policy, edit the list in `flake.nix` and apply. Removing a policy
from the list does not delete the file: delete it by hand with
`sudo rm "/Library/Managed Preferences/com.google.Chrome.plist"`.

The *Status* column of `chrome://policy` for these policies:

| Status       | Meaning                                                                                       |
|--------------|-----------------------------------------------------------------------------------------------|
| *OK*         | The policy is applied.                                                                        |
| *Deprecated* | The policy is still read and applied, but Google plans to remove it from Chrome. This is the normal status of the four `PrivacySandbox…` policies. Keep them until Chrome drops them, because without them the features they switch off may come back. |
| *Ignored*    | Chrome read the policy and did not apply it. Click the row to read the reason.                |

**Old values in `~/Library/Preferences`.** Chrome also reads policies from
`~/Library/Preferences/com.google.Chrome.plist`, so old values written there by
earlier versions of this configuration can show up on `chrome://policy` with an
error or a wrong status. On the Mac where the configuration was changed, remove
them: quit Chrome (⌘Q) and run

```sh
for k in MetricsReportingEnabled UrlKeyedAnonymizedDataCollectionEnabled \
  PrivacySandboxPromptEnabled PrivacySandboxAdTopicsEnabled \
  PrivacySandboxSiteEnabledAdsEnabled PrivacySandboxAdMeasurementEnabled; do
  defaults delete com.google.Chrome "$k" 2>/dev/null
done
```

A new Mac does not have these values.

## Update

**Packages and apps (Chrome, Zed, Claude Code, Neovim).** They come from
Nix and are updated only this way. Do it when you want new versions, for
example once a month:

1. Quit Chrome and Zed (⌘Q) so that the apps can be replaced.
2. Run:

   ```sh
   cd ~/Projects/github.com/aitym-personal/dotfiles
   nix flake update
   sudo darwin-rebuild switch --flake .#macbook
   ```

3. Open the apps again. Log out only if the update changed macOS settings.
   A restart of the Mac is not needed.
4. `nix flake update` changes `flake.lock`. Commit it through a pull request
   like any other change, so that a new Mac gets the same versions.

Terminal needs *App Management* for this (step 3 of the setup).

**macOS and Command Line Tools.** They are updated through *System Settings →
General → Software Update*. Check for updates after every macOS upgrade: the
upgrade may require new Command Line Tools (`xcode-select --install` does not
update tools that are already installed). Rosetta 2 is updated together with
macOS. Restart only when macOS asks for it. A macOS upgrade can break the
Nix shell setup. The Nix installer from step 4 repairs it automatically at
the next startup of the Mac; if `nix` is still missing, see Troubleshooting.

## Undo and clean up

```sh
# Go back to the previous configuration
sudo darwin-rebuild --rollback

# Delete old configurations and free disk space
sudo nix-collect-garbage -d
```

The rollback does not touch the files in `~/.config/dotfiles`. After
`nix-collect-garbage -d` there is nothing to roll back to, because the old
configurations are deleted.

## Use it for your own Mac

Feel free to fork this repository and use it as a starting point.
Replace `aitym-personal/dotfiles` with your repository and `macbook`
with your configuration name in the commands above. Then review
`flake.nix`, because it contains settings that are specific to me:

- the user name `aitym` (`system.primaryUser`, `users.users`,
  `home-manager.users`);
- the name and the email in `programs.git`, and the email in this README;
- the platform `aarch64-darwin`, which means Apple Silicon only;
- the apps in the Dock and the installed packages.

## Troubleshooting

**`nix: command not found`**
Right after step 4: open a new Terminal window. Later, after a macOS
upgrade: see "`nix` stopped working after a macOS upgrade" below. If only `sudo nix` fails, run
`sudo /nix/var/nix/profiles/default/bin/nix run …` with the same arguments.

**`Unexpected files in /etc, aborting activation`**
nix-darwin does not overwrite files it did not create. Typical names are
`/etc/bashrc`, `/etc/zprofile`, `/etc/zshenv`, `/etc/zshrc` and
`/etc/nix/nix.conf`. Rename
each file named in the error and apply again:

```sh
sudo mv /etc/<file> /etc/<file>.before-nix-darwin
```

**`nix` stopped working after a macOS upgrade**
An upgrade can replace the shell files that make `nix` available (for
example `/etc/zshrc`). The Nix installer from step 4 adds a startup service
(`systems.determinate.nix-installer.nix-hook`) that repairs this at every
startup of the Mac, so first restart the Mac once. If `nix` is still
missing, run the repair by hand and open a new Terminal window:

```sh
sudo /nix/nix-installer repair
```

Then apply the configuration again. If it stops with
`Unexpected files in /etc`, rename the files as in the entry above.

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
macOS protects this folder, so `ls` and `rm` fail. Allow your terminal in
*System Settings → Privacy & Security → Full Disk Access*, quit the terminal
completely (⌘Q) and open it again, then repeat the command.

**`permission denied when trying to update apps, aborting activation`**
macOS does not let your terminal change apps in `/Applications`. Allow it in
*System Settings → Privacy & Security → App Management* (step 3 of the
setup), quit the terminal completely (⌘Q) and open it again, then apply once
more:

```sh
sudo darwin-rebuild switch --flake github:aitym-personal/dotfiles#macbook
```

**Chrome starts without bookmarks**
The file `~/.config/dotfiles/bookmarks.html` was missing at step 6, or Chrome
had been opened before. See
[Import Chrome bookmarks again](#import-chrome-bookmarks-again).

**`Couldn't load public key /Users/aitym/.config/dotfiles/ssh_key`**
or **`fatal: failed to write commit object`**
The signing key is missing. Create or copy it as described in step 5 of the
setup, then apply the configuration again.

**Git uses a different name, email or key than `flake.nix`**
Settings in `~/.gitconfig` override the ones from `flake.nix`. See where a
value comes from with `git config --show-origin --get user.email`, then
move the file away and keep your settings in `flake.nix`:

```sh
mv ~/.gitconfig ~/.gitconfig.before-nix-darwin
```

**Claude Code in Zed asks to log in again**
Check that `~/.config/dotfiles/claude_oauth_token` exists, is not empty and
holds the token from `claude setup-token`. Open a new thread afterwards. The
token is valid for one year; create a new one when it expires (step 9).

**An MCP server shows an error in Zed**
Open the log with *zed: open log*.

## License

This project is licensed under the [MIT License](LICENSE).

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for details.
