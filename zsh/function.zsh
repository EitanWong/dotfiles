# Alias
alias ..="cd .."
alias ...="cd ../.."
alias ~="cd ~"
alias -- -="cd -"

alias p="pwd"
alias v="nvim"
alias c="clear"
alias h="history 1"
if command -v eza >/dev/null 2>&1; then
  alias l="eza -al --icons --group-directories-first"
  alias ll="eza -a --icons --group-directories-first"
else
  alias l="ls -al"
  alias ll="ls -a"
fi
# 有 kitty 终端时启用 kitty ssh（看图传输等功能）
if command -v kitty &>/dev/null; then
    alias ssh="kitty +kitten ssh"
fi
command -v dust >/dev/null 2>&1 && alias du="dust -r"
alias tree="noglob tree -aC"
if command -v sips >/dev/null 2>&1; then
  alias icpng="mkdir -p converted-images; sips -s format png * --out converted-images"
  alias icjpg="mkdir -p converted-images; sips -s format jpeg * --out converted-images"
fi

command -v lazygit >/dev/null 2>&1 && alias g='lazygit'
alias gs="git status"
alias ga="git add -A"
alias gc="git commit -v"
alias gc!="git commit -v --amend --no-edit"
alias gl="git pull"
alias gp="git push"
alias gp!="git push --force-with-lease"
alias gcl="git clone --depth 1 --single-branch"
alias gf="git fetch --all"
alias gb="git branch"
alias gr="git rebase"
alias gt='cd "$(git rev-parse --show-toplevel)"'

mkcd() { emulate -L zsh; [[ -n $1 ]] || { print -u2 'Usage: mkcd DIRECTORY'; return 2; }; mkdir -p -- "$1" && builtin cd -- "$1"; }
take() { mkcd "$@"; }
reload() { exec zsh; }
path() { print -rl -- ${(s.:.)PATH}; }
whereami() { print -r -- "$(pwd)"; [[ -n ${TMUX:-} ]] && print -r -- "tmux  $(tmux display-message -p '#S:#W')"; }
extract() {
  emulate -L zsh
  [[ -f $1 ]] || { print -u2 'Usage: extract ARCHIVE'; return 2; }
  case $1 in
    *.tar.gz|*.tgz) command tar -xzf "$1" ;;
    *.tar.bz2|*.tbz2) command tar -xjf "$1" ;;
    *.tar.xz|*.txz) command tar -xJf "$1" ;;
    *.tar) command tar -xf "$1" ;;
    *.zip) command unzip "$1" ;;
    *.gz) command gunzip "$1" ;;
    *.bz2) command bunzip2 "$1" ;;
    *.xz) command unxz "$1" ;;
    *) print -u2 -- "Unsupported archive: $1"; return 1 ;;
  esac
}

alias rl="echo '' > ${XDG_STATE_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/yazi}/yazi.log; tail -F ${XDG_STATE_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/yazi}/yazi.log"
typeset -g YAZI_SOURCE_DIR="${YAZI_SOURCE_DIR:-$HOME/Desktop/yazi}"
if [[ -x "$YAZI_SOURCE_DIR/target/debug/yazi" ]]; then
  alias rr="$YAZI_SOURCE_DIR/target/debug/yazi --clear-cache"
fi

function y() {
  local tmp cwd result
  tmp="$(mktemp -t yazi-cwd.XXXXXX)" || return
  command yazi "$@" --cwd-file="$tmp"
  result=$?
  cwd="$(cat -- "$tmp")"
  rm -f -- "$tmp"
  if (( result == 0 )) && [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
    builtin cd -- "$cwd"
  fi
  return "$result"
}

function r() {
  if [[ ! -d "$YAZI_SOURCE_DIR" || ! -x "$(command -v cargo 2>/dev/null)" ]]; then
    print -u2 "Local Yazi source tree is not installed"
    return 1
  fi
  local old="$PWD"
	cd "$YAZI_SOURCE_DIR" && cargo build -p yazi-fm
	cd "$old"
	RUST_BACKTRACE=1 YAZI_LOG=debug "$YAZI_SOURCE_DIR/target/debug/yazi" "$@"
}

function gpr() {
	local username=$(git config user.name)
	if [ -z "$username" ]; then
		echo "Please set your git username"
		return 1
	fi

	local origin=$(git config remote.origin.url)
	if [ -z "$origin" ]; then
		echo "No remote origin found"
		return 1
	fi

	local remote_username=$(basename $(dirname $origin))
	if [ "$remote_username" != "$username" ]; then
		local new_origin=${origin/\/$remote_username\//\/$username\/}
		new_origin=${new_origin/https:\/\/github.com\//git@github.com:/}

		git config remote.origin.url $new_origin
		git remote remove upstream > /dev/null 2>&1
		git remote add upstream $origin
	fi

	git checkout -b "pr-$(openssl rand -hex 4)"
}

# Change Yazi's CWD to PWD on subshell exit
if [[ -n "$YAZI_ID" ]]; then
	function _yazi_cd() {
		ya emit cd "$PWD"
	}
	add-zsh-hook zshexit _yazi_cd
fi
alias find="noglob find"
alias rg="noglob rg"
alias fd="noglob fd"
alias brew="noglob brew"

# Sleep toggle: keep macOS awake, display can sleep.
# These functions are omitted on hosts without pmset.
# ═══════════════════════════════════════════════════

if command -v pmset >/dev/null 2>&1; then

_sleep_savefile="/tmp/.pmset-saved.txt"

# Save current sleep settings
_sleep_save() {
  pmset -g | awk '/^\s+(sleep|displaysleep|hibernatemode)\s+/ {print $1, $2}' > "$_sleep_savefile"
}

# Restore saved settings
_sleep_restore() {
  if [[ ! -f "$_sleep_savefile" ]]; then
    echo "No saved settings found. Nothing to restore."
    return 1
  fi
  while read -r key val; do
    sudo pmset -a "$key" "$val"
  done < "$_sleep_savefile"
  rm -f "$_sleep_savefile"
}

# Show current sleep status
_sleep_status() {
  echo "Current power settings:"
  pmset -g | awk '/^\s+(sleep|displaysleep|hibernatemode)\s+/ {printf "  \033[1m%s\033[0m %s\n", $1, $2}'
}

# --- Public commands ---

no-sleep() {
  _sleep_save
  sudo pmset -a sleep 0          # system never sleeps
  sudo pmset -a displaysleep 5   # display off after 5 min
  sudo pmset -a hibernatemode 0  # no hibernation
  echo "✅ System sleep disabled (agents can run)"
  echo "   Display will turn off after 5 min"
  echo "   Run \`sleep-restore\` to restore"
}

sleep-restore() {
  _sleep_restore && echo "✅ Sleep settings restored" || _sleep_status
}

sleep-status() {
  _sleep_status
}
fi

# Read-only dotfiles health check.
function dots() {
  emulate -L zsh
  local action=$1
  [[ -n $action ]] || action=help
  case $action in
    doctor)
      local root=$HOME/.config
      local failed=0
      print 'Dotfiles health'
      if zsh -n $root/zsh/.zshrc; then print '  [OK]   zsh syntax'; else print '  [FAIL] zsh syntax'; failed=1; fi
      if tmux list-sessions >/dev/null 2>&1; then
        if tmux list-keys -T prefix C-s | grep -q display-popup; then
          print '  [OK]   tmux Ctrl-S session picker'
        else
          print '  [FAIL] tmux Ctrl-S session picker'; failed=1
        fi
      else
        print '  [SKIP] No running tmux server'
      fi
      if [[ -f $root/ghostty/themes/liquid-light.conf ]]; then print '  [OK]   Ghostty light theme'; else print '  [FAIL] Ghostty light theme'; failed=1; fi
      return $failed
      ;;
    *)
      print -rl -- 'Usage: dots doctor' 'Run read-only checks for shell, tmux, and Ghostty configuration.'
      ;;
  esac
}
