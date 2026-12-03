#!/usr/bin/env bash
# Copy the dotfiles from home/ into $HOME. Files that would be overwritten are
# backed up first. Nothing in $HOME is deleted.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$REPO/home"
SECRETS_FILE="$HOME/.config/secrets/env"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

usage() {
  cat <<EOF
Usage: $(basename "$0") [-n] [-y] [-p]
  -n  dry run: only list what would change
  -y  install without asking
  -p  also install the packages from packages.txt and packages-aur.txt
EOF
}

DRY_RUN=0 ASSUME_YES=0 PACKAGES=0
while getopts "nyph" opt; do
  case $opt in
    n) DRY_RUN=1 ;;
    y) ASSUME_YES=1 ;;
    p) PACKAGES=1 ;;
    h) usage; exit 0 ;;
    *) usage; exit 1 ;;
  esac
done

command -v rsync >/dev/null || { echo "error: rsync is not installed" >&2; exit 1; }
[[ -d $SRC ]] || { echo "error: $SRC not found, run export.sh first" >&2; exit 1; }

changes=$(rsync -a --dry-run --itemize-changes "$SRC/" "$HOME/" | grep -v '^\.d' || true)
if [[ -z $changes ]]; then
  echo "Everything is up to date."
else
  echo "Changes to apply (> new or updated file, see 'man rsync' for --itemize-changes):"
  echo "$changes"
  if [[ $DRY_RUN -ne 1 ]]; then
    if [[ $ASSUME_YES -ne 1 ]]; then
      read -r -p "Install into $HOME? Overwritten files go to $BACKUP [y/N] " a
      [[ $a == [yYjJ]* ]] || { echo "Aborted."; exit 1; }
    fi
    rsync -a --backup --backup-dir="$BACKUP" "$SRC/" "$HOME/"
    echo "Installed."
    if [[ -d $BACKUP ]]; then echo "Backups of replaced files: $BACKUP"; fi
  fi
fi

# Clone git-based plugins (oh-my-zsh, zsh/vim plugins) that are missing.
if [[ -f $REPO/plugins.txt ]]; then
  while read -r path url; do
    [[ -z ${path:-} || -e $HOME/$path ]] && continue
    if [[ $DRY_RUN -eq 1 ]]; then
      echo "would clone: $url -> ~/$path"
    else
      if git clone -q --depth 1 "$url" "$HOME/$path"; then echo "cloned: ~/$path"; else echo "clone failed: $url" >&2; fi
    fi
  done <"$REPO/plugins.txt"
fi

if [[ $PACKAGES -eq 1 && $DRY_RUN -ne 1 ]]; then
  [[ -s $REPO/packages.txt ]] && sudo pacman -S --needed - <"$REPO/packages.txt"
  if [[ -s $REPO/packages-aur.txt ]]; then
    aur=$(command -v paru || command -v yay || true)
    if [[ -n $aur ]]; then
      "$aur" -S --needed - <"$REPO/packages-aur.txt"
    else
      echo "No AUR helper found, skipped packages-aur.txt" >&2
    fi
  fi
fi

if [[ ! -e $SECRETS_FILE && -f $REPO/secrets.env.example && $DRY_RUN -ne 1 ]]; then
  install -d -m 700 "$(dirname "$SECRETS_FILE")"
  install -m 600 "$REPO/secrets.env.example" "$SECRETS_FILE"
  echo "Created $SECRETS_FILE from the template. Fill in the values."
fi

if [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] && command -v hyprctl >/dev/null; then
  echo "Hyprland is running, reload with: hyprctl reload"
fi
