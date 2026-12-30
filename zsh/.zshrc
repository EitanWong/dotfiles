# Attach before loading interactive plugins twice.
[[ -r "$ZDOTDIR/workspace.zsh" ]] && source "$ZDOTDIR/workspace.zsh"
# Startup must also work on a clean host, without plugin state directories.
for __dir in "$ZSHAREDIR" "$XDG_STATE_HOME/zsh" "$XDG_STATE_HOME/less" "$XDG_CACHE_HOME/zsh"; do
  [[ -d "$__dir" ]] || mkdir -p "$__dir"
done
unset __dir
if [[ ! -e "$HISTFILE" && -f "$ZDOTDIR/.history" ]]; then
  cp -p -- "$ZDOTDIR/.history" "$HISTFILE"
fi
autoload -Uz add-zsh-hook
export STARSHIP_CONFIG="${STARSHIP_CONFIG:-$XDG_CONFIG_HOME/starship.toml}"
# Starship owns environment labels; activation must not add another prefix.
if command -v starship >/dev/null 2>&1; then
  export VIRTUAL_ENV_DISABLE_PROMPT=1
  export CONDA_CHANGEPS1=false
fi

# ==================================================
# Options
# ==================================================
setopt AUTO_CD
setopt INTERACTIVE_COMMENTS
setopt HIST_FCNTL_LOCK
setopt HIST_IGNORE_ALL_DUPS
setopt SHARE_HISTORY

setopt IGNORE_EOF              # 防 Ctrl+D 意外退出
setopt NO_BEEP                 # 静音，不响铃
setopt AUTO_PUSHD              # cd 自动入目录栈
setopt PUSHD_IGNORE_DUPS       # 目录栈去重
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

unsetopt AUTO_REMOVE_SLASH
unsetopt HIST_EXPIRE_DUPS_FIRST
setopt EXTENDED_HISTORY

# ==================================================
# PATH
# ==================================================
# Resolve Homebrew once, avoiding three `brew --prefix` subprocesses per shell.
typeset -g BREW_PREFIX="${HOMEBREW_PREFIX:-}"
if [[ -z "$BREW_PREFIX" ]]; then
  if [[ -x /opt/homebrew/bin/brew ]]; then
    BREW_PREFIX=/opt/homebrew
  elif [[ -x /usr/local/bin/brew ]]; then
    BREW_PREFIX=/usr/local
  elif [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
    BREW_PREFIX=/home/linuxbrew/.linuxbrew
  elif command -v brew >/dev/null 2>&1; then
    BREW_PREFIX="$(brew --prefix 2>/dev/null)"
  fi
fi
if [[ -n "$BREW_PREFIX" ]]; then
  [[ -d "$BREW_PREFIX/bin" ]] && path=("$BREW_PREFIX/bin" $path)
  [[ -d "$BREW_PREFIX/sbin" ]] && path=("$BREW_PREFIX/sbin" $path)
fi

path=("$HOME/.local/bin" "$PNPM_HOME" "$HOME/go/bin" "$HOME/.cargo/bin" $path)
for dir in "$HOME/Documents/nvim/bin" "$HOME/Desktop/yazi/target/release"; do
  [[ -d "$dir" ]] && path=("$dir" $path)
done

typeset -U path PATH
export PATH

# ==================================================
# Internal helpers
# ==================================================

# Resolve plugin paths in this shell. Keep the original lookup order.
__source_first() {
  local target
  shift
  for target in "$@"; do
    [[ -f $target ]] || continue
    source "$target"
    return $?
  done
  return 1
}

__prepend_fpath_first() {
  local target
  shift
  for target in "$@"; do
    [[ -d $target ]] || continue
    fpath=("$target" "${fpath[@]}")
    return 0
  done
  return 1
}

# ==================================================
# Common locations
# ==================================================
if [[ -n "$BREW_PREFIX" && -d "$BREW_PREFIX/opt/llvm/bin" ]]; then
  path=("$BREW_PREFIX/opt/llvm/bin" $path)
  typeset -U path PATH
  export PATH
fi

typeset -g ZSH_PLUGIN_ROOT_XDG
typeset -g ZSH_PLUGIN_ROOT_BREW

ZSH_PLUGIN_ROOT_XDG="${ZSHAREDIR:-$HOME/.local/share/zsh}"
ZSH_PLUGIN_ROOT_BREW="${BREW_PREFIX:+$BREW_PREFIX/share}"

# ==================================================
# Completion / ZLE
# ==================================================
autoload -Uz compinit
autoload -Uz edit-command-line
zmodload zsh/complist

# compinit 缓存：只在 completions 变化时重编译，提速 ~200ms
typeset -g ZSH_COMPDUMP="$XDG_CACHE_HOME/zsh/.zcompdump"

# zsh-completions (directory -> fpath) — 必须在 compinit 之前，否则缓存不完整
__prepend_fpath_first "zsh-completions" \
  "$ZSH_PLUGIN_ROOT_BREW/zsh-completions/src" \
  "$ZSH_PLUGIN_ROOT_XDG/zsh-completions/src"

typeset -g _dots_live=0
if [[ ${DOTFILES_COMPLETION:-live} == live && -o zle && -t 0 && $TERM != dumb && -r "$ZSH_PLUGIN_ROOT_BREW/zsh-autocomplete/zsh-autocomplete.plugin.zsh" ]]; then
  bindkey -v
  zstyle ':autocomplete:*' delay 0.12
  zstyle ':autocomplete:*' list-lines 8
  zstyle ':autocomplete:*' min-input 1
  zstyle ':autocomplete:*' recent-dirs yes
  zstyle ':autocomplete:*' widget-style menu-select
  zstyle ':autocomplete:*' fzf-completion yes
  source "$ZSH_PLUGIN_ROOT_BREW/zsh-autocomplete/zsh-autocomplete.plugin.zsh" && _dots_live=1
fi
(( _dots_live )) || compinit -d "$ZSH_COMPDUMP"
if [[ -o zle && -t 0 && $TERM != dumb ]]; then
  zle -N edit-command-line
fi

# fzf:
# Official modern integration is `source <(fzf --zsh)` when fzf exists.
# Fallback to static scripts if command is unavailable but files exist.
if [[ -o zle && -t 0 && $TERM != dumb ]]; then
  if (( _dots_live )); then
    : # autocomplete owns Tab and menu navigation
  elif command -v fzf >/dev/null 2>&1; then
    source <(fzf --zsh)
  else
    __source_first "fzf completion" \
      "$ZSH_PLUGIN_ROOT_BREW/fzf/shell/completion.zsh" \
      "$ZSH_PLUGIN_ROOT_BREW/fzf/completion.zsh" \
      "$ZSH_PLUGIN_ROOT_XDG/fzf/completion.zsh"

    __source_first "fzf key-bindings" \
      "$ZSH_PLUGIN_ROOT_BREW/fzf/shell/key-bindings.zsh" \
      "$ZSH_PLUGIN_ROOT_BREW/fzf/key-bindings.zsh" \
      "$ZSH_PLUGIN_ROOT_XDG/fzf/key-bindings.zsh"
  fi
fi

# fzf-tab must follow compinit/fzf, before plugins that wrap ZLE widgets.
if [[ -o zle && -t 0 && $TERM != dumb ]] && (( ! _dots_live )) && command -v fzf >/dev/null 2>&1; then
  __source_first "fzf-tab" \
    "$ZSH_PLUGIN_ROOT_BREW/fzf-tab/fzf-tab.zsh" \
    "$ZSH_PLUGIN_ROOT_XDG/fzf-tab/fzf-tab.plugin.zsh"
fi

# autosuggestions
typeset -ga ZSH_AUTOSUGGEST_STRATEGY=(history completion)
(( _dots_live )) && ZSH_AUTOSUGGEST_STRATEGY=(history)
typeset -g ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=120
typeset -g ZSH_AUTOSUGGEST_USE_ASYNC=1
typeset -g ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
__source_first "zsh-autosuggestions" \
  "$ZSH_PLUGIN_ROOT_BREW/zsh-autosuggestions/zsh-autosuggestions.zsh" \
  "$ZSH_PLUGIN_ROOT_XDG/zsh-autosuggestions/zsh-autosuggestions.zsh"

# history substring search
__source_first "zsh-history-substring-search" \
  "$ZSH_PLUGIN_ROOT_BREW/zsh-history-substring-search/zsh-history-substring-search.zsh" \
  "$ZSH_PLUGIN_ROOT_XDG/zsh-history-substring-search/zsh-history-substring-search.zsh"

# Optional workaround suggested by Homebrew caveat
if [[ -n "$BREW_PREFIX" ]] && [[ -d "$BREW_PREFIX/share/zsh-syntax-highlighting/highlighters" ]]; then
  export ZSH_HIGHLIGHT_HIGHLIGHTERS_DIR="$BREW_PREFIX/share/zsh-syntax-highlighting/highlighters"
fi

# Keep shell feedback on the same semantic ANSI slots as Ghostty, so the
# system appearance changes the palette without rewriting shell configuration.
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[command]='fg=4,bold'
ZSH_HIGHLIGHT_STYLES[alias]='fg=4,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=6'
ZSH_HIGHLIGHT_STYLES[function]='fg=5,bold'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=4,underline'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=8'
ZSH_HIGHLIGHT_STYLES[path]='fg=6,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=5'
ZSH_HIGHLIGHT_STYLES[assign]='fg=3'
ZSH_HIGHLIGHT_STYLES[process-substitution]='fg=6'
ZSH_HIGHLIGHT_STYLES[bracket-level-1]='fg=4'
ZSH_HIGHLIGHT_STYLES[bracket-level-2]='fg=5'
ZSH_HIGHLIGHT_STYLES[bracket-level-3]='fg=3'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=2'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=2'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=2'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=5,bold'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=1,bold,underline'
ZSH_HIGHLIGHT_STYLES[comment]='fg=8,italic'
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern cursor)
typeset -gA ZSH_HIGHLIGHT_PATTERNS
ZSH_HIGHLIGHT_PATTERNS['rm -rf *']='fg=1,bold,underline'
ZSH_HIGHLIGHT_PATTERNS['git push --force*']='fg=1,bold,underline'
ZSH_HIGHLIGHT_PATTERNS['git reset --hard*']='fg=1,bold,underline'

# ==================================================
# Completion styles
# ==================================================
if (( $+functions[fzf-tab-complete] )); then
  zstyle ":completion:*" menu no
  zstyle ":completion:*:descriptions" format '[%d]'
  case ${DOTFILES_LANGUAGE:-${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}} in
    zh*) __fzf_tab_hint='Ctrl-I/E 选择 | Enter 插入 | Esc 取消' ;;
    *) __fzf_tab_hint='Ctrl-I/E Move | Enter: insert | Esc: cancel' ;;
  esac
  # Keep Tab's picker on terminal ANSI colors; don't inherit incompatible
  # history/file picker flags from FZF_DEFAULT_OPTS.
  zstyle ':fzf-tab:*' fzf-flags --border=rounded "--header=$__fzf_tab_hint" \
    --color=fg:-1,bg:-1,hl:4,fg+:-1,bg+:-1,hl+:4,border:8,prompt:4,pointer:4,marker:2,header:8
  unset __fzf_tab_hint
  zstyle ':fzf-tab:*' group-colors \
    $'\e[34m' $'\e[35m' $'\e[36m' $'\e[32m' $'\e[33m' $'\e[31m'
  zstyle ':fzf-tab:*' fzf-bindings 'alt-i:up' 'alt-e:down' 'alt-n:backward-char' 'alt-o:forward-char' \
    'ctrl-p:up' 'ctrl-e:down' 'ctrl-n:backward-char' 'ctrl-o:forward-char'
else
  (( _dots_live )) || zstyle ":completion:*" menu select
  zstyle ":completion:*:descriptions" format "%F{blue}%B%d%b%f"
fi
zstyle ":completion:*" use-cache yes
zstyle ":completion:*" special-dirs true
zstyle ":completion:*" squeeze-slashes true
zstyle ":completion:*" file-sort change
zstyle ":completion:*" matcher-list \
  "m:{[:lower:][:upper:]}={[:upper:][:lower:]}" \
  "r:|=*" \
  "l:|=* r:|=*"

# 分组显示 — tab 补全时显示分类标题（命令/文件/选项…）
zstyle ":completion:*" group-name ""
zstyle ":completion:*" verbose yes
zstyle ":completion:*:warnings" format "%F{red}%Bno matches%b%f"
zstyle ":completion:*" rehash true
if [[ -n __${LS_COLORS:-} ]]; then
  zstyle ":completion:*" list-colors "__${(s.:.)LS_COLORS}"
fi

# ==================================================
# Your local config files (guarded)
# ==================================================
[[ -f "$ZDOTDIR/keymap.zsh" ]] && source "$ZDOTDIR/keymap.zsh"
[[ -f "$ZDOTDIR/help.zsh" ]] && source "$ZDOTDIR/help.zsh"
if (( ! $+widgets[history-substring-search-up] )); then
  for mode in viins vicmd; do
    bindkey -M "$mode" '^[[105;5u' up-line-or-history
    bindkey -M "$mode" '^E' down-line-or-history
  done
fi



[[ -f "$ZDOTDIR/tabtab/pnpm.zsh" ]] && source "$ZDOTDIR/tabtab/pnpm.zsh"
[[ -f "$ZDOTDIR/function.zsh" ]] && source "$ZDOTDIR/function.zsh"
[[ -f "$ZDOTDIR/project.zsh" ]] && source "$ZDOTDIR/project.zsh"
if (( $+functions[compdef] )); then
  if [[ $DOTFILES_LANGUAGE == zh* ]]; then
    compdef '_values "项目任务" "test[运行测试]" "lint[检查代码]" "format[格式化代码]" "run[运行命令]"' task
    compdef '_values "工作树" "list[显示分支]" "new[创建分支]" "remove[移除工作树]" "prune[清理记录]"' wt
  else
    compdef '_values "Project task" "test[Run tests]" "lint[Check code]" "format[Rewrite formatting]" "run[Run command]"' task
    compdef '_values "Worktree" "list[Show branches]" "new[Create branch]" "remove[Remove worktree]" "prune[Clean records]"' wt
  fi
  compdef _directories proj
fi

# YAZI_CONFIG_HOME can still select an explicit alternate configuration.

# ==================================================
# Tool init
# ==================================================
if [[ -o zle && -t 0 && $TERM != dumb ]]; then
  if command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
  fi

  if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
  fi
fi

# syntax highlighting should be loaded near the end
if [[ -o zle && -t 0 && $TERM != dumb ]]; then
  if [[ -r "$ZSH_PLUGIN_ROOT_XDG/zsh-you-should-use/you-should-use.plugin.zsh" ]]; then
    unset YSU_HARDCORE YSU_HARDCORE_ALIASES  # Hints only, even with inherited settings.
    YSU_MODE=ALL
    YSU_MESSAGE_POSITION=after
    if [[ ${DOTFILES_LANGUAGE:-${LC_ALL:-${LC_MESSAGES:-$LANG}}} == en* ]]; then
      YSU_MESSAGE_FORMAT='Tip  %command  →  %alias  (alias)'
    else
      YSU_MESSAGE_FORMAT='提示  %command  →  也可以用别名 %alias'
    fi
    YSU_COLOR=yellow
    source "$ZSH_PLUGIN_ROOT_XDG/zsh-you-should-use/you-should-use.plugin.zsh"
  else
    # A minimal installation still gets the hint after the screen clears.
    _dots_clear_hint() {
      add-zsh-hook -d precmd _dots_clear_hint
      if [[ ${DOTFILES_LANGUAGE:-${LC_ALL:-${LC_MESSAGES:-$LANG}}} == en* ]]; then
        print -u2 'Tip  clear  →  c  (alias)'
      else
        print -u2 '提示  clear  →  也可以用别名 c'
      fi
    }
    _dots_watch_clear() {
      if [[ $1 == clear && ${aliases[c]} == clear ]]; then
        add-zsh-hook precmd _dots_clear_hint
      fi
    }
    add-zsh-hook preexec _dots_watch_clear
  fi
  if (( $+commands[atuin] )) && [[ ${DOTFILES_HISTORY:-atuin} == atuin ]]; then
    export ATUIN_CONFIG_DIR="$ZDOTDIR/atuin"
    eval "$(atuin init zsh --disable-up-arrow)"
  fi
fi
unset _dots_live
__source_first "zsh-syntax-highlighting" \
  "$ZSH_PLUGIN_ROOT_BREW/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" \
  "$ZSH_PLUGIN_ROOT_XDG/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"


# ==================================================
# Cleanup helper functions / temp vars
# ==================================================
unset BREW_PREFIX
unset ZSH_PLUGIN_ROOT_XDG
unset ZSH_PLUGIN_ROOT_BREW

unfunction __source_first
unfunction __prepend_fpath_first

# A Herdr tab can request one known tool. Never evaluate environment text.
if [[ $HERDR_ENV == 1 && -n $DOTFILES_OPEN && -t 0 && -z $ZSH_EXECUTION_STRING ]]; then
  () {
    unset DOTFILES_OPEN
    case $1 in files|editor|agents|changes) start --run "$1" ;; esac
  } "$DOTFILES_OPEN"
elif [[ -o zle && -t 0 && -t 1 && -z $ZSH_EXECUTION_STRING$SSH_CONNECTION$CI$ORCA_TERMINAL_HANDLE$CODEX_THREAD_ID$CLAUDECODE &&
        $TERM != dumb && ${DOTFILES_WELCOME:-1} != 0 && ( $HERDR_ENV == 1 || $TERM_PROGRAM == ghostty ) &&
        ! -e $XDG_STATE_HOME/zsh/start-seen ]]; then
  if ( setopt noclobber; : > "$XDG_STATE_HOME/zsh/start-seen" ) 2>/dev/null; then
    if [[ ${DOTFILES_LANGUAGE:-${LC_ALL:-${LC_MESSAGES:-$LANG}}} == en* ]]; then
      print '  Ctrl-A Keys   Alt-S Start   Alt-H Help   Ctrl-I/E Move   Enter Open   Esc Back'
    else
      print '  Ctrl-A 操作   ⌥ S 开始   ⌥ H 帮助   Ctrl-I/E 选择   回车打开   Esc 返回'
    fi
  fi
fi

# >>> magpie agy >>>
unalias agy 2>/dev/null || true
agy() {
  if [ -x '/Applications/magpie.app/Contents/MacOS/magpie' ]; then '/Applications/magpie.app/Contents/MacOS/magpie' agy run "$@"; else command agy "$@"; fi
}
# <<< magpie agy <<<
