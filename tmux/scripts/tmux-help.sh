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

# Try display-popup first (tmux 3.2+)
# Use pager inside popup for scrollable content
if tmux display-popup -h 2>&1 | grep -q "usage" 2>/dev/null; then
  tmux display-popup -w 80% -h 70% -E "less -R -X -F '$HELP_FILE'"
else
  # Fallback: show a shortened version in the status area
  tmux display-message -d 8000 "
  TMUX HELP: n← e↓ i↑ o→ | h=new-win | -=split | s=sessions | z=zoom | y=sync | f=fzf"
fi
