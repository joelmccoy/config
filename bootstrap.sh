#!/bin/bash
set -euo pipefail

if [[ $(uname -s) != Darwin || $(uname -m) != arm64 ]]; then
  printf 'This setup requires Apple Silicon macOS. Run from a native arm64 terminal.\n' >&2
  exit 1
fi

# Keep the executable at the same path used by the scheduled update job.
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Homebrew's installer handles its prerequisites, including Command Line Tools.
# macOS may require administrator authorization for the initial installation.
if [[ ! -x /opt/homebrew/bin/brew ]]; then
  curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh -o "$tmp/homebrew.sh"
  NONINTERACTIVE=1 /bin/bash "$tmp/homebrew.sh"
fi

# The official installer keeps an existing equal-or-newer release.
curl -fsSL https://mise.run -o "$tmp/mise.sh"
MISE_INSTALL_PATH="$HOME/.local/bin/mise" /bin/sh "$tmp/mise.sh"

mkdir -p "$HOME/Library/Logs"
"$HOME/.local/bin/mise" bootstrap \
  --from https://github.com/joelmccoy/config.git \
  --from-dir "$HOME/.dotfiles" \
  --config-dir .config/mise \
  --yes "$@"
