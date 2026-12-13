# AGENTS.md

Personal macOS configuration (nix-darwin, Home Manager, flakes). The structure
and the rules of the configuration are in [README.md](README.md) ("How it
works"); branches, commits and pull requests are in
[CONTRIBUTING.md](CONTRIBUTING.md). Read both before changing anything. This
file holds only rules that do not depend on the current settings: do not edit
it when you add or change a setting.

## Rules

- Follow the existing structure: look at how a similar setting is done and do
  the same. Personal values are read from `identity.nix`, never repeated.
- No comments in `.nix` files.
- Do not list settings in the documentation. Update it only when a workflow or
  a mechanism changes.
- Never read, print or commit the personal files outside the repository.
- Look up option names with the available tools instead of guessing them.
- Check every change before you finish: a new file must be added to git so that
  Nix sees it, then evaluate the flake without building it and check the syntax
  of any script you changed.
- Never apply the configuration to the system yourself: it needs sudo. Say that
  the user must apply it.
- Never commit, push or open a pull request unless asked.

## After every change

When you finish a request that changed files, end your answer with:

- **Issue:** a short title for the issue that describes the change;
- **Commit message:** one line in the format from CONTRIBUTING.md.

Choose the type by the effect of the change, not by the files it touches. If
the request is only a question, give neither.
