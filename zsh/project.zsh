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
# The same project may be registered in Orca as both a folder and a worktree.
_orca_local_projects() {
  emulate -L zsh
  local cli=$ORCA_CLI_COMMAND data dir
  if [[ -z $cli ]]; then
    if [[ -n $ORCA_DEV_REPO_ROOT ]]; then cli=orca-dev
    elif [[ $OSTYPE == linux* ]]; then cli=orca-ide
    else cli=orca
    fi
  fi
  data=$(command "$cli" worktree list --environment local --limit 500 --json) || {
    _dot_text 'Orca local workspace list unavailable.' '无法读取 Orca 本地工作区列表。' >&2
    return 1
  }
  local -A seen
  while IFS= read -r dir; do
    [[ -d $dir ]] || continue
    dir=${dir:A}
    [[ -z ${seen[$dir]} ]] || continue
    seen[$dir]=1
    print -r -- "$dir"
  done < <(jq -r '.result.worktrees[] | select(.hostId == "local" and .isArchived != true)
    | .path | strings | select(startswith("/") and (test("[[:cntrl:]]") | not))' <<< "$data")
}

# Target the existing Herdr server, including the selected named session.
# Never launch an attached client inside an Orca shell or inherit its agent hooks.
function hp() {
  emulate -L zsh
  local selected=${1:-$PWD} label id workspaces
  [[ -d $selected ]] || { _dot_text "Directory not found: $selected" "找不到目录：$selected" >&2; return 1; }
  (( $+commands[herdr] && $+commands[jq] )) || { _dot_text 'hp requires herdr and jq.' 'hp 需要先安装 herdr 和 jq。' >&2; return 1; }
  selected=${selected:A}
  label="${selected:t}-$(print -rn -- "$selected" | cksum | cut -d' ' -f1)"
  workspaces=$(command herdr workspace list) || {
    _dot_text 'Open Herdr in Ghostty first, then retry hp.' '请先在 Ghostty 打开 Herdr，再运行 hp。' >&2
    return 1
  }
  id=$(jq -r --arg label "$label" '.result.workspaces | map(select(.label == $label))[0].workspace_id // empty' <<< "$workspaces") || return 1
  if [[ -n $id ]]; then
    command herdr workspace focus "$id" >/dev/null || return 1
  else
    command herdr workspace create --cwd "$selected" --label "$label" --focus >/dev/null || return 1
  fi
  print -r -- "Herdr  $label"
}

function proj() {
  local picker='项目  › ' hint='Ctrl-I/E 选择   Enter 打开   Esc 返回'
  [[ $DOTFILES_LANGUAGE == en ]] && { picker='Project  › '; hint='Ctrl-I/E Select   Enter Open   Esc Back'; }
  emulate -L zsh
  local selected candidates
  if [[ $1 == --orca ]]; then
    (( $+commands[fzf] && $+commands[jq] )) || { _dot_text 'Orca picker requires fzf and jq.' '选择 Orca 项目需要先安装 fzf 和 jq。' >&2; return 1; }
    candidates=$(_orca_local_projects) || return 1
    [[ -n $candidates ]] || { _dot_text 'No local Orca projects available.' '没有可用的 Orca 本地项目。' >&2; return 1; }
    selected=$(fzf --bind='tab:up,ctrl-e:down,ctrl-p:up' --no-multi --height=80% --layout=reverse --prompt='Orca  › ' --border=rounded --header="$hint" <<< "$candidates") || return 1
  elif (( $# )); then selected=$1
  elif (( $+commands[fzf] )); then selected=$(_project_find | fzf --bind='tab:up,ctrl-e:down,ctrl-p:up' --height=60% --layout=reverse --border=rounded --prompt="$picker" --header="$hint")
  else selected=$(_project_find | head -n 1)
  fi
  [[ -n $selected && -d $selected ]] || return 1
  if [[ $HERDR_ENV == 1 || -n $HERDR_ACTIVE_PANE_ID ]]; then
    hp "$selected"
  else
    builtin cd -- "$selected"
  fi
}

function wt() {
  emulate -L zsh
  local action=$1
  (( $# )) && shift
  case $action in
    list) git worktree list ;;
    new) local branch=$1; [[ -n $branch ]] || { print -u2 "$(_dot_text 'Usage: wt new BRANCH [PATH]' '用法：wt new BRANCH [PATH]')"; return 2; }; local base=$(git rev-parse --show-toplevel) || return; local path=$2; [[ -n $path ]] || path=$base-$branch; git worktree add -b $branch $path ;;
    remove) local path=$1; [[ -n $path ]] || { print -u2 "$(_dot_text 'Usage: wt remove PATH' '用法：wt remove PATH')"; return 2; }; git worktree remove $path ;;
    prune) git worktree prune ;;
    *) print -rl -- "$(_dot_text 'Usage: wt list' '用法：wt list')" '       wt new BRANCH [PATH]' '       wt remove PATH' '       wt prune'; return 2;;
  esac
}
function task() {
  emulate -L zsh
  local action=$1
  (( $# )) && shift
  local cmd root start elapsed rc
  root=$(git rev-parse --show-toplevel 2>/dev/null) || root=$PWD
  case $action in
    test) if [[ -f $root/pyproject.toml ]]; then cmd='python -m pytest'; elif [[ -f $root/package.json ]]; then cmd='npm test'; elif [[ -f $root/Cargo.toml ]]; then cmd='cargo test'; elif [[ -f $root/go.mod ]]; then cmd='go test ./...'; else _dot_text 'No test task detected' '未找到测试任务' >&2; return 2; fi;;
    format) if [[ -f $root/pyproject.toml ]]; then cmd='ruff format .'; elif [[ -f $root/package.json ]]; then cmd='npm run format'; elif [[ -f $root/Cargo.toml ]]; then cmd='cargo fmt'; else _dot_text 'No format task detected' '未找到格式化任务' >&2; return 2; fi;;
    lint) if [[ -f $root/pyproject.toml ]]; then cmd='ruff check .'; elif [[ -f $root/package.json ]]; then cmd='npm run lint'; elif [[ -f $root/Cargo.toml ]]; then cmd='cargo clippy'; else _dot_text 'No lint task detected' '未找到代码检查任务' >&2; return 2; fi;;
    run) cmd="$*"; [[ -n $cmd ]] || { print -u2 "$(_dot_text 'Usage: task run COMMAND' '用法：task run COMMAND')"; return 2; };;
    *) print -rl -- "$(_dot_text 'Usage: task test' '用法：task test')" '       task format' '       task lint' '       task run COMMAND'; return 2;;
  esac
  _dot_text "task: $cmd" "任务：$cmd"
  start=$SECONDS
  if [[ $action == run ]]; then
    ( "$@" )
  else
    ( builtin cd -- "$root" && ${=cmd} "$@" )
  fi
  rc=$?
  elapsed=$(( SECONDS - start ))
  _dot_text "task: exit $rc (${elapsed}s)" "任务退出码 $rc（${elapsed} 秒）"
  if (( elapsed >= 15 && $+commands[terminal-notifier] )); then
    terminal-notifier -title "$(_dot_text 'Task finished' '任务完成')" -message "$(_dot_text "$action: exit $rc" "$action 退出码 $rc")" >/dev/null 2>&1 || true
  fi
  return $rc
}

function whereami() {
  emulate -L zsh
  local root branch
  root=$(git rev-parse --show-toplevel 2>/dev/null || print -r -- $PWD)
  branch=$(git branch --show-current 2>/dev/null || print -r -- '-')
  local title=LOCATION project_label=project branch_label=branch host_label=host outside=outside help_label=help join=or
  if [[ $DOTFILES_LANGUAGE == zh* ]]; then
    title=当前位置 project_label=项目 branch_label=分支 host_label=终端 outside=未连接 help_label=帮助 join=或
  fi
  print -P "%F{blue}$title%f  %B%~%b"
  print -P "  $project_label  %F{cyan}${root//\%/%%}%f"
  print -P "  $branch_label  %F{magenta}${branch//\%/%%}%f"
  if [[ $TERM_PROGRAM == (Orca|orca) || -n $ORCA_TERMINAL_HANDLE ]]; then
    print -r -- "  $host_label  Orca"
  elif [[ -n $GHOSTTY_RESOURCES_DIR || $TERM_PROGRAM == ghostty ]]; then
    print -r -- "  $host_label  Ghostty"
  fi
  if [[ $HERDR_ENV == 1 ]]; then
    print -r -- "  Herdr    $HERDR_WORKSPACE_ID / $HERDR_TAB_ID / $HERDR_PANE_ID"
  else
    print -r -- "  Herdr    $outside"
  fi
  print -P "  $help_label  %F{yellow}guide%f  $join  %F{yellow}dothelp project%f"
}

function guide() {
  emulate -L zsh
  local query=$* choice
  local -a items
  local prompt_text='Search › ' header='Ctrl-I/E Select   Enter Show only   Esc Back'
  if [[ $DOTFILES_LANGUAGE == zh* ]]; then
    prompt_text='搜索 › '; header='Ctrl-I/E 选择   回车 查看   Esc 返回'
  fi
  local -a labels
  labels=(
    'Ctrl-A|Show available keys · Esc Cancel|显示可用操作，Esc 取消'
    'Ctrl-A t / Alt-S|Start menu|开始菜单'
    'Alt-H|Tool help|当前工具帮助'
    'Ctrl-A l / aliases|Browse aliases · clear → c|搜索别名，clear 可简写为 c'
    'Ctrl-I / Ctrl-E|Previous / next|上一项 / 下一项'
    'Ctrl-A m|Manage models|管理模型'
    'Ctrl-A p|Agent files|助手相关文件'
    'whereami|Directory, project and branch|查看目录、项目和分支'
    'Tab|Complete command|补全命令'
    'herdr workspace list|List Herdr workspaces|列出工作区'
    'Space e|Neovim find files|查找文件'
    'Space /|Neovim search project|搜索项目'
    'Yazi g v|Visited folders|最近目录'
    'hp [PATH]|Open in Herdr|在 Herdr 打开当前目录'
    'proj --orca|Pick local workspace|选择 Orca 本地项目'
    'proj|Open a Herdr project workspace or change directory|切换项目'
    'wt list|List Git worktrees|列出工作树'
    'wt new BRANCH|Create an isolated Git worktree|新建独立工作树'
    'task test|Run the detected test command|运行测试'
    'task format|Format the current project|格式化项目'
    'task lint|Run the current project linter|检查代码'
    'task run COMMAND|Run a project command|运行项目命令'
    'Space|Open the Neovim action menu|打开 Neovim 操作菜单'
    'Space h|Search Neovim keymaps|搜索 Neovim 键位'
    'help|Open the dotfiles help menu|打开帮助菜单'
    'Yazi g|Open navigation choices|打开导航菜单'
    'Yazi g Space|Jump to a path|跳转到路径'
    'Ctrl-R|Search shell history|搜索命令历史'
    'Option-S|Settings → Language|设置 → 界面语言'
  )
  local row key text
  for row in $labels; do
    key=${row%%|*}; text=${row#*|}
    if [[ $DOTFILES_LANGUAGE == zh* ]]; then text=${text#*|}; else text=${text%%|*}; fi
    items+=("$key|$text")
  done
  if command -v fzf >/dev/null 2>&1 && [[ -t 1 && -t 0 ]]; then
    choice=$(print -rl -- $items | tr '|' '\t' | fzf --height=75% --layout=reverse --border=rounded --tabstop=20 --bind='tab:up,ctrl-e:down,ctrl-p:up' --prompt="$prompt_text" --header="$header" --query="$query") || return 0
    [[ -n $choice ]] && print -r -- $choice
  else
    print -rl -- $items | awk -F '|' -v q="$query" 'index(tolower($0),tolower(q)){printf "%-20s %s\n", $1,$2}'
  fi
}
