[[ -o interactive ]] && source "$ZDOTDIR/herdr-agent.zsh"

# Use the local UI only with the matching Homebrew release.
if [[ -o interactive ]]; then
  herdr() {
    local client=$HOME/.local/libexec/herdr-hints/0.9.5/herdr
    if [[ ${DOTFILES_HERDR_HINTS:-1} != 0 && -x $client &&
          ${commands[herdr]:A} == /opt/homebrew/Cellar/herdr/0.9.5/bin/herdr ]]; then
      "$client" "$@"
    else
      command herdr "$@"
    fi
  }
fi

herdr-auto() {
  emulate -L zsh
  local dir=${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles
  case $1 in
    off) mkdir -p "$dir" && touch "$dir/no-herdr" ;;
    on) [[ ! -f $dir/no-herdr ]] || unlink "$dir/no-herdr" ;;
    *) print "$(_dot_text 'Usage: herdr-auto on|off' '用法：herdr-auto on|off')"; return 2 ;;
  esac
}

() {
  emulate -L zsh
  [[ -o interactive && -o zle && -t 0 && -t 1 && -z $ZSH_EXECUTION_STRING ]] || return 0
  [[ -z $HERDR_ENV$HERDR_PANE_ID$HERDR_ACTIVE_PANE_ID$NVIM$VIMRUNTIME$SSH_CONNECTION$SSH_TTY$STY$CI$YAZI_ID$INSIDE_EMACS ]] || return 0
  # Orca also starts subprocesses whose TERM_PROGRAM can differ from the host.
  [[ -z $ORCA_TERMINAL_HANDLE$ORCA_PANE_KEY$ORCA_AGENT_SESSION_ID$ORCA_STRUCTURED_SESSION ]] || return 0
  [[ -z $VSCODE_PID$VSCODE_INJECTION$JETBRAINS_IDE$CODEX_THREAD_ID$CODEX_SANDBOX$CLAUDECODE$CURSOR_AGENT$AGENT$AI_AGENT ]] || return 0
  [[ $TERM != (dumb|linux|screen*) && $TERM_PROGRAM != (Orca|orca|vscode|JetBrains*|WarpTerminalAgent) && $TERMINAL_EMULATOR != JetBrains* ]] || return 0
  [[ ${DOTFILES_HERDR_MODE:-auto} == auto ]] || return 0
  [[ ! -e ${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/no-herdr ]] || return 0
  (( $+commands[herdr] )) || return 0
  herdr && exit 0
  _dot_text 'Herdr unavailable, continuing in Zsh.' 'Herdr 不可用，已进入 Zsh。' >&2
}
