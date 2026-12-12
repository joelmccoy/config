#!/bin/bash
# Pull main, apply and upgrade everything, then publish the refreshed Neovim lockfile.
# The scheduled job runs this unattended. Each step runs even when an earlier one
# fails, and the script exits non-zero if any step failed. When the checkout
# cannot be synced safely (wrong branch, local changes, diverged history), it
# upgrades from the local config and leaves git alone instead of stashing or
# overwriting anything.
set -uo pipefail

# launchd starts the job with a PATH that omits the mise install directory.
export PATH="$HOME/.local/bin:$PATH"

repo="$HOME/.dotfiles"
lockfile=.config/nvim/lazy-lock.json
cd "$repo" || exit 1

failures=()
fail() {
  printf 'update: %s\n' "$1" >&2
  failures+=("$1")
}

# T3 Code rewrites its keybindings file with every default binding, so local
# edits to it do not block a sync. A pull that changes it still fails safely.
app_written=(':!.t3/userdata/keybindings.json')

sync_main() {
  local branch
  branch=$(git symbolic-ref --short HEAD) || return 1
  if [[ $branch != main ]]; then
    printf '%s is on %s, not main\n' "$repo" "$branch" >&2
    return 1
  fi
  if [[ -n $(git status --porcelain -- . "${app_written[@]}") ]]; then
    printf '%s has uncommitted changes:\n%s\n' "$repo" "$(git status --short -- . "${app_written[@]}")" >&2
    return 1
  fi
  git fetch --quiet origin main || return 1
  # Publish lockfile commits left behind by an earlier run whose push failed.
  if [[ -n $(git rev-list origin/main..HEAD) ]]; then
    if ! git merge-base --is-ancestor origin/main HEAD; then
      if ! git rebase --quiet origin/main; then
        git rebase --abort
        return 1
      fi
    fi
    git push --quiet origin HEAD:main || return 1
  fi
  git merge --quiet --ff-only origin/main
}

# `--update` also fast-forwards the checkout that the global config links into,
# so it is only safe after a clean sync.
bootstrap=(mise bootstrap --upgrade --yes)
synced=false
if sync_main; then
  synced=true
  bootstrap+=(--update)
else
  fail 'skipped git sync and the Neovim update; upgrading from the local config'
fi

# Packages that need sudo cannot install without a TTY. When bootstrap fails,
# retry without system packages so tools and dotfiles still converge.
if ! "${bootstrap[@]}"; then
  fail 'mise bootstrap failed; retrying without system packages'
  "${bootstrap[@]}" --skip packages || fail 'mise bootstrap --skip packages failed'
fi

# The Neovim update rewrites the lockfile, which would leave an unsynced
# checkout dirty and block later syncs, so it runs only after a clean sync.
if [[ $synced == true ]]; then
  if ! mise run update-neovim; then
    git restore -- "$lockfile"
    fail 'neovim plugin update failed'
  elif [[ -n $(git status --porcelain -- "$lockfile") ]]; then
    if git commit --quiet -m "chore: update neovim plugins" -- "$lockfile"; then
      git push --quiet origin HEAD:main || fail 'lockfile push failed; the next run retries it'
    else
      fail 'lockfile commit failed'
    fi
  fi
fi

if ((${#failures[@]})); then
  printf 'update finished with %d problem(s):\n' "${#failures[@]}" >&2
  printf '  - %s\n' "${failures[@]}" >&2
  exit 1
fi
