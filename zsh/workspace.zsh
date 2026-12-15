tmux-auto() {
  emulate -L zsh
  local dir=${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles
  case $1 in
    off) mkdir -p "$dir" && touch "$dir/no-tmux" ;;
    on) [[ ! -f $dir/no-tmux ]] || unlink "$dir/no-tmux" ;;
    *) print 'Usage: tmux-auto on|off'; return 2 ;;
  esac
}

_dots_workspace() {
  emulate -L zsh
  local base=$1 cwd=$2 view="dotview-$$-$RANDOM" target op=attach-session
  local line name group attached activity latest=-1 busy=0
  local -a rows
  rows=("${(@f)$(command tmux list-sessions -F '#{session_name}|#{session_group}|#{session_attached}|#{session_activity}' 2>/dev/null)}")
  if [[ -z $base ]]; then
    base=main
    for line in "$rows[@]"; do
      IFS='|' read -r name group attached activity <<< "$line"
      [[ -n $name && $name != *[^a-zA-Z0-9_-]* ]] || continue
      [[ $name == main || $name == dotview-* || $name == project-* ]] || continue
      if (( activity > latest )); then
        latest=$activity
        base=${group:-$name}
      fi
    done
  fi
  [[ $base == [a-zA-Z0-9_]* && $base != *[^a-zA-Z0-9_-]* ]] || return 1
  [[ -n $TMUX ]] && op=switch-client
  if ! command tmux has-session -t "=$base" 2>/dev/null; then
    command tmux new-session -d -s "$base" -c "$cwd" || return 1
  fi
  for line in "$rows[@]"; do
    IFS='|' read -r name group attached activity <<< "$line"
    [[ $name == "$base" || $group == "$base" ]] && (( attached > 0 )) && busy=1
  done
  target=$base
  if (( busy )); then
    target=$(command tmux new-session -dP -F '#{session_id}' -s "$view" -t "$base") || return 1
    command tmux new-window -t "$target:" -c "$cwd" || return 1
    command tmux set-hook -t "$target" 'client-detached[875]' "run-shell 'sh "$ZDOTDIR/view-detach.sh" $view $base'" || return 1
    command tmux "$op" -t "$target"
  else
    target=$(command tmux display-message -p -t "$base:" '#{session_id}') || return 1
    command tmux "$op" -t "$target"
  fi
}

() {
  emulate -L zsh
  [[ -o interactive && -o zle && -t 0 && -t 1 && -z $ZSH_EXECUTION_STRING ]] || return 0
  [[ -z $TMUX$NVIM$VIMRUNTIME$SSH_CONNECTION$SSH_TTY$STY$CI$YAZI_ID$INSIDE_EMACS ]] || return 0
  [[ -z $VSCODE_PID$VSCODE_INJECTION$JETBRAINS_IDE$CODEX_THREAD_ID$CODEX_SANDBOX$CLAUDECODE$CURSOR_AGENT$AGENT$AI_AGENT ]] || return 0
  [[ $TERM != (dumb|linux|screen*|tmux*) && $TERM_PROGRAM != (vscode|JetBrains*|WarpTerminalAgent) && $TERMINAL_EMULATOR != JetBrains* ]] || return 0
  [[ ${DOTFILES_TMUX_MODE:-auto} == auto && ${DOTFILES_TMUX_AUTO:-1} != 0 ]] || return 0
  [[ ! -e ${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/no-tmux ]] || return 0
  (( $+commands[tmux] )) || return 0
  _dots_workspace '' "$PWD" && exit 0
  print -u2 'tmux unavailable; continuing in Zsh.'
}
