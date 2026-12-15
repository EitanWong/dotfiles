dothelp() {
  emulate -L zsh
  local area=${1:-all}
  if (( $# > 1 )) || [[ $area != (all|nvim|project|tmux|yazi|zsh) ]]; then
    print -u2 -r -- 'Usage: dothelp [all|nvim|project|tmux|yazi|zsh]'
    return 2
  fi

  case ${LC_ALL:-${LC_MESSAGES:-${LANG:-}}} in
    zh_CN*|zh_SG*|zh_Hans*)
      case $area in
        all)
          print -rl -- 'help：查看整套 dotfiles 的说明' \
            'Neovim：按 Space 等提示，再按 h 搜键位。' \
            'Yazi：按 g 看跳转选项，g Space 可补全路径。' \
            'Zsh：Tab 补全，→ 接受行尾的历史建议。' ;;
        nvim)
          print -rl -- 'Neovim 快捷键' \
            'Space：显示可用操作；Space h：按名称搜键位。' \
            '命令行输入 : 后开始打字，用 Tab 选补全。' ;;
        yazi)
          print -rl -- 'Yazi 快捷键' \
            'F1 或 ~：查看当前面板的键位；g 或 c：看后续按键。' \
            'g Space：输入路径；Tab 补全，Enter 跳转。' ;;
        project)
          print -rl -- '项目工作流' \
            'whereami：显示当前位置、项目、分支和 tmux 上下文。' \
            'guide：搜索所有命令和快捷键。' \
            'proj：选择项目并打开或切换 tmux session。' \
            'wt list/new/remove/prune：管理 Git worktree。' \
            'task test/format/lint/run：运行项目任务。' ;;
        tmux)
          print -rl -- 'tmux 快捷键' \
            'Prefix：Ctrl-A。n/e/i/o：切换 pane。' \
            's：选择 session；Ctrl-S：浮动 session 选择器。' \
            'S：保存 session；Ctrl-B：恢复 session；Ctrl-R：重载配置。' ;;
        zsh)
          print -rl -- 'Zsh 快捷键' \
            'Tab：补全命令、参数或路径；Ctrl-R：搜索历史。' \
            '→：在行尾接受历史建议，确认后再按 Enter。' \
            'jk 或 Esc：切到普通模式；k：回到输入模式。' \
            'dothelp：查看 Neovim 和 Yazi 的求助入口。' ;;
      esac ;;
    *)
      case $area in
        all)
          print -rl -- 'help: show the dotfiles guide' \
            'Neovim: press Space for actions, then h to search keymaps.' \
            'Yazi: press g for navigation; g Space completes paths.' \
            'Zsh: press Tab to complete or Right to accept a history suggestion.' ;;
        nvim)
          print -rl -- 'Neovim shortcuts' \
            'Space: show actions. Space h: search keymaps by name.' \
            'After typing : and part of a command, use Tab to choose a completion.' ;;
        yazi)
          print -rl -- 'Yazi shortcuts' \
            'F1 or ~: help for the current panel. g or c: see the next keys.' \
            'g Space: start a path. Tab: complete. Enter: go to the folder.' ;;
        project)
          print -rl -- 'Project workflow' \
            'whereami: show the current location, project, branch, and tmux context.' \
            'guide: search all commands and shortcuts.' \
            'proj: select a project and open or switch its tmux session.' \
            'wt list/new/remove/prune: manage Git worktrees.' \
            'task test/format/lint/run: run detected project tasks.' ;;
        tmux)
          print -rl -- 'tmux shortcuts' \
            'Prefix: Ctrl-A. n/e/i/o: switch panes.' \
            's: choose a session. Ctrl-S: floating session picker.' \
            'S: save a session. Ctrl-B: restore. Ctrl-R: reload config.' ;;
        zsh)
          print -rl -- 'Zsh shortcuts' \
            'Tab: complete commands, options, or paths. Ctrl-R: search history.' \
            'Right at end of line: accept a history suggestion without running it.' \
            'jk or Esc: normal mode. k: return to insert mode.' \
            'dothelp: show where to find Neovim and Yazi shortcuts.' ;;
      esac ;;
  esac
}

# One memorable entry point for people who are new to this setup.
# Keep dothelp as the explicit command for scripts and existing notes.
help() {
  emulate -L zsh
  local area=${1:-all} lang=${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}
  local blue='%F{blue}' cyan='%F{cyan}' dim='%F{8}' reset='%f%b'
  [[ -t 1 && $TERM != dumb ]] || blue='' cyan='' dim='' reset=''
  if (( $# > 1 )) || [[ $area != (all|nvim|project|tmux|yazi|zsh) ]]; then
    print -u2 -P "Usage: ${cyan}help$reset [all|nvim|project|tmux|yazi|zsh]"
    return 2
  fi
  local zh=0
  [[ $lang == zh_CN* || $lang == zh_SG* || $lang == zh_Hans* ]] && zh=1
  if (( zh )); then
    case $area in
      all)
        print -P "${blue}$B⌘  DOTFILES HELP$reset"
        print -P "${dim}先记住三步：$reset"
        print -P "  ${cyan}1$reset  help zsh      终端补全、历史和建议"
        print -P "  ${cyan}2$reset  help project   项目、目录和工作位置"
        print -P "  ${cyan}3$reset  help nvim      编辑、补全、测试和调试"
        print -P ''
        print -P "${blue}$B主题导航$reset"
        print -rl -- '  nvim      Neovim 编辑与 Python IDE 功能' '  project   项目、Git worktree 和任务命令' '  tmux      分屏、会话和自动进入 tmux' '  yazi      文件浏览、跳转和预览' '  zsh       补全、历史、fzf 和常用命令'
        print -P ''
        print -P "${dim}搜索所有快捷键：$reset guide   ${dim}查看主题：$reset help <主题>"
        ;;
      nvim)
        print -P "${blue}$B▸ NEOVIM  编辑与 Python$reset"
        print -rl -- '  Space             操作菜单' '  Space h           搜索快捷键    Space H 搜索命令' '  Space r           重命名符号（需要 LSP）' '  Space e           找文件    Space / 搜索项目' '  Space a           代码操作 / 自动修复' '  Space d           查看当前行诊断' '  Space f           格式化文件' '  Space t n         运行最近测试    Space t p 运行测试文件' '  Space D b         设置断点    Space D c 继续调试' '  Space A A         AI 操作菜单' '  Space ? / A H     自然语言问 Neovim 怎么操作' '  Space A C         AI 对话 / 继续追问' '  Space A F 修复选区后用 g2 接受、g3 撤销 diff' '  选中代码后 Space A E 查看 AI 解释' '  Space A I         询问 AI / 实现功能' '  首次使用先运行 :Copilot auth 登录 GitHub' '  Ctrl-W n/e/i/o    切换左/下/上/右分屏' '  : 后按 Tab       补全命令和参数' '  Alt+i/e           补全菜单向上/向下' '  Ctrl-S            在 AI 对话中发送问题'
        ;;
      project)
        print -P "${blue}$B▸ PROJECT  项目工作流$reset"
        print -rl -- '  whereami            显示目录、项目、分支和 tmux 状态' '  proj                选择项目并进入项目级 tmux' '  guide [关键词]      搜索所有命令和快捷键' '  wt list             查看 worktree' '  wt new BRANCH       创建 worktree' '  task test           运行项目测试' '  task format         格式化项目' '  task lint           运行检查' '  task run COMMAND    运行项目命令'
        ;;
      tmux)
        print -P "${blue}$B▸ TMUX  会话与分屏$reset"
        print -rl -- '  Ctrl-A n/e/i/o     切换左/下/上/右 pane' '  Ctrl-A Space       工作区菜单' '  Ctrl-A s           选择 session' '  Ctrl-A Ctrl-S      浮动 session 选择器' '  Ctrl-A S           保存 session' '  Ctrl-A Ctrl-R      重载配置' '  tmux-auto off      关闭自动进入 tmux' '  tmux-auto on       恢复自动进入 tmux'
        ;;
      yazi)
        print -P "${blue}$B▸ YAZI  文件浏览$reset"
        print -rl -- '  n/e/i/o            左/下/上/右' '  g                  跳转菜单' '  g Space            输入路径并补全' '  Enter              打开文件或目录' '  Tab                选择文件' '  F1 或 ~            查看当前面板帮助' '  Esc                返回或取消'
        ;;
      zsh)
        print -P "${blue}$B▸ ZSH  终端操作$reset"
        print -rl -- '  Tab                补全命令、参数和路径' '  Ctrl-R             Atuin 搜索历史' '  Alt+i/e             补全菜单向上/向下' '  Alt+n/o             补全菜单向左/向右' '  Right               接受历史建议，不立即执行' '  jk 或 Esc           进入普通模式' '  whereami            显示当前位置和工作上下文' '  proj                选择项目并进入 tmux' '  y <目录>            用 Yazi 浏览并回写当前目录' '  mkcd <目录>         创建目录并进入' '  extract <文件>      自动解压常见压缩包'
        ;;
    esac
  else
    case $area in
      all)
        print -P "${blue}$B⌘  DOTFILES HELP$reset"
        print -P "${dim}Start with these three commands:$reset"
        print -P "  ${cyan}1$reset  help zsh      completion, history, and suggestions"
        print -P "  ${cyan}2$reset  help project   projects, location, and worktrees"
        print -P "  ${cyan}3$reset  help nvim      editing, Python, tests, and debugging"
        print -P ''
        print -P "${blue}$BTopics$reset"
        print -rl -- '  nvim      Neovim editing and Python IDE features' '  project   project, Git worktree, and task commands' '  tmux      panes, sessions, and automatic tmux' '  yazi      file browsing, navigation, and previews' '  zsh       completion, history, fzf, and shell helpers'
        print -P ''
        print -P "${dim}Search all shortcuts:$reset guide   ${dim}Open a topic:$reset help <topic>"
        ;;
      nvim) print -P "${blue}$B▸ NEOVIM  editing and Python$reset"; print -rl -- '  Space             action menu' '  Space h / Space H search keymaps / commands' '  Space r           rename symbol (requires an LSP)' '  Space e / Space / files / project search' '  Space a           code action and quick fix' '  Space d           line diagnostics' '  Space f           format buffer' '  Space t n / t p   nearest test / test file' '  Space D b / D c   breakpoint / continue debug' '  Space A A         AI actions' '  Space ? / A H     ask how to do an operation in natural language' '  Space A C         AI chat and follow-up' '  Select code, Space A E to explain or Space A F to fix with a diff' '  Review inline changes: g2 accept, g3 undo' '  Space A I         ask AI or implement a feature' '  First use: :Copilot auth to sign in' '  Ctrl-S            send a chat message' '  Ctrl-W n/e/i/o    left/down/up/right split';;
      project) print -P "${blue}$B▸ PROJECT  workflow$reset"; print -rl -- '  whereami            show directory, project, branch, and tmux' '  proj                open or switch to a project tmux session' '  guide [query]       search commands and shortcuts' '  wt list/new         manage Git worktrees' '  task test/format/lint/run  run project tasks';;
      tmux) print -P "${blue}$B▸ TMUX  panes and sessions$reset"; print -rl -- '  Ctrl-A n/e/i/o     left/down/up/right pane' '  Ctrl-A Space       workspace menu' '  Ctrl-A s           session tree' '  Ctrl-A Ctrl-S      floating session picker' '  tmux-auto off/on   disable or enable automatic tmux';;
      yazi) print -P "${blue}$B▸ YAZI  file browser$reset"; print -rl -- '  n/e/i/o            left/down/up/right' '  g                  navigation menu' '  g Space            path input and completion' '  Enter              open file or directory' '  Tab                select file' '  F1 or ~            panel help' '  Esc                back or cancel';;
      zsh) print -P "${blue}$B▸ ZSH  shell workflow$reset"; print -rl -- '  Tab                complete commands, options, and paths' '  Ctrl-R             search Atuin history' '  Alt+i/e             move up/down in completion' '  Alt+n/o             move left/right in completion' '  Right               accept a suggestion without running it' '  whereami            show current work context' '  proj                open a project tmux session' '  mkcd <dir>          create and enter a directory';;
    esac
  fi
}

_dothelp_complete() {
  _arguments '1:tool:(all nvim project tmux yazi zsh)'
}
(( $+functions[compdef] )) && compdef _dothelp_complete dothelp help

_dothelp_widget() {
  if (( $+functions[guide] && $+commands[fzf] )); then
    zle -I
    guide </dev/tty >/dev/tty
    zle reset-prompt
  else
    zle -M "$(dothelp zsh)"
  fi
}
zle -N dotfiles-shortcuts _dothelp_widget

if [[ -o zle ]]; then
() {
  zmodload -i zsh/terminfo
  local map
  for map in emacs viins vicmd; do
    bindkey -M "$map" '^[OP' dotfiles-shortcuts
    bindkey -M "$map" '^[[11~' dotfiles-shortcuts
    [[ -n ${terminfo[kf1]-} ]] && bindkey -M "$map" "$terminfo[kf1]" dotfiles-shortcuts
  done
}
fi
