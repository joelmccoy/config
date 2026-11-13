#!/bin/bash
set -euo pipefail

# Mise protects regular files; also preserve symlinks owned by another setup.
# Read resolved entries so mappings, sources, and environments stay in mise.
conflicts=$(mise dot status --json | /opt/homebrew/bin/jq -r '
  .files[]
  | select(.mode == "symlink" and .state == "differs")
  | "\(.target): \(.reason // "existing destination differs")"
')

if [[ -n "$conflicts" ]]; then
  printf 'Conflicting dotfiles:\n%s\nResolve these paths and rerun bootstrap.\n' "$conflicts" >&2
  exit 1
fi
