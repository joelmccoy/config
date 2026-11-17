# Homebrew packages and the mise executable must be available before activation.
typeset -U path PATH
path=("$HOME/.local/bin" /opt/homebrew/bin /opt/homebrew/sbin $path)
export PATH
export K9S_CONFIG_DIR="$HOME/.config/k9s"
export EDITOR=nvim
export VISUAL=nvim
export KUBE_EDITOR=nvim
export GH_TELEMETRY=disabled

if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi

source "$HOME/.config/zsh/aliases.zsh"
source "$HOME/.config/zsh/keybindings.zsh"

# Initialize completion before fzf's shell integration.
fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
autoload -Uz compinit
compinit

if (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi

if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh --cmd cd)"
fi

if [[ -r /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# Atuin integrates with autosuggestions and owns history-search bindings.
# Load it after fzf and zsh-autosuggestions.
if (( $+commands[atuin] )); then
  eval "$(atuin init zsh)"
fi

if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

# Herdr sets HERDR_ENV for shells it starts. Enter it only from Ghostty's
# top-level interactive shell, and let that shell survive if Herdr exits.
if [[ -o interactive && ${TERM_PROGRAM:-} == ghostty && -z ${HERDR_ENV:-} ]] && (( $+commands[herdr] )); then
  herdr
fi

# Syntax highlighting must follow other ZLE widgets and shell integrations.
if [[ -r /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
