#!/bin/sh
set -eu

config_home=${XDG_CONFIG_HOME:-"$HOME/.config"}
theme="liquid-light.conf"

appearance=${TMUX_APPEARANCE:-}
if [ "$appearance" != "light" ] && [ "$appearance" != "dark" ]; then
	appearance=$(defaults read -g AppleInterfaceStyle 2>/dev/null || true)
	[ "$appearance" = "Dark" ] && appearance=dark || appearance=light
fi

if [ "$appearance" = "dark" ]; then
	theme="liquid-dark.conf"
fi

tmux source-file "$config_home/tmux/themes/$theme"
tmux refresh-client -S 2>/dev/null || true
