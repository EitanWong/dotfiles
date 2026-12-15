#!/usr/bin/env sh
set -eu
script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
appearance=${TMUX_APPEARANCE:-${DOTFILES_APPEARANCE:-${1:-}}}
case "$appearance" in light|dark) ;; *) appearance=$(sh "$script_dir/detect-appearance.sh") ;; esac
# TMUX identifies the originating socket even for a separately named server.
current=$(tmux show-option -gqv @dotfiles-appearance 2>/dev/null || true)
[ "$current" != "$appearance" ] || exit 0
tmux source-file "$script_dir/../themes/liquid-$appearance.conf"
tmux set-option -g @dotfiles-appearance "$appearance"
tmux refresh-client -S 2>/dev/null || true
