#!/bin/sh
# Exercise shortcuts only in a disposable, named Herdr session.
set -eu
tmp=$(mktemp -d /tmp/herdr-help.XXXXXX)
session=shortcuts-$$
h() { herdr --session "$session" "$@"; }
cleanup() {
  h server stop >/dev/null 2>&1 || :
  wait "$server" || :
  herdr session delete "$session" >/dev/null 2>&1 || :
  rm -rf -- "$tmp"
}
mkdir "$tmp/path-example"
h server >"$tmp/server.log" 2>&1 &
server=$!
trap cleanup EXIT
for _ in $(seq 1 50); do h pane list >"$tmp/panes" 2>/dev/null && break; sleep 0.1; done
nvim=$(h workspace create --cwd "$tmp" --focus | jq -er .result.root_pane.pane_id)
yazi=$(h tab create --cwd "$tmp" | jq -er .result.root_pane.pane_id)
zsh=$(h tab create --env LC_ALL=C --env XDG_STATE_HOME="$tmp/zsh-state" | jq -er .result.root_pane.pane_id)
sleep 1
h pane run "$nvim" 'env NVIM_SKIP_PLUGIN_INSTALL=1 NVIM_SKIP_TOOL_INSTALL=1 nvim -i NONE' >/dev/null
h pane run "$yazi" yazi >/dev/null
pane() { case $1 in nvim) id=$nvim;; yazi) id=$yazi;; zsh) id=$zsh;; esac; }
send() {
  pane "$1"; shift
  if [ "$1" = -l ]; then h pane send-text "$id" "$2" >/dev/null
  else h pane send-keys "$id" "$@" >/dev/null; fi
}
expect() {
  pane "$1"
  for _ in $(seq 1 22); do
    h pane read "$id" --source visible --format text --raw | rg -Fq -- "$2" && return 0
    sleep 0.2
  done
  h pane read "$id" --source visible --format text --raw >&2
  echo "Missing in $1: $2" >&2; exit 1
}
sleep 1
send nvim Alt+h
expect nvim 'Search shortcuts'
send nvim h
expect nvim 'Neovim Keymaps'
send nvim -l 'Find files'
expect nvim 'Find files'
send nvim Escape

send yazi g
expect yazi 'Git files'
send yazi Space
expect yazi 'Change directory:'
send yazi -l "$tmp/path-ex"
expect yazi 'path-example/'
send yazi Tab
expect yazi "${tmp##*/}/path-example/"
touch "$tmp/path-example/directory-entered"
sleep 0.4
send yazi Enter
expect yazi directory-entered
send yazi Alt+h
expect yazi 'Next file'

send zsh -l 'print -r -- beforeafter'
send zsh Left Left Left Left Left Alt+h
expect zsh 'Esc Back'
send zsh Escape
sleep 0.3
send zsh -l '-'
send zsh Enter
expect zsh 'before-after'
send zsh -l 'dothelp he'
send zsh Tab
expect zsh 'herdr'
send zsh Enter
expect zsh 'Herdr workspaces'
send zsh -l 'dothelp ya'
send zsh Tab
expect zsh 'yazi'
send zsh Enter
expect zsh 'Yazi shortcuts'
printf '%s\n' 'Shortcut help: Neovim Alt+h and search, Yazi prefix and path completion, Zsh Alt+h and dothelp completion OK.'
