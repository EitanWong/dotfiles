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

install_markdown_tools() {
  os=$(uname -s 2>/dev/null || true)
  if command -v brew >/dev/null 2>&1; then
    brew install glow mdcat chafa
  elif [ "$os" = Darwin ] && command -v port >/dev/null 2>&1; then
    sudo port install glow mdcat chafa
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --needed glow mdcat chafa
  elif command -v xbps-install >/dev/null 2>&1; then
    sudo xbps-install -y glow mdcat chafa
  elif command -v zypper >/dev/null 2>&1; then
    sudo zypper --non-interactive install glow mdcat chafa
  elif command -v apk >/dev/null 2>&1; then
    sudo apk add glow mdcat chafa
  elif command -v pkg >/dev/null 2>&1 && [ "$os" = FreeBSD ]; then
    sudo pkg install -y glow mdcat chafa
  elif command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update
    sudo apt-get install -y ca-certificates curl gnupg
    sudo install -d -m 0755 /etc/apt/keyrings
    curl -fsSL https://repo.charm.sh/apt/gpg.key | sudo gpg --dearmor --yes -o /etc/apt/keyrings/charm.gpg
    printf '%s\n' 'deb [signed-by=/etc/apt/keyrings/charm.gpg] https://repo.charm.sh/apt/ * *' | sudo tee /etc/apt/sources.list.d/charm.list >/dev/null
    sudo apt-get install -y glow mdcat chafa
  elif command -v dnf >/dev/null 2>&1; then
    sudo tee /etc/yum.repos.d/charm.repo >/dev/null <<'REPO'
[charm]
name=Charm
baseurl=https://repo.charm.sh/yum/
enabled=1
gpgcheck=1
gpgkey=https://repo.charm.sh/yum/gpg.key
REPO
    sudo dnf install -y glow mdcat chafa
  elif command -v nix >/dev/null 2>&1; then
    nix profile install nixpkgs#glow nixpkgs#mdcat nixpkgs#chafa
  else
    printf 'Cannot install Glow and mdcat automatically: install Homebrew, MacPorts, apt, dnf, pacman, zypper, apk, xbps, FreeBSD pkg, or Nix first.\n' >&2
    return 1
  fi

  command -v glow >/dev/null 2>&1 || { printf 'glow installation did not put glow on PATH\n' >&2; return 1; }
  command -v mdcat >/dev/null 2>&1 || { printf 'mdcat installation did not put mdcat on PATH\n' >&2; return 1; }
  command -v chafa >/dev/null 2>&1 || { printf 'chafa installation did not put chafa on PATH\n' >&2; return 1; }
  glow --version >/dev/null
  mdcat --version >/dev/null
  chafa --version >/dev/null
}

mkdir -p "$config_home"
if command -v brew >/dev/null 2>&1; then
  brew install atuin zsh-autocomplete aichat
fi
ysu="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/zsh-you-should-use"
if [ ! -e "$ysu" ] && command -v git >/dev/null 2>&1; then
  git clone https://github.com/MichaelAquilina/zsh-you-should-use.git "$ysu"
  git -C "$ysu" checkout --detach 5f3d129864ee4505043d88c3486224f1d75b692e
fi

for component in aichat ghostty git gh lazygit nvim tmux yazi zsh; do
  link_component "$component"
done

if [ "$config_home/starship.toml" != "$repo_root/starship.toml" ] && { [ ! -L "$config_home/starship.toml" ] || [ "$(readlink "$config_home/starship.toml")" != "$repo_root/starship.toml" ]; }; then
  backup_path "$config_home/starship.toml"
  ln -s "$repo_root/starship.toml" "$config_home/starship.toml"
fi

if [ ! -L "$HOME/.zshenv" ] || [ "$(readlink "$HOME/.zshenv")" != "$repo_root/zsh/.zshenv" ]; then
  backup_path "$HOME/.zshenv"
  ln -s "$repo_root/zsh/.zshenv" "$HOME/.zshenv"
fi

git config --global core.excludesFile "$config_home/git/ignore"

install_markdown_tools

if command -v ya >/dev/null 2>&1; then
  if ! ya pkg install; then
    printf 'warning: Yazi package download failed; local Markdown preview remains available.\n' >&2
  fi
  ya --version >/dev/null
fi

if command -v nvim >/dev/null 2>&1; then
  nvim --headless '+Lazy! install' '+qa'
  nvim --headless '+setfiletype markdown' '+lua assert(vim.fn.exists(":MdRender") == 2, "md-render.nvim did not register :MdRender")' '+qa'
fi

find "$repo_root/tmux/scripts" -type f -name '*.sh' -exec chmod +x {} +

printf 'installed dotfiles from %s\n' "$repo_root"
printf 'config home: %s\n' "$config_home"
printf 'restart your shell to load zsh settings\n'
