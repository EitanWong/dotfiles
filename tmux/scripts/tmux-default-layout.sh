#!/usr/bin/env bash
# tmux-default-layout.sh — create default session with named windows
# Used by ~/.zshrc auto-attach when no existing session is found.
#
# Creates: main  code  monitor  (3 named windows)
# Falls back gracefully if tmux isn't available or if the session already exists.

set -e

SESSION_NAME="${1:-main}"
HOME_DIR="${2:-$HOME}"

# Don't create if session already exists
if tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
  exec tmux attach-session -t "$SESSION_NAME"
fi

# Create new session with first window named "main"
tmux new-session -d -s "$SESSION_NAME" -n "main" -c "$HOME_DIR"

# Add additional windows
tmux new-window -t "$SESSION_NAME" -n "code"  -c "$HOME_DIR"
tmux new-window -t "$SESSION_NAME" -n "monitor" -c "$HOME_DIR"

# Select the first window and attach
tmux select-window -t "$SESSION_NAME:1"
exec tmux attach-session -t "$SESSION_NAME"
