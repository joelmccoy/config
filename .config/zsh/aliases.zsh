alias k=kubectl
alias vim=nvim

# Open the tmux dev session (nvim, pi, lazygit) for a directory.
g() { tmux-dev "${1:-$PWD}"; }
