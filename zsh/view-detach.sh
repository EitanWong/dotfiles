#!/bin/sh
set -eu
view=$1
base=$2
case "$view" in dotview-*) ;; *) exit 1;; esac
test "$(tmux display-message -p -t "$view:" '#{session_group}')" = "$base" || exit 0
win=$(tmux display-message -p -t "$view:" '#{window_index}')
if [ "$(tmux display-message -p -t "$base:" '#{session_attached}')" = 0 ]; then
  tmux select-window -t "$base:$win" || :
fi
tmux set-option -t "$view" destroy-unattached keep-last
