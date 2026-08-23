#!/usr/bin/env sh
set -eu

config_home=${XDG_CONFIG_HOME:-"$HOME/.config"}
theme="liquid-light.conf"

appearance=${TMUX_APPEARANCE:-}
if [ "$appearance" != "light" ] && [ "$appearance" != "dark" ]; then
	if command -v defaults >/dev/null 2>&1; then
		appearance=$(defaults read -g AppleInterfaceStyle 2>/dev/null || true)
		[ "$appearance" = "Dark" ] && appearance=dark || appearance=light
	elif command -v gsettings >/dev/null 2>&1 && gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null | grep -q dark; then
		appearance=dark
	else
		appearance=light
	fi
fi

if [ "$appearance" = "dark" ]; then
	theme="liquid-dark.conf"
fi

theme_path="$config_home/tmux/themes/$theme"
[ -f "$theme_path" ] || exit 0
tmux source-file "$theme_path"
tmux refresh-client -S 2>/dev/null || true
