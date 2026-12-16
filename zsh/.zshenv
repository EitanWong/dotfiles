# --------------------------------------------------
# XDG / Zsh base
# --------------------------------------------------
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export ZDOTDIR="${ZDOTDIR:-$XDG_CONFIG_HOME/zsh}"
export ZSHAREDIR="${ZSHAREDIR:-$XDG_DATA_HOME/zsh}"
export DOTFILES_CONFIG_HOME="$XDG_CONFIG_HOME"
export GH_CONFIG_DIR="${GH_CONFIG_DIR:-$XDG_CONFIG_HOME/gh}"

# mdcat cannot inspect the outer terminal from inside tmux.
if [[ "${TERM_PROGRAM:-}" == ghostty ]]; then
  export MDCAT_IMAGE_PROTOCOL=kitty
fi

# Homebrew keg-only toolchains and user runtimes installed by install.sh.
for __brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  if [[ -x "$__brew" ]]; then
    __prefix="${__brew%/bin/brew}"
    path=("$__prefix/bin" "$__prefix/sbin" $path)
    for __tool in rustup openjdk@21 dotnet@8 ruby@3.4; do
      [[ -d "$__prefix/opt/$__tool/bin" ]] && path=("$__prefix/opt/$__tool/bin" $path)
    done
    if [[ -d "$__prefix/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home" ]]; then
      export JAVA_HOME="$__prefix/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"
    elif [[ -d "$__prefix/opt/openjdk@21/libexec" ]]; then
      export JAVA_HOME="$__prefix/opt/openjdk@21/libexec"
    fi
    [[ -d "$__prefix/opt/dotnet@8/libexec" ]] && export DOTNET_ROOT="$__prefix/opt/dotnet@8/libexec"
    break
  fi
done
for __bin in "$HOME/.cargo/bin" "$HOME/.pixi/bin" "$HOME/.local/bin"; do
  [[ -d "$__bin" ]] && path=("$__bin" $path)
done
typeset -U path PATH
export PATH
unset __brew __prefix __tool __bin

# History
export HISTFILE="$XDG_STATE_HOME/zsh/history"
export HISTSIZE=50000
export SAVEHIST=50000

# Zsh related
export KEYTIMEOUT=10
export HISTORY_SUBSTRING_SEARCH_PREFIXED=1

# --------------------------------------------------
# Temporary variables for other tools
# --------------------------------------------------
typeset -g __TREE_IGNORE
typeset -g __FD_COMMAND

__TREE_IGNORE="-I '.git' -I '*.py[co]' -I '__pycache__'"
__FD_COMMAND="-L -H --no-ignore-vcs ${__TREE_IGNORE//-I/-E}"

# --------------------------------------------------
# Software specific
# --------------------------------------------------
export EDITOR="nvim"
export VISUAL="nvim"

export BAT_THEME="ansi"
export HOMEBREW_NO_ANALYTICS=1
export HOMEBREW_DOWNLOAD_CONCURRENCY=8
if [[ -z "${PNPM_HOME:-}" ]]; then
  if [[ "$(uname -s 2>/dev/null || true)" == "Darwin" ]]; then
    export PNPM_HOME="$HOME/Library/pnpm"
  else
    export PNPM_HOME="$XDG_DATA_HOME/pnpm"
  fi
fi

# Unity CLI for interactive shells and automation tools.
if [[ -r "$HOME/.unity/env" ]]; then
  . "$HOME/.unity/env"
fi

[[ -f "$XDG_CONFIG_HOME/less/.lesskey" ]] && export LESSKEYIN="$XDG_CONFIG_HOME/less/.lesskey"
export LESSHISTFILE="$XDG_STATE_HOME/less/history"
export LESS="-i -J -g"

# Use the first clipboard command available on macOS, Linux, or WSL.
if [[ -z "${DOTFILES_CLIPBOARD_COPY:-}" ]]; then
  if command -v pbcopy >/dev/null 2>&1; then
    export DOTFILES_CLIPBOARD_COPY="pbcopy"
  elif command -v wl-copy >/dev/null 2>&1; then
    export DOTFILES_CLIPBOARD_COPY="wl-copy"
  elif command -v xclip >/dev/null 2>&1; then
    export DOTFILES_CLIPBOARD_COPY="xclip -selection clipboard"
  elif command -v xsel >/dev/null 2>&1; then
    export DOTFILES_CLIPBOARD_COPY="xsel --clipboard --input"
  elif command -v clip.exe >/dev/null 2>&1; then
    export DOTFILES_CLIPBOARD_COPY="clip.exe"
  else
    export DOTFILES_CLIPBOARD_COPY="cat >/dev/null"
  fi
fi

if command -v fd >/dev/null 2>&1; then
  export FZF_DEFAULT_COMMAND="fd --type f --hidden --exclude .git --exclude node_modules --exclude .venv --exclude .cache --exclude .next --exclude target --exclude dist --exclude __pycache__ --exclude .pytest_cache --exclude .terraform"
  export FZF_ALT_C_COMMAND="fd --type d --hidden --exclude .git --exclude node_modules --exclude .venv --exclude .cache --exclude .next --exclude target --exclude dist --exclude __pycache__ --exclude .pytest_cache --exclude .terraform"
elif command -v fdfind >/dev/null 2>&1; then
  export FZF_DEFAULT_COMMAND="fdfind --type f --hidden --exclude .git --exclude node_modules --exclude .venv --exclude .cache --exclude .next --exclude target --exclude dist --exclude __pycache__ --exclude .pytest_cache --exclude .terraform"
  export FZF_ALT_C_COMMAND="fdfind --type d --hidden --exclude .git --exclude node_modules --exclude .venv --exclude .cache --exclude .next --exclude target --exclude dist --exclude __pycache__ --exclude .pytest_cache --exclude .terraform"
elif command -v rg >/dev/null 2>&1; then
  export FZF_DEFAULT_COMMAND="rg --files --hidden -g !.git -g !node_modules -g !.venv -g !.cache -g !.next -g !target -g !dist -g !__pycache__ -g !.pytest_cache -g !.terraform"
fi
# FZF uses terminal ANSI slots so its picker follows Ghostty's appearance.
export FZF_DEFAULT_OPTS="
--layout=reverse --ansi --info=inline-right
--prompt='› ' --pointer='›' --marker='•'
--bind=\"alt-n:backward-char,alt-o:forward-char,alt-i:up,alt-e:down,ctrl-p:up,ctrl-e:down,ctrl-n:backward-char,ctrl-o:forward-char,ctrl-b:backward-word,ctrl-j:forward-word,tab:toggle+down,shift-tab:toggle+up,ctrl-a:select-all,ctrl-r:toggle-all,ctrl-y:execute-silent(printf '%s' {} | ${DOTFILES_CLIPBOARD_COPY})\"
--border=rounded --padding=1 --margin=1 --scrollbar=▌
--color=fg:-1,bg:-1,hl:4,fg+:-1,bg+:-1,hl+:4,border:8,label:4,prompt:4,pointer:4,marker:2,spinner:4,header:8"

export FZF_TMUX_OPTS="-p 80%"


# Cleanup temporary vars
unset __TREE_IGNORE
unset __FD_COMMAND


# ClaudeCode

# Unity CLI
if [ -f "/Users/eitan/.unity/env" ]; then . "/Users/eitan/.unity/env"; fi
