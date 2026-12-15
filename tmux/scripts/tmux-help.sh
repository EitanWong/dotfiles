#!/usr/bin/env bash
# tmux-help.sh — show formatted keybinding reference in a popup
# Uses display-popup (tmux 3.2+) with graceful fallback to display-message
#
# Relies on: tmux-help.txt in the same directory

HELP_FILE="$(cd "$(dirname "$0")" && pwd)/tmux-help.txt"

if [ ! -f "$HELP_FILE" ]; then
  tmux display-message -d 5000 "Error: help file not found at $HELP_FILE"
  exit 1
fi

# The configuration requires tmux 3.6+, which supports display-popup.
printf -v quoted_help '%q' "$HELP_FILE"
exec tmux display-popup -w 80% -h 70% -E "less -R -X -F $quoted_help"
