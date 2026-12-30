# Run as a separate script. Only fixed action IDs cross the Herdr boundary.
emulate -L zsh
setopt no_aliases
local root=${0:A:h} mode=${1:-menu} choice row title hint query item tool
local -a rows style
source "$root/herdr-agent.zsh"
if [[ $mode == --language ]]; then
  local pref=${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/language
  case $2 in
    auto|en|zh-CN)
      mkdir -p "${pref:h}" || return 1
      local tmp=$(mktemp "$pref.XXXXXX") || return 1
      print -r -- "$2" > "$tmp" && mv -f "$tmp" "$pref" || return 1
      _dot_language ;;
    '') ;;
    *) print -u2 'start --language auto | en | zh-CN'; return 2 ;;
  esac
  print -r -- "$DOTFILES_LANGUAGE"
  return 0
fi
local -i zh=1
[[ ${DOTFILES_LANGUAGE:-${LC_ALL:-${LC_MESSAGES:-$LANG}}} == en* ]] && zh=0
say() { if (( zh )); then print -r -- "$1"; else print -r -- "$2"; fi }
back() {
  [[ -t 0 && -t 1 ]] || return 0
  print
  say '  按任意键返回' '  Press any key to go back'
  read -sk1 </dev/tty || :
}
page() {
  [[ -t 1 ]] && print -n -- $'\e[2J\e[H'
  if [[ -t 1 && -z $NO_COLOR ]]; then print -r -- $'\e[1;34m'"  $1"$'\e[0m'; else print -r -- "  $1"; fi
  print
}
add() {
  local label=$2
  (( zh )) || label=$3
  rows+=("$1"$'\t'"$label")
}
# Resolve only the current directory. A popup can start outside its parent pane.
resolve_folder() {
  [[ $mode == popup && -n $HERDR_ACTIVE_PANE_ID ]] && (( $+commands[jq] )) || return 0
  local folder=$(herdr pane get "$HERDR_ACTIVE_PANE_ID" 2>/dev/null | jq -er '.result.pane | .foreground_cwd // .cwd // empty')
  [[ -d $folder ]] && builtin cd -q -- "$folder"
}

show_models() {
  page 'Magpie'
  if (( ! $+commands[magpie] )); then
    say '  请先安装并打开 Magpie。其他功能仍可用。' '  Install and open Magpie first. Other actions still work.'
    return
  fi
  say '  正在读取本机设置…' '  Reading local settings…'
  if command magpie status --json 2>/dev/null | jq -e '.running == true' >/dev/null 2>&1; then
    say '  ●  服务已启动' '  ●  Service running'
  else
    say '  ○  未确认服务状态。请打开 Magpie 检查连接。' '  ○  Status unavailable. Open Magpie to check the connection.'
  fi
  print
  for tool in codex claude; do
    (( $+commands[$tool] )) || continue
    command magpie "$tool" model 2>/dev/null || say "  $tool 未配置" "  $tool unavailable"
  done
  print
  say '  这里只读取模型设置，不发送对话。' '  Local model settings only. No prompt is sent.'
}
launch() {
  case $1 in
    magpie) command magpie tui ;;
    agents) ha ;;
    files) command yazi ;;
    editor) command nvim ;;
    changes) command lazygit ;;
    *) return 2 ;;
  esac
}
# Read current preferences even if Herdr was launched before a language change.
case $mode in
  orca) source "$root/project.zsh" && proj --orca; return $? ;;
  workspace)
    hint=$(say 'Ctrl-I/E 选择   Enter 打开   Esc 返回' 'Ctrl-I/E Select   Enter Open   Esc Back')
    local id
    id=$(herdr workspace list | jq -r '.result.workspaces[] | [.workspace_id,.label] | @tsv' |
      fzf --layout=reverse --bind=tab:up,ctrl-e:down,ctrl-p:up --header="$hint" | cut -f1)
    [[ -z $id ]] || herdr workspace focus "$id"
    return $? ;;
  scrollback)
    hint=$(say 'Ctrl-P/E 选择   Tab 多选   Enter 复制   Esc 返回' 'Ctrl-P/E Select   Tab Mark   Enter Copy   Esc Back')
    local result
    result=$(herdr pane read "$HERDR_ACTIVE_PANE_ID" --source recent --lines 50000 --raw |
      fzf --layout=reverse --bind=ctrl-e:down,ctrl-p:up --header="$hint" --tac --no-sort --multi)
    [[ -z $result ]] || print -rn -- "$result" | pbcopy
    return $? ;;
esac
if [[ $mode == --run ]]; then launch "$2"; return $?; fi
if [[ $mode == --models ]]; then show_models; return; fi
if [[ $mode == aliases ]]; then
  source "$root/function.zsh"
  aliases --browse
  return
fi
if [[ $mode == magpie ]]; then
  if (( $+commands[magpie] )); then command magpie tui && return 0; else show_models; fi
  back; return
fi
add intro '第一次使用      学会打开和退出' 'First steps      Open a file and get back'
add files '浏览文件        Yazi' 'Browse files     Yazi'
add project '打开项目        本地文件夹' 'Open project     Local folders'
add agents '询问 AI         选择助手' 'Ask AI           Choose an assistant'
add magpie '管理模型        Magpie' 'Manage models    Magpie'
add models '查看当前模型    Magpie 状态' 'Current models   Magpie status'
add editor '编辑文件        Neovim' 'Edit files       Neovim'
add orca '切换项目        Orca' 'Switch project   Orca'
add changes '查看改动        Git' 'Review changes   Git'
add aliases '查找别名        aliases · 输入命令或缩写' 'Aliases          Find a shortcut or command'
add language '设置            界面语言' 'Settings         Language'
add keys '常用快捷键      分屏与导航' 'Shortcuts        Panes and navigation'
if [[ $mode == --list || ! -t 0 || ! -t 1 ]]; then print -rl -- $rows; return; fi
if (( zh )); then
  title='想做什么？'; hint='Ctrl-I 上一项   Ctrl-E 下一项   回车 打开   Esc 返回'; query='搜索  '
else
  title='What would you like to do?'; hint='Ctrl-I Previous   Ctrl-E Next   Enter Open   Esc Back'; query='Search  '
fi
style=(--border=rounded --padding=0,1 --margin=0 --header-first --header="$hint" --border-label=" $title "
  --prompt="$query" --pointer='›' --no-info --no-multi --no-sort --layout=reverse
  --color='fg:-1,bg:-1,fg+:4:bold,bg+:-1,hl:4,hl+:4,pointer:4,prompt:4,label:4,border:8,header:8,spinner:4'
  --bind='tab:up,ctrl-e:down,ctrl-p:up,alt-i:up,alt-e:down,ctrl-c:abort,esc:abort')
[[ -n $NO_COLOR ]] && style+=(--no-color)
(( COLUMNS < 48 || LINES < 14 )) && style+=(--no-border --padding=0 --header="$hint")
while true; do
  if (( $+commands[fzf] )); then
    row=$(print -rl -- $rows | FZF_DEFAULT_OPTS='' FZF_DEFAULT_OPTS_FILE='' fzf "${style[@]}" --delimiter=$'\t' --with-nth=2) || return 0
    choice=${row%%$'\t'*}
  else
    page "$title"; local -i i=0
    for row in $rows; do (( ++i )); print -r -- "  $i  ${row#*$'\t'}"; done
    say '输入序号，直接回车退出' 'Choose a number or press Enter to exit'
    read -r item || return 0
    [[ $item == <1-> ]] && (( item <= $#rows )) || return 0
    choice=${rows[item]%%$'\t'*}
  fi
  case $choice in
    language)
      local opt
      local -a options=("$(say '跟随系统' 'Follow system')" English 简体中文)
      if (( $+commands[fzf] )); then
        opt=$(print -rl -- $options | FZF_DEFAULT_OPTS='' FZF_DEFAULT_OPTS_FILE='' fzf "${style[@]}" --border-label=" $(say '界面语言' 'Language') ") || continue
      else
        print -rl -- "1  $options[1]" '2  English' '3  简体中文'
        read -r item || return 0
        [[ $item == [123] ]] || continue
        opt=$options[item]
      fi
      case $opt in English) item=en ;; 简体中文) item=zh-CN ;; *) item=auto ;; esac
      command zsh -f "$root/start.zsh" --language "$item" >/dev/null || return 1
      exec zsh -f "$root/start.zsh" "$mode" ;;
    intro)
      page "$(say '第一次使用' 'First steps')"
      say '  1   按任意键返回，选择「浏览文件」。' '  1   Go back and choose Browse files.'
      say '  2   用 Ctrl-I / Ctrl-E 选文件，右边就能预览。' '  2   Use Ctrl-I / Ctrl-E to preview a file.'
      say '  3   按 q 退出。若询问后台任务，按 n 等它完成。' '  3   Quit with q. If tasks are running, n waits.'
      print; say '  Ctrl-A 看操作，Alt-S 打开菜单，Esc 返回。' '  Ctrl-A shows actions. Alt-S opens the menu. Esc closes it.'; back ;;
    aliases)
      command zsh -f "$root/start.zsh" aliases ;;
    keys)
      page "$(say '常用快捷键' 'Shortcuts')"
      say '  Alt-S  开始菜单     Alt-H  当前工具帮助' '  Alt-S  Start menu    Alt-H  Tool help'
      say '  Ctrl-A 看操作   ? 全部键位   Esc 取消' '  Ctrl-A Keys    ? All bindings   Esc Cancel'
      say '  在 Herdr 中，按 Ctrl-A，松开后再按' '  In Herdr press Ctrl-A, release, then press'
      say '  n e i o    ← ↓ ↑ →     - 或 =    分屏' '  n e i o    ← ↓ ↑ →     - or =    Split'
      say '  t   开始菜单        l   查找别名' '  t   Tools             l   Aliases'
      say '  Ctrl-I / Ctrl-E   上一个 / 下一个标签' '  Ctrl-I / Ctrl-E   Previous / next tab'
      say '  m   管理模型        u   Orca 项目' '  m   Magpie            u   Orca projects'
      say '  v   编辑器侧栏      p   助手相关文件' '  v   Editor sidebar    p   Agent files'
      say '  在 Neovim 里按 Esc，输入 :q 并回车退出。' '  In Neovim press Esc, type :q and press Enter.'; back ;;
    models) show_models; back ;;
    project|orca)
      source "$root/project.zsh"
      local -a opts=(); [[ $choice == orca ]] && opts=(--orca)
      if (( ! $+commands[fzf] )); then say '请先安装 fzf。' 'Install fzf first.'; back; continue; fi
      if proj "${opts[@]}"; then
        [[ $HERDR_ENV == 1 || -n $HERDR_ACTIVE_PANE_ID ]] && return 0
        command yazi && return 0
      else
        say '未打开项目。可返回选择「浏览文件」。' 'No project opened. Try Browse files.'
      fi
      back ;;
    files|editor|agents|changes|magpie)
      [[ $choice == magpie ]] || resolve_folder
      case $choice in
        files) tool=yazi ;; editor) tool=nvim ;; changes) tool=lazygit ;; magpie) tool=magpie ;; agents) tool='' ;;
      esac
      if [[ -n $tool ]] && (( ! $+commands[$tool] )); then
        say "未安装 $tool。其他功能仍可用。" "$tool is not installed. Other actions still work."; back; continue
      fi
      if [[ $choice == changes ]] && ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        say '请先打开一个 Git 项目。' 'Open a Git project first.'; back; continue
      fi
      if [[ $mode == popup && $choice != magpie ]]; then
        # An editor or agent must outlive the popup. Never type into a busy pane.
        command herdr tab create --cwd "$PWD" --focus --env "DOTFILES_OPEN=$choice" >/dev/null && return 0
      else
        launch "$choice" && return 0
      fi
      back ;;
    *) return 0 ;;
  esac
done
