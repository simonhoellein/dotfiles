#!/usr/bin/env bash
# Copy the allowlisted dotfiles from $HOME into home/, scan them for secrets,
# then offer to commit and push.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIST="$REPO/dotfiles.list"
EXCLUDE="$REPO/dotfiles.exclude"
DEST="$REPO/home"
SECRETS_FILE="${SECRETS_FILE:-$HOME/.config/secrets/env}"

usage() {
  cat <<EOF
Usage: $(basename "$0") [-n] [-y]
  -n  dry run: show what would change, leave the repo untouched
  -y  commit and push without asking
EOF
}

DRY_RUN=0 ASSUME_YES=0
while getopts "nyh" opt; do
  case $opt in
    n) DRY_RUN=1 ;;
    y) ASSUME_YES=1 ;;
    h) usage; exit 0 ;;
    *) usage; exit 1 ;;
  esac
done

die() { echo "error: $*" >&2; exit 1; }
ask() { [[ $ASSUME_YES -eq 1 ]] && return 0; read -r -p "$1 [y/N] " a; [[ $a == [yYjJ]* ]]; }

command -v rsync >/dev/null || die "rsync is not installed"
command -v gitleaks >/dev/null || die "gitleaks is not installed (sudo pacman -S gitleaks)"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
# Everything below $SCAN gets checked for secrets: home/ mirrors $HOME,
# meta/ holds the generated plugin and package lists.
SCAN="$WORK/scan"
STAGE="$SCAN/home"
META="$SCAN/meta"
mkdir -p "$STAGE" "$META"

# Resolve the allowlist, skipping comments and paths missing on this machine.
FILES="$WORK/files"
: >"$FILES"
while IFS= read -r line; do
  line="${line%%#*}"; line="${line%"${line##*[![:space:]]}"}"
  [[ -z $line ]] && continue
  if [[ -e "$HOME/$line" ]]; then
    echo "$line" >>"$FILES"
  else
    echo "skip (not found): ~/$line"
  fi
done <"$LIST"

rsync -a -r --files-from="$FILES" --exclude-from="$EXCLUDE" "$HOME/" "$STAGE/"

# Git-cloned plugins are recorded as "<path> <url>" instead of being copied.
# Parents come before children so install.sh can clone them in order.
for dir in "$HOME/.oh-my-zsh" "$HOME"/.oh-my-zsh/custom/{plugins,themes}/* "$HOME"/.vim/pack/*/{start,opt}/*; do
  [[ -d $dir/.git ]] || continue
  url=$(git -C "$dir" remote get-url origin 2>/dev/null) || continue
  echo "${dir#"$HOME/"} $(sed -E 's#://[^/@]+@#://#' <<<"$url")"
done >"$META/plugins.txt"

# --- Secret checks: all of them must pass before anything reaches the repo ---
leak=0
show_hits() { sed -E "s|^$STAGE/|  ~/|; s|^$META/|  |"; }

echo "Running gitleaks..."
if gitleaks dir --help >/dev/null 2>&1; then
  (cd "$SCAN" && gitleaks dir . --no-banner --redact -i "$REPO") || leak=1
else
  (cd "$SCAN" && gitleaks detect --no-git --source . --no-banner --redact -i "$REPO") || leak=1
fi

# Every value from the secrets file must be absent from the export.
if [[ -r $SECRETS_FILE ]]; then
  VALUES="$WORK/values"
  sed -nE 's/^[[:space:]]*#?[[:space:]]*(export[[:space:]]+)?[A-Za-z_][A-Za-z0-9_]*=//p' "$SECRETS_FILE" \
    | sed -E "s/^[\"']//; s/[\"'][[:space:]]*(#.*)?$//" \
    | awk 'length($0) >= 8' >"$VALUES"
  if [[ -s $VALUES ]]; then
    hits=$(grep -rlF -f "$VALUES" "$SCAN" || true)
    if [[ -n $hits ]]; then
      echo "Values from $SECRETS_FILE found in:" >&2
      show_hits <<<"$hits" >&2
      leak=1
    fi
  fi
fi

# High-confidence token formats, as a backstop for things gitleaks may miss.
pattern='-----BEGIN [A-Z ]*PRIVATE KEY-----|gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{40,}|glpat-[A-Za-z0-9_-]{20}|NRAK-[A-Z0-9]{27}|xox[abpr]-[A-Za-z0-9-]{10,}|AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9_-]{32,}'
hits=$(grep -rlE -e "$pattern" "$SCAN" || true)
if [[ -n $hits ]]; then
  echo "Token-like strings found in:" >&2
  show_hits <<<"$hits" >&2
  leak=1
fi

[[ $leak -eq 0 ]] || die "possible secrets found, nothing was written. Move them to $SECRETS_FILE or drop the file from dotfiles.list."
echo "Secret checks passed."

# Template listing the variable names (never the values) install.sh needs.
EXAMPLE="$WORK/secrets.env.example"
if [[ -r $SECRETS_FILE ]]; then
  {
    echo "# Copy to ~/.config/secrets/env (chmod 600) and fill in the values."
    sed -nE 's/^[[:space:]]*(#?)[[:space:]]*(export[[:space:]]+)?([A-Za-z_][A-Za-z0-9_]*)=.*/\1export \3=/p' "$SECRETS_FILE"
  } >"$EXAMPLE"
fi

if [[ $DRY_RUN -eq 1 ]]; then
  echo; echo "Dry run, changes compared to home/:"
  rsync -a -r --delete --dry-run --itemize-changes "$STAGE/" "$DEST/" | grep -v '^\.d' || echo "  (none)"
  for f in "$META"/*; do
    cmp -s "$f" "$REPO/${f##*/}" || echo "changed: ${f##*/}"
  done
  exit 0
fi

rsync -a -r --delete "$STAGE/" "$DEST/"
cp "$META"/* "$REPO/"
[[ -f $EXAMPLE ]] && cp "$EXAMPLE" "$REPO/secrets.env.example"

cd "$REPO"
git add -A home ./*.txt secrets.env.example 2>/dev/null || git add -A home
if git diff --cached --quiet; then
  echo "No changes."
  exit 0
fi

echo
git --no-pager diff --cached --stat
echo
if ask "Commit these changes?"; then
  git commit -q -m "Update dotfiles ($(date +%F))"
  git --no-pager log --oneline -1
  if ask "Push to $(git rev-parse --abbrev-ref '@{u}' 2>/dev/null || echo origin)?"; then
    git push
  fi
else
  echo "Changes are staged but not committed."
fi
