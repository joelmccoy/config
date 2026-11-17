bindkey -v
KEYTIMEOUT=1

autoload -Uz add-zle-hook-widget add-zsh-hook

_zsh_vi_cursor() {
  if [[ ${KEYMAP:-viins} == vicmd ]]; then
    printf '\e[1 q'
  else
    printf '\e[5 q'
  fi
}

_zsh_insert_cursor() {
  printf '\e[5 q'
}

_zsh_vi_line_init() {
  zle -K viins
  _zsh_insert_cursor
}

add-zle-hook-widget keymap-select _zsh_vi_cursor
add-zle-hook-widget line-init _zsh_vi_line_init
add-zsh-hook preexec _zsh_insert_cursor
