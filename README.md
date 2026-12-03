# dotfiles

Config files from my CachyOS + Hyprland machine. `home/` mirrors `$HOME`.

## Export (machine to repo)

```sh
./export.sh       # copy, scan, then ask to commit and push
./export.sh -n    # dry run, show what would change
```

Only paths listed in [dotfiles.list](dotfiles.list) get copied. Patterns in [dotfiles.exclude](dotfiles.exclude) (logs, backups, caches) get skipped. Files deleted from the list or from `$HOME` disappear from `home/` on the next export.

Before anything reaches the repo, the script stops if any of these checks fail:

1. `gitleaks` finds a secret (requires `sudo pacman -S gitleaks`).
2. A value from `~/.config/secrets/env` shows up in an exported file.
3. A known token format turns up (GitHub, GitLab, New Relic, AWS, OpenAI, Slack, private keys).

False positives from gitleaks go into `.gitleaksignore` (fingerprint per line) or get an inline `gitleaks:allow` comment.

## Install (repo to machine)

```sh
./install.sh -n   # dry run
./install.sh      # copy home/ into $HOME, ask first
./install.sh -p   # same, plus install packages
```

Files that get overwritten are saved to `~/.dotfiles-backup/<timestamp>/`. Nothing in `$HOME` gets deleted. If `~/.config/secrets/env` is missing, it gets created from [secrets.env.example](secrets.env.example) and needs to be filled in by hand.

Plugins that are git checkouts (oh-my-zsh, its custom plugins and themes, vim packages) are not copied. `export.sh` writes their paths and URLs to [plugins.txt](plugins.txt), and `install.sh` clones any that are missing.

`export.sh` also writes the explicitly installed packages to [packages.txt](packages.txt) (repos) and [packages-aur.txt](packages-aur.txt) (AUR). `./install.sh -p` installs them with pacman and paru or yay.

## Secrets

Tokens and credentials live in `~/.config/secrets/env` (mode 600), which `.zshrc` sources. That file is never exported. `export.sh` regenerates `secrets.env.example` with the variable names only.

`.gitconfig` is not exported because it contains my work email.
