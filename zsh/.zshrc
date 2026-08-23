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
# Prefer Homebrew when it exists, regardless of its installation prefix.
if command -v brew >/dev/null 2>&1; then
  __ZSH_BREW_BIN="$(brew --prefix 2>/dev/null)/bin"
  __ZSH_BREW_SBIN="$(brew --prefix 2>/dev/null)/sbin"
  [[ -d "$__ZSH_BREW_BIN" ]] && path=("$__ZSH_BREW_BIN" $path)
  [[ -d "$__ZSH_BREW_SBIN" ]] && path=("$__ZSH_BREW_SBIN" $path)
  unset __ZSH_BREW_BIN __ZSH_BREW_SBIN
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

# Detect a usable Homebrew prefix without assuming a macOS architecture.
__detect_brew_prefix() {
  if [[ -n "${__ZSH_BREW_PREFIX:-}" ]]; then
    print -r -- "$__ZSH_BREW_PREFIX"
    return 0
  fi

  if command -v brew >/dev/null 2>&1; then
    __ZSH_BREW_PREFIX="$(brew --prefix 2>/dev/null)"
  else
    __ZSH_BREW_PREFIX=""
  fi

  print -r -- "$__ZSH_BREW_PREFIX"
}

# Return first existing file from candidates.
__first_existing_file() {
  local candidate
  for candidate in "$@"; do
    [[ -f "$candidate" ]] && { print -r -- "$candidate"; return 0; }
  done
  return 1
}

# Return first existing dir from candidates.
__first_existing_dir() {
  local candidate
  for candidate in "$@"; do
    [[ -d "$candidate" ]] && { print -r -- "$candidate"; return 0; }
  done
  return 1
}

# Source the first matching file. Quiet by default.
# Usage:
#   __source_first "label" "/path/a" "/path/b"
__source_first() {
  local label="$1"
  shift

  local target
  target="$(__first_existing_file "$@")" || return 1
  source "$target"
}

# Prepend the first matching dir into fpath
# Usage:
#   __prepend_fpath_first "label" "/dir/a" "/dir/b"
__prepend_fpath_first() {
  local label="$1"
  shift

  local target
  target="$(__first_existing_dir "$@")" || return 1
  fpath=("$target" $fpath)
}

# Detect a light/dark preference without assuming a particular desktop.
__dotfiles_detect_appearance() {
  local requested="${DOTFILES_APPEARANCE:-}"
  if [[ "$requested" == light || "$requested" == dark ]]; then
    print -r -- "$requested"
    return 0
  fi

  if command -v defaults >/dev/null 2>&1; then
    if [[ "$(defaults read -g AppleInterfaceStyle 2>/dev/null || true)" == "Dark" ]]; then
      print -r -- dark
    else
      print -r -- light
    fi
    return 0
  fi

  if command -v gsettings >/dev/null 2>&1; then
    local scheme
    scheme="$(gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null || true)"
    [[ "$scheme" == *dark* ]] && print -r -- dark && return 0
    scheme="$(gsettings get org.gnome.desktop.interface gtk-theme 2>/dev/null || true)"
    [[ "$scheme" == *[Dd]ark* ]] && print -r -- dark && return 0
  fi

  if [[ "${COLORFGBG:-}" == *\;0 ]]; then
    print -r -- dark
  else
    print -r -- light
  fi
}

# ==================================================
# Common locations
# ==================================================
typeset -g BREW_PREFIX
BREW_PREFIX="$(__detect_brew_prefix)"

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
typeset -g ZSH_COMPDUMP="$ZSHAREDIR/.zcompdump"

# zsh-completions (directory -> fpath) — 必须在 compinit 之前，否则缓存不完整
__prepend_fpath_first "zsh-completions" \
  "$ZSH_PLUGIN_ROOT_BREW/zsh-completions/src" \
  "$ZSH_PLUGIN_ROOT_XDG/zsh-completions/src"

compinit -d "$ZSH_COMPDUMP"
zle -N edit-command-line

# fzf:
# Official modern integration is `source <(fzf --zsh)` when fzf exists.
# Fallback to static scripts if command is unavailable but files exist.
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
else
  [[ $- == *i* ]] && __source_first "fzf completion" \
    "$ZSH_PLUGIN_ROOT_BREW/fzf/shell/completion.zsh" \
    "$ZSH_PLUGIN_ROOT_BREW/fzf/completion.zsh" \
    "$ZSH_PLUGIN_ROOT_XDG/fzf/completion.zsh"

  __source_first "fzf key-bindings" \
    "$ZSH_PLUGIN_ROOT_BREW/fzf/shell/key-bindings.zsh" \
    "$ZSH_PLUGIN_ROOT_BREW/fzf/key-bindings.zsh" \
    "$ZSH_PLUGIN_ROOT_XDG/fzf/key-bindings.zsh"
fi

# autosuggestions
__source_first "zsh-autosuggestions" \
  "$ZSH_PLUGIN_ROOT_BREW/zsh-autosuggestions/zsh-autosuggestions.zsh" \
  "$ZSH_PLUGIN_ROOT_XDG/zsh-autosuggestions/zsh-autosuggestions.zsh"

# history substring search
__source_first "zsh-history-substring-search" \
  "$ZSH_PLUGIN_ROOT_BREW/zsh-history-substring-search/zsh-history-substring-search.zsh" \
  "$ZSH_PLUGIN_ROOT_XDG/zsh-history-substring-search/zsh-history-substring-search.zsh"

# syntax highlighting should be loaded near the end
__source_first "zsh-syntax-highlighting" \
  "$ZSH_PLUGIN_ROOT_BREW/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" \
  "$ZSH_PLUGIN_ROOT_XDG/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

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
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'

# ==================================================
# Completion styles
# ==================================================
zstyle ":completion:*:*:*:*:*" menu select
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
zstyle ":completion:*:descriptions" format "%F{blue}%B%d%b%f"
zstyle ":completion:*:warnings" format "%F{red}%Bno matches%b%f"
zstyle ":completion:*" rehash true

# ==================================================
# Your local config files (guarded)
# ==================================================
[[ -f "$ZDOTDIR/keymap.zsh" ]] && source "$ZDOTDIR/keymap.zsh"



# ═══════════════════════════════════════════════════════════════════
# Tmux auto-attach (interactive terminals auto-enter tmux)
# Uses default layout script to create named windows on first start.
# ═══════════════════════════════════════════════════════════════════
if [[ -z "$TMUX" ]] && [[ -n "$PS1" ]] && command -v tmux >/dev/null 2>&1; then
  # Try to attach existing session; if none, create default layout
  tmux attach-session 2>/dev/null || exec "$XDG_CONFIG_HOME/tmux/scripts/tmux-default-layout.sh" main
fi
[[ -f "$ZDOTDIR/tabtab/pnpm.zsh" ]] && source "$ZDOTDIR/tabtab/pnpm.zsh"
[[ -f "$ZDOTDIR/function.zsh" ]] && source "$ZDOTDIR/function.zsh"

# Yazi cannot query Ghostty's background through tmux reliably. Give it a
# tiny appearance-specific config overlay while reusing the real config tree.
__yazi_appearance_config() {
  local mode root source item
  mode="${YAZI_APPEARANCE:-}"
  if [[ "$mode" != light && "$mode" != dark ]]; then
    mode="$(__dotfiles_detect_appearance)"
  fi

  if [[ -n "${YAZI_CONFIG_HOME:-}" ]]; then
    print -r -- "$YAZI_CONFIG_HOME"
    return 0
  fi

  source="${XDG_CONFIG_HOME:-$HOME/.config}/yazi"
  root="${XDG_CACHE_HOME:-$HOME/.cache}/yazi/appearance-$mode/yazi"
  mkdir -p "$root"
  for item in init.lua keymap.toml yazi.toml package.toml cspell.json plugins flavors; do
    [[ -e "$source/$item" || -L "$source/$item" ]] || continue
    ln -sfn "$source/$item" "$root/$item"
  done

  {
    print -r -- '"$schema" = "https://yazi-rs.github.io/schemas/theme.json"'
    print -r -- ''
    print -r -- '[flavor]'
    print -r -- "dark = \"apple-$mode\""
    print -r -- "light = \"apple-$mode\""
  } >| "$root/theme.toml"
  print -r -- "$root"
}

yazi() {
  local config_home
  config_home="$(__yazi_appearance_config)" || return
  env YAZI_CONFIG_HOME="$config_home" command yazi "$@"
}

# ==================================================
# Tool init
# ==================================================
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

# ==================================================
# Cleanup helper functions / temp vars
# ==================================================
unset BREW_PREFIX
unset ZSH_PLUGIN_ROOT_XDG
unset ZSH_PLUGIN_ROOT_BREW

unfunction __detect_brew_prefix
unfunction __first_existing_file
unfunction __first_existing_dir
unfunction __source_first
unfunction __prepend_fpath_first
