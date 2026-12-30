# Read the current shell's regular, global and suffix aliases on demand.
# Render control characters as text. Never run a selected expansion.
aliases() {
  emulate -L zsh
  zmodload zsh/parameter || return 1
  local popup=0
  if [[ $1 == --browse ]]; then popup=1; shift; fi
  local query="$*" group name value kind row result
  local -a rows
  for group kind in aliases '' galiases ' [global]' saliases ' [suffix]'; do
    for name in "${(@okP)group}"; do
      case $group in
        aliases) value=$aliases[$name] ;;
        galiases) value=$galiases[$name] ;;
        saliases) value=$saliases[$name] ;;
      esac
      rows+=("${(V)name}$kind"$'\t'"${(V)value}")
    done
  done
  if [[ -t 0 && -t 1 ]] && (( $+commands[fzf] )); then
    local title='别名 · Aliases' keys='Ctrl-I 上一项   Ctrl-E 下一项   Enter 查看   Esc 返回'
    if [[ ${DOTFILES_LANGUAGE:-${LC_ALL:-${LC_MESSAGES:-$LANG}}} == en* ]]; then
      title='Aliases'; keys='Ctrl-I Previous   Ctrl-E Next   Enter Show   Esc Back'
    fi
    result=$(print -rl -- "$rows[@]" | FZF_DEFAULT_OPTS='' FZF_DEFAULT_OPTS_FILE='' command fzf \
      --border=rounded --border-label=" $title " --header-first --header="$keys" \
      --tabstop=16 --layout=reverse --no-multi --no-sort --pointer='›' --prompt='› ' \
      --bind='tab:up,ctrl-e:down,ctrl-p:up,alt-i:up,alt-e:down' --query="$query") || return 0
    print -r -- "$result"
  else
    for row in "$rows[@]"; do
      [[ ${(L)row} == *"${(L)query}"* ]] && print -r -- "$row"
    done
  fi
  if (( popup )) && [[ -t 0 && -t 1 ]]; then
    print
    print '  Esc / Enter  ·  返回 / Back'
    read -sk1 </dev/tty || :
  fi
  return 0
}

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

# Open-source AI CLI; invoked only on demand so shell startup stays fast.
ai() {
  command -v aichat >/dev/null 2>&1 || {
    print -u2 -- 'AIChat is not installed. On macOS, run: brew install aichat'
    return 127
  }
  command aichat "$@"
}

# Ask for a command suggestion; this prints a proposal and never runs it.
ai-cmd() {
  (( $# )) || { print -u2 -- 'Usage: ai-cmd DESCRIBE WHAT YOU WANT TO DO'; return 2; }
  ai --model magpie:lunflux-deepseek/deepseek-flash --prompt 'You are a cautious zsh helper. Suggest one safe command for the request. Explain briefly. Never execute commands or claim you ran them.' -- "$*"
}

ai-explain() {
  (( $# )) || { print -u2 -- 'Usage: ai-explain COMMAND'; return 2; }
  ai --model magpie:lunflux-deepseek/deepseek-flash --prompt 'Explain this shell command in plain language. Do not run it.' -- "$*"
}

alias rl="echo '' > ${XDG_STATE_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/yazi}/yazi.log; tail -F ${XDG_STATE_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/yazi}/yazi.log"
typeset -g YAZI_SOURCE_DIR="${YAZI_SOURCE_DIR:-$HOME/Desktop/yazi}"
if [[ -x "$YAZI_SOURCE_DIR/target/debug/yazi" ]]; then
  function rr() { DOTFILES_YAZI_BIN="$YAZI_SOURCE_DIR/target/debug/yazi" __dotfiles_yazi_run --clear-cache "$@"; }
fi

# xterm.js-based Tern terminals falsely advertise Kitty shared-memory images.
# Force Yazi's Chafa fallback there; native terminals keep automatic detection.
__dotfiles_yazi_run() {
  emulate -L zsh
  local backend="${DOTFILES_YAZI_IMAGE_BACKEND:-auto}"
  local term_program="${TERM_PROGRAM:l}"
  local yazi_bin="${DOTFILES_YAZI_BIN:-yazi}"
  local force_chafa=0

  case $backend in
    auto)
      case $term_program in
        tern|xterm.js|xtermjs) force_chafa=1 ;;
      esac
      ;;
    chafa) force_chafa=1 ;;
    native) force_chafa=0 ;;
    *) print -u2 -- 'DOTFILES_YAZI_IMAGE_BACKEND must be auto, chafa, or native'; return 2 ;;
  esac

  if (( force_chafa )); then
    command -v chafa >/dev/null 2>&1 || { print -u2 -- 'Chafa is required for safe image previews in this terminal. Install it with: brew install chafa'; return 127; }
    command env TERM=xterm-256color TERM_PROGRAM=Apple_Terminal \
      XDG_SESSION_TYPE= DISPLAY= WAYLAND_DISPLAY= "$yazi_bin" "$@"
  else
    command "$yazi_bin" "$@"
  fi
}

function yazi() { __dotfiles_yazi_run "$@"; }

function y() {
  local tmp cwd result
  tmp="$(mktemp -t yazi-cwd.XXXXXX)" || return
  __dotfiles_yazi_run "$@" --cwd-file="$tmp"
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
      if command herdr --version && command herdr config check; then
        print '  [OK]   Herdr'
      else
        print '  [FAIL] Herdr or config unavailable'; failed=1
      fi
      local ghost=${commands[ghostty]:-/Applications/Ghostty.app/Contents/MacOS/ghostty} dep
      if [[ -x $ghost ]]; then
        if "$ghost" +validate-config; then print '  [OK]   Ghostty config'; else failed=1; fi
      fi
      for dep in fzf jq; do
        (( $+commands[$dep] )) || { print "  [FAIL] $dep unavailable"; failed=1; }
      done
      if [[ -n $ORCA_CLI_COMMAND ]] || (( $+commands[orca] || $+commands[orca-ide] )); then
        print '  [OK]   Orca CLI detected'
      else
        print '  [SKIP] Optional Orca CLI missing'
      fi
      return $failed
      ;;
    *)
      print -rl -- 'Usage: dots doctor' 'Run read-only checks for shell, herdr, and Ghostty configuration.'
      ;;
  esac
}
