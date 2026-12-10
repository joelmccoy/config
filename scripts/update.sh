#!/bin/bash
# Pull main, apply and upgrade everything, then publish the refreshed Neovim lockfile.
# The scheduled job runs this unattended, so it refuses to run on a checkout it
# cannot fast-forward instead of stashing or overwriting anything.
set -euo pipefail

# launchd starts the job with a PATH that omits the mise install directory.
export PATH="$HOME/.local/bin:$PATH"

repo="$HOME/.dotfiles"
lockfile=.config/nvim/lazy-lock.json
cd "$repo"

branch=$(git symbolic-ref --short HEAD)
if [[ $branch != main ]]; then
  printf 'Skipping update: %s is on %s, not main.\n' "$repo" "$branch" >&2
  exit 1
fi

# T3 Code rewrites its keybindings file with every default binding, so local
# edits to it do not block an update. A pull that changes it still fails safely.
app_written=(':!.t3/userdata/keybindings.json')
if [[ -n $(git status --porcelain -- . "${app_written[@]}") ]]; then
  printf 'Skipping update: %s has uncommitted changes:\n%s\n' "$repo" "$(git status --short -- . "${app_written[@]}")" >&2
  exit 1
fi

git fetch --quiet origin main
# Publish lockfile commits left behind by an earlier run whose push failed.
if [[ -n $(git rev-list origin/main..HEAD) ]]; then
  git merge-base --is-ancestor origin/main HEAD || git rebase --quiet origin/main
  git push --quiet origin HEAD:main
fi
git merge --quiet --ff-only origin/main

mise bootstrap --update --upgrade --yes
mise run update-neovim

if [[ -n $(git status --porcelain -- "$lockfile") ]]; then
  git commit --quiet -m "chore: update neovim plugins" -- "$lockfile"
  git push --quiet origin HEAD:main
fi
