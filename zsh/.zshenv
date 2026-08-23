# --------------------------------------------------
# XDG / Zsh base
# --------------------------------------------------
export ZDOTDIR="$HOME/.config/zsh"
export ZSHAREDIR="$HOME/.local/share/zsh"

# History
export HISTFILE="$ZDOTDIR/.history"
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
export PNPM_HOME="$HOME/Library/pnpm"

# Unity CLI for interactive shells and automation tools.
if [[ -r "$HOME/.unity/env" ]]; then
  . "$HOME/.unity/env"
fi

export LESSKEYIN="$HOME/.config/less/.lesskey"
export LESSHISTFILE="$HOME/.config/less/.lesshst"
export LESS="-i -J -g"

export FZF_DEFAULT_COMMAND="fd $__FD_COMMAND"
# FZF uses terminal ANSI slots so its picker follows Ghostty's appearance.
export FZF_DEFAULT_OPTS="
--layout=reverse --ansi --info=inline-right
--prompt='› ' --pointer='›' --marker='•'
--bind=ctrl-i:up,ctrl-e:down,ctrl-n:backward-char,ctrl-o:forward-char,ctrl-b:backward-word,ctrl-j:forward-word,tab:toggle+down,shift-tab:toggle+up,ctrl-a:select-all,ctrl-r:toggle-all,ctrl-y:execute:echo\ -n\ {}\ \|\ pbcopy
--border=rounded --padding=1 --margin=1 --scrollbar=▌
--color=fg:-1,bg:-1,hl:4,fg+:-1,bg+:-1,hl+:4,border:8,label:4,prompt:4,pointer:4,marker:2,spinner:4,header:8"

export FZF_TMUX_OPTS="-p 80%"
export FZF_ALT_C_COMMAND="fd --type d --hidden --follow --exclude .git --exclude node_modules --max-depth 8"

# zcompile optimization for faster zsh startup
if [[ ! -f "$ZDOTDIR/.zshrc.zwc" || "$ZDOTDIR/.zshrc" -nt "$ZDOTDIR/.zshrc.zwc" ]]; then
  zcompile "$ZDOTDIR/.zshrc" 2>/dev/null
fi
# Cleanup temporary vars
unset __TREE_IGNORE
unset __FD_COMMAND


# ClaudeCode
