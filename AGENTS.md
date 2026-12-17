# AGENTS.md

Guidance for LLM agents maintaining this repository.

## What this repo is

Personal scripts and configuration that bootstrap a clean macOS install: macOS
defaults, Homebrew packages, symlinked shell dotfiles, application preferences
and language tooling. It is a working setup for one user on Apple silicon, not a
general-purpose framework.

The repo is expected to live at `~/Projects/dotfiles`. Most scripts hardcode
that path.

## Layout

- `bootstrap.sh`: runs the setup scripts in order (see `README.md`).
- `install_brew.sh`: installs Homebrew; run once before `bootstrap.sh`.
- `directories.sh`: creates `~/.ssh` and personal working directories.
- `macos.sh`: `defaults write` settings; prompts for a hostname.
- `brew.sh`: formulae, casks and fonts.
- `mas.sh`: App Store apps by ID; run manually after signing in.
- `dotfiles.sh`: backs up existing files to `~/.dotfiles_backup`, then symlinks
  `dotfiles/*` to `~`. Files under `dotfiles/.config/` are linked individually
  at the same relative path in `~/.config`, including subdirectories.
- `preferences.sh`: sources every `preferences/*.sh`.
- `uv.sh`, `node.sh`, `go.sh`: global Python, npm and Go tools.
- `templates.sh`: copies `templates/.*` to `~` only if absent. These hold local
  secrets and are never symlinked.
- `claude.sh`, `containers.sh`: optional installers, not run by
  `bootstrap.sh`.
- `dotfiles/`: shell, git, editor and tool config symlinked into `~`.
- `applications/firefox/`: `user.js` and `userChrome.css`, symlinked into the
  default profile by `preferences/firefox.sh`.

Shell start-up: `.zshrc` and `.bash_profile` source `.functions`, `.path`,
`.exports`, `.aliases`, then the untracked `~/.extra`. `.functions` must load
first because `.path` uses `pathprepend`/`pathappend`.

## Conventions

- Top-level scripts use `#!/usr/bin/env bash`, print `<name> starting.` and
  `<name> complete.`, and are executable.
- Files in `preferences/` are sourced, not executed. They start with a `#####`
  banner naming the app and must not call `exit`.
- Guard optional tools with `if [[ -f $(command -v tool) ]]`.
- Make scripts safe to re-run: check before creating, use `--skip-existing`,
  `mkdir -p`, `ln -f -s`, and so on.
- Package lists are one item per line, alphabetical. Keep packages that are not
  needed immediately as commented-out lines under the existing "not immediately
  needed" heading rather than deleting them.
- Quote paths. Where a `shellcheck disable` is needed, add it on the line above
  with the specific code.
- Formatting follows `dotfiles/.editorconfig`: UTF-8, LF, 2-space indent (4 in
  existing shell scripts), final newline, no trailing whitespace. Markdown is
  wrapped at 80 columns (`dotfiles/.prettierrc`).
- Commits use Conventional Commits (`feat:`, `fix:`, `chore:`), lower case,
  subject of 50 characters or fewer.

## Secrets and personal data

- Never commit credentials, tokens, hostnames, email addresses or SSH keys. Put
  them in `templates/` as commented placeholders; the real values live in
  untracked files such as `~/.extra`, `~/.gitconfig.custom` and `~/.pypirc`.
- `gitleaks` runs in the pre-commit hook. Do not bypass it.

## Verification

```sh
make lint
```

This runs shellcheck on `*.sh` and `preferences/*.sh`, pymarkdownlnt on
Markdown and yamllint on YAML. CI (`.github/workflows/lint.yml`) runs the same
target on push. `lefthook.yml` runs these on staged files plus gitleaks and a
trailing-newline check.

Shellcheck does not cover dotfiles without a `.sh` extension (`.zshrc`,
`.functions`, `.aliases` and so on). For changes to bash-compatible files, run
`uvx --from shellcheck-py shellcheck --shell=bash <file>` manually. Check zsh
syntax with `zsh -n dotfiles/.zshrc`.

## Safety

These scripts change the live machine. Unless the user asks:

- Do not run `bootstrap.sh`, `macos.sh`, `brew.sh`, `dotfiles.sh`,
  `preferences.sh`, `mas.sh` or the language tool installers. They call `sudo`,
  prompt interactively, overwrite files in `~` and install software.
- Do not install or uninstall Homebrew packages; edit `brew.sh` instead.
- Because `~` symlinks into this repo, editing a file in `dotfiles/` changes the
  live shell immediately. Keep edits syntactically valid.
- Verify `defaults write` keys against the current macOS version before adding
  them; many keys are silently ignored on newer releases.
