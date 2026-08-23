#!/usr/bin/env sh
# Install the portable dotfiles on macOS, Linux, or a Unix-like shell.
set -eu

repo_dir=$(dirname -- "$0")
repo_root=$(cd -P -- "$repo_dir" && pwd)
config_home=${XDG_CONFIG_HOME:-"$HOME/.config"}
backup_suffix=".backup.$(date +%Y%m%d%H%M%S)"

backup_path() {
  path=$1
  if [ -e "$path" ] || [ -L "$path" ]; then
    mv "$path" "$path$backup_suffix"
    printf 'backup: %s\n' "$path$backup_suffix"
  fi
}

link_component() {
  name=$1
  source="$repo_root/$name"
  target="$config_home/$name"
  [ -e "$source" ] || return 0
  [ "$source" = "$target" ] && return 0
  if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
    return 0
  fi
  backup_path "$target"
  mkdir -p "$(dirname "$target")"
  ln -s "$source" "$target"
}

mkdir -p "$config_home"
for component in ghostty git gh lazygit nvim tmux yazi zsh; do
  link_component "$component"
done

if [ ! -L "$config_home/starship.toml" ] || [ "$(readlink "$config_home/starship.toml")" != "$repo_root/starship.toml" ]; then
  backup_path "$config_home/starship.toml"
  ln -s "$repo_root/starship.toml" "$config_home/starship.toml"
fi

if [ ! -L "$HOME/.zshenv" ] || [ "$(readlink "$HOME/.zshenv")" != "$repo_root/zsh/.zshenv" ]; then
  backup_path "$HOME/.zshenv"
  ln -s "$repo_root/zsh/.zshenv" "$HOME/.zshenv"
fi

git config --global core.excludesFile "$config_home/git/ignore"

if [ "$(uname -s 2>/dev/null || true)" = "Darwin" ]; then
  cp "$repo_root/ghostty/config.macos" "$repo_root/ghostty/config.local"
else
  rm -f "$repo_root/ghostty/config.local"
fi

find "$repo_root/tmux/scripts" -type f -name '*.sh' -exec chmod +x {} +

printf 'installed dotfiles from %s\n' "$repo_root"
printf 'config home: %s\n' "$config_home"
printf 'restart your shell to load zsh settings\n'
