# Project workflow helpers.
function _project_find() {
  local root
  local roots=$DOTFILES_PROJECT_ROOTS
  [[ -n $roots ]] || roots=$HOME/Documents/Projects
  for root in $roots; do
    [[ -d $root ]] || continue
    find $root -maxdepth 3 -type d -name .git -prune -print 2>/dev/null | sed 's#/.git$##'
  done
}
function proj() {
  emulate -L zsh
  local selected name
  if (( $# )); then selected=$1
  elif command -v fzf >/dev/null 2>&1; then selected=$(_project_find | fzf --height=60% --layout=reverse --border --prompt='Project > ')
  else selected=$(_project_find | head -n 1)
  fi
  [[ -n $selected && -d $selected ]] || return 1
  selected=${selected:A}
  name=$(basename $selected | tr -cs '[:alnum:]_.-' '-')
  if (( $+functions[_dots_workspace] && $+commands[tmux] )); then
    if ! command tmux has-session -t "=$name" 2>/dev/null; then
      name="project-${${selected:t}//[^a-zA-Z0-9_-]/-}-$(print -rn -- "$selected" | cksum | cut -d' ' -f1)"
    fi
    _dots_workspace "$name" "$selected"
    return $?
  fi
  if [[ -n $TMUX ]]; then
    if tmux has-session -t =$name 2>/dev/null; then tmux switch-client -t =$name
    else tmux new-session -d -s $name -c $selected; tmux switch-client -t =$name; fi
  elif command -v tmux >/dev/null 2>&1; then tmux new-session -A -s $name -c $selected
  else builtin cd -- $selected
  fi
}
function wt() {
  emulate -L zsh
  local action=$1
  (( $# )) && shift
  case $action in
    list) git worktree list ;;
    new) local branch=$1; [[ -n $branch ]] || { print -u2 'Usage: wt new BRANCH [PATH]'; return 2; }; local base=$(git rev-parse --show-toplevel) || return; local path=$2; [[ -n $path ]] || path=$base-$branch; git worktree add -b $branch $path ;;
    remove) local path=$1; [[ -n $path ]] || { print -u2 'Usage: wt remove PATH'; return 2; }; git worktree remove $path ;;
    prune) git worktree prune ;;
    *) print -rl -- 'Usage: wt list' '       wt new BRANCH [PATH]' '       wt remove PATH' '       wt prune'; return 2;;
  esac
}
function task() {
  emulate -L zsh
  local action=$1
  (( $# )) && shift
  local cmd root start elapsed rc
  root=$(git rev-parse --show-toplevel 2>/dev/null) || root=$PWD
  case $action in
    test) if [[ -f $root/pyproject.toml ]]; then cmd='python -m pytest'; elif [[ -f $root/package.json ]]; then cmd='npm test'; elif [[ -f $root/Cargo.toml ]]; then cmd='cargo test'; elif [[ -f $root/go.mod ]]; then cmd='go test ./...'; else print -u2 'No test task detected'; return 2; fi;;
    format) if [[ -f $root/pyproject.toml ]]; then cmd='ruff format .'; elif [[ -f $root/package.json ]]; then cmd='npm run format'; elif [[ -f $root/Cargo.toml ]]; then cmd='cargo fmt'; else print -u2 'No format task detected'; return 2; fi;;
    lint) if [[ -f $root/pyproject.toml ]]; then cmd='ruff check .'; elif [[ -f $root/package.json ]]; then cmd='npm run lint'; elif [[ -f $root/Cargo.toml ]]; then cmd='cargo clippy'; else print -u2 'No lint task detected'; return 2; fi;;
    run) cmd="$*"; [[ -n $cmd ]] || { print -u2 'Usage: task run COMMAND'; return 2; };;
    *) print -rl -- 'Usage: task test' '       task format' '       task lint' '       task run COMMAND'; return 2;;
  esac
  print -r -- "task: $cmd"
  start=$SECONDS
  if [[ $action == run ]]; then
    ( "$@" )
  else
    ( builtin cd -- "$root" && ${=cmd} "$@" )
  fi
  rc=$?
  elapsed=$(( SECONDS - start ))
  print "task: exit $rc (${elapsed}s)"
  if (( elapsed >= 15 && $+commands[terminal-notifier] )); then
    terminal-notifier -title 'Task finished' -message "$action: exit $rc" >/dev/null 2>&1 || true
  fi
  return $rc
}

function whereami() {
  emulate -L zsh
  local root session window pane branch
  root=$(git rev-parse --show-toplevel 2>/dev/null || print -r -- $PWD)
  branch=$(git branch --show-current 2>/dev/null || print -r -- '-')
  print -P '%F{blue}LOCATION%f  %B%~%b'
  print -P "  project  %F{cyan}$root%f"
  print -P "  branch   %F{magenta}$branch%f"
  if [[ -n $TMUX ]]; then
    session=$(tmux display-message -p '#S'); window=$(tmux display-message -p '#W'); pane=$(tmux display-message -p '#P')
    print -P "  tmux     %F{green}$session / $window / pane $pane%f"
  else
    print -P '  tmux     %F{yellow}outside tmux%f'
  fi
  print -P '  help     %F{yellow}guide%f  or  %F{yellow}dothelp project%f'
}

function guide() {
  emulate -L zsh
  local query=$* choice
  local -a items
  items=(
    'whereami|当前位置 · Show directory, project, branch and tmux context'
    'Tab|补全 · Zsh suggestions; Right accepts at end of line'
    'Ctrl-A Space|分屏 · tmux window and pane menu'
    'Space e|找文件 · Neovim find files'
    'Space /|搜索 · Neovim search project'
    'Yazi g v|最近目录 · Visited folders'
    'proj|Choose a project and open its tmux session'
    'wt list|List Git worktrees'
    'wt new BRANCH|Create an isolated Git worktree'
    'task test|测试 · Run the detected test command'
    'task format|Format the current project'
    'task lint|Run the current project linter'
    'task run COMMAND|Run a project command'
    'Ctrl-A n/e/i/o|Move between tmux panes'
    'Ctrl-A s|Choose a tmux session'
    'Ctrl-A Ctrl-S|Open the floating session picker'
    'Ctrl-A S|Save the tmux session'
    'Space|Open the Neovim action menu'
    'Space h|Search Neovim keymaps'
    'help|Open the dotfiles help menu'
    'Yazi g|Open navigation choices'
    'Yazi g Space|Jump to a path'
    'Ctrl-R|Search shell history'
  )
  if command -v fzf >/dev/null 2>&1 && [[ -t 1 && -t 0 ]]; then
    choice=$(print -rl -- $items | tr '|' '\t' | fzf --height=75% --layout=reverse --border=rounded --tabstop=20 --prompt='Search › ' --header='↑↓ Select   Enter Show only   Esc Back' --query="$query") || return 0
    [[ -n $choice ]] && print -r -- $choice
  else
    print -rl -- $items | awk -F '|' -v q="$query" 'index(tolower($0),tolower(q)){printf "%-20s %s\n", $1,$2}'
  fi
}
