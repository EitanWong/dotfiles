#!/usr/bin/env sh
set -eu
case "${DOTFILES_APPEARANCE:-auto}" in light|dark) printf '%s\n' "$DOTFILES_APPEARANCE"; exit ;; esac
if [ "$(uname -s)" = Darwin ]; then
  if defaults read -g AppleInterfaceStyle 2>/dev/null | grep -qi dark; then echo dark; else echo light; fi
  exit
fi
if command -v dbus-send >/dev/null 2>&1; then
  scheme=$(dbus-send --session --print-reply=literal --reply-timeout=1000 \
    --dest=org.freedesktop.portal.Desktop /org/freedesktop/portal/desktop \
    org.freedesktop.portal.Settings.Read string:org.freedesktop.appearance string:color-scheme 2>/dev/null || true)
  case "$scheme" in *'uint32 1'*) echo dark; exit ;; *'uint32 2'*) echo light; exit ;; esac
fi
if command -v gsettings >/dev/null 2>&1; then
  scheme=$(gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null || true)
  case "$scheme" in *dark*) echo dark; exit ;; *light*) echo light; exit ;; esac
fi
if command -v reg.exe >/dev/null 2>&1; then
  scheme=$(reg.exe query 'HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize' /v AppsUseLightTheme 2>/dev/null || true)
  case "$scheme" in *0x0*) echo dark; exit ;; *0x1*) echo light; exit ;; esac
fi
case "${COLORFGBG:-}" in *';7'|*';15') echo light ;; *) echo dark ;; esac
