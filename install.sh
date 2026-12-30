#!/usr/bin/env sh
set -eu
repo_root=$(CDPATH='' cd -P -- "$(dirname -- "$0")" && pwd)
config_home=${XDG_CONFIG_HOME:-"$HOME/.config"}
backup_suffix=".backup.$(date +%Y%m%d%H%M%S).$$"
ui=en
if command -v zsh >/dev/null && [ -r "$repo_root/zsh/herdr-agent.zsh" ]; then
  ui=$(zsh -fc 'source "$1"; print -r -- "$DOTFILES_LANGUAGE"' zsh "$repo_root/zsh/herdr-agent.zsh") || ui=en
fi
message() { if [ "$ui" = zh-CN ]; then printf '%s\n' "$1"; else printf '%s\n' "$2"; fi; }
die() { message "安装未完成。$1" "Installation stopped. $2" >&2; exit 1; }
case ${1:-} in
  --starter|--macos|--check|'') ;;
  *) die '可用参数为 --macos、--starter 或 --check。' "Use --macos, --starter or --check." ;;
esac
[ "$#" -le 1 ] || die '请只选择一种安装模式。' "Select one installation mode."
case "$config_home" in /*) ;; *) die 'XDG_CONFIG_HOME 必须是绝对路径。' "XDG_CONFIG_HOME must be absolute.";; esac
export XDG_CONFIG_HOME="$config_home"
unset HERDR_CONFIG_PATH HERDR_PLUGIN_CONFIG_DIR HERDR_SPLITS_CONFIG NVIM_APPNAME
if [ "$(uname -s)" = Darwin ]; then
  PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"
  export PATH
fi
# Reject incomplete downloads before installing tools or touching existing links.
for file in herdr/config.toml zsh/.zshenv zsh/.zshrc zsh/workspace.zsh zsh/herdr-agent.zsh \
  zsh/start.zsh zsh/help.zsh zsh/keymap.zsh zsh/function.zsh zsh/project.zsh \
  ghostty/config.ghostty ghostty/shaders/liquid-glass.glsl ghostty/themes/liquid-dark.conf \
  ghostty/themes/liquid-light.conf lazygit/config.yml starship.toml yazi/package.toml \
  yazi/init.lua yazi/plugins/folder-rules.yazi/main.lua nvim/init.lua nvim/lazy-lock.json \
  nvim/lua/plugins/herdr.lua nvim/lua/plugins/theme.lua; do
  [ -s "$repo_root/$file" ] || die "缺少 ${file}，请重新下载完整安装包。" "Missing $file. Download the complete archive."
done
for file in "$repo_root"/zsh/*.zsh "$repo_root/zsh/.zshenv" "$repo_root/zsh/.zshrc"; do
  if command -v zsh >/dev/null; then zsh -n "$file" || die "$file 语法错误。" "Syntax error in $file."; fi
done

mac_tools() {
  command -v brew >/dev/null || die '请先从 https://brew.sh 安装 Homebrew，再重新打开安装程序。' "Install Homebrew from https://brew.sh and retry."
  # Only install missing formulae. Do not upgrade an existing working Herdr.
  prefix=$(brew --prefix)
  brew_cmd=$(command -v brew)
  PATH="$prefix/bin:$PATH"; export PATH
  set --
  for pkg in git jq zsh fzf herdr neovim yazi starship lazygit ripgrep fd zoxide atuin \
    zsh-autocomplete zsh-autosuggestions zsh-syntax-highlighting zsh-history-substring-search \
    zsh-completions node tree-sitter-cli chafa; do
    if [ "$pkg" = jq ] && command -v jq >/dev/null; then continue; fi
    [ -d "$prefix/opt/$pkg" ] || set -- "$@" "$pkg"
  done
  if [ "$#" -gt 0 ]; then "$brew_cmd" install "$@" || die 'Homebrew 依赖安装失败，请检查网络后重试。' "Homebrew install failed. Check your network."; fi
  if [ ! -d /Applications/Ghostty.app ] && [ ! -d "$HOME/Applications/Ghostty.app" ]; then
    "$brew_cmd" install --cask ghostty || die 'Ghostty 安装失败。' "Ghostty installation failed."
  fi
  if [ ! -f "$HOME/Library/Fonts/JetBrainsMonoNerdFontMono-Regular.ttf" ] &&
     [ ! -f /Library/Fonts/JetBrainsMonoNerdFontMono-Regular.ttf ] &&
     ! "$brew_cmd" list --cask font-jetbrains-mono-nerd-font >/dev/null 2>&1; then
    "$brew_cmd" install --cask font-jetbrains-mono-nerd-font || die '终端字体安装失败。' "Font installation failed."
  fi
}
mode=${1:-full}
if [ "$mode" = full ] && [ -f "$repo_root/先读我.txt" ]; then mode=--macos; fi
if [ "$mode" = --macos ]; then
  [ "$(uname -s)" = Darwin ] || die '此模式仅适用于 macOS。' "This mode requires macOS."
  mac_tools
elif [ "$mode" = full ] && [ "$(uname -s)" = Darwin ]; then
  mac_tools
fi
if [ "$mode" != full ] || [ "$(uname -s)" = Darwin ]; then
  for tool in git jq zsh fzf herdr nvim yazi ya starship lazygit rg fd zoxide; do
    command -v "$tool" >/dev/null || die "找不到 ${tool}，请安装后重试。" "Missing $tool. Install it and retry."
  done
fi
if command -v herdr >/dev/null; then
  HERDR_CONFIG_PATH="$repo_root/herdr/config.toml" herdr config check || die 'Herdr 配置与当前版本不兼容。' "Incompatible Herdr configuration."
fi
if command -v nvim >/dev/null; then
  nvim --headless -u NONE -i NONE '+if !has("nvim-0.12") | cquit 1 | endif' +qa || die '请升级到 Neovim 0.12 或更新版本。' "Neovim 0.12 or newer is required."
fi
if [ "$mode" = --check ]; then
  message '安装前检查通过。未切换配置。' 'Checks passed. No configuration changed.'; exit 0
fi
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
    message '无法自动安装 Glow 和 mdcat，请先安装系统包管理器。' 'Cannot install Glow and mdcat automatically: install Homebrew, MacPorts, apt, dnf, pacman, zypper, apk, xbps, FreeBSD pkg, or Nix first.' >&2
    return 1
  fi

  command -v glow >/dev/null 2>&1 || { message '安装后仍无法在 PATH 找到 glow。' 'glow installation did not put glow on PATH' >&2; return 1; }
  command -v mdcat >/dev/null 2>&1 || { message '安装后仍无法在 PATH 找到 mdcat。' 'mdcat installation did not put mdcat on PATH' >&2; return 1; }
  command -v chafa >/dev/null 2>&1 || { message '安装后仍无法在 PATH 找到 chafa。' 'chafa installation did not put chafa on PATH' >&2; return 1; }
  glow --version >/dev/null
  mdcat --version >/dev/null
  chafa --version >/dev/null
}

if [ "$mode" = full ]; then
  if command -v brew >/dev/null; then brew install atuin zsh-autocomplete aichat; fi
  ysu="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/zsh-you-should-use"
  if [ ! -e "$ysu" ] && command -v git >/dev/null; then
    git clone https://github.com/MichaelAquilina/zsh-you-should-use.git "$ysu"
    git -C "$ysu" checkout --detach 5f3d129864ee4505043d88c3486224f1d75b692e
  fi
  install_markdown_tools
fi

# Herdr installs plugins in the user's plugin directory. Never replace that directory.
ensure_plugin() {
  entry=$(printf '%s\n' "$installed" | grep -F -- "- $1 (" || :)
  if [ -z "$entry" ]; then
    herdr plugin install "$2" --ref "$3" -y || die "插件 $1 下载失败，请联网后重试。" "Download failed for $1. Check your network."
    installed=$(herdr plugin list) || die '无法读取 Herdr 插件状态。' "Cannot list Herdr plugins."
    entry=$(printf '%s\n' "$installed" | grep -F -- "- $1 (" || :)
  fi
  case "$entry" in
    *' enabled '*) ;;
    *) die "请检查并启用 Herdr 插件 $1，再重新安装。" "Enable Herdr plugin $1 and retry." ;;
  esac
  case "$entry" in *"@$3]"*) ;; *) message "保留已有的 $1，版本与推荐版不同。" "Keeping existing $1 at a different version." >&2 ;; esac
}
if command -v herdr >/dev/null; then
  installed=$(herdr plugin list) || die '无法读取 Herdr 插件状态。' "Cannot list Herdr plugins."
  ensure_plugin chmarax.herdr-nvim ChmaraX/herdr-nvim 7c6af25a9344cd01c7e20f6ff0305fc7753ade6b
  ensure_plugin herdr-splits lmilojevicc/herdr-splits.nvim 4556fc0e7d4895fd8c86a1727dd9104c39e6e7d4
  ensure_plugin persiyanov.reviewr persiyanov/herdr-reviewr bb71050caa5d3a0b1a414527783eb7a772447f9f
  ensure_plugin annotate plannotator/herdr-annotate afc107ef98c1b153141945a8fbf759941e394a87
fi

# Install against the incoming configuration before changing any shell entry point.
if command -v ya >/dev/null; then
  YAZI_CONFIG_HOME="$repo_root/yazi" ya pkg install || die 'Yazi 插件下载失败，请联网后重试。' "Yazi plugin download failed."
fi
if command -v nvim >/dev/null; then
  export NVIM_SKIP_TOOL_INSTALL=1 HERDR_ENV=1
  unset NVIM_SKIP_PLUGIN_INSTALL
  XDG_CONFIG_HOME="$repo_root" HERDR_SPLITS_CONFIG="$config_home/herdr/plugins/config/herdr-splits/herdr-splits.conf" \
    nvim --headless -i NONE -n '+lua require("lazy").install({wait=true,show=false,lockfile=true})' '+qa!' || die 'Neovim 插件安装失败。' "Neovim plugin installation failed."
  XDG_CONFIG_HOME="$repo_root" HERDR_SPLITS_CONFIG="$config_home/herdr/plugins/config/herdr-splits/herdr-splits.conf" \
    NVIM_SKIP_PLUGIN_INSTALL=1 nvim --headless -i NONE -n '+setfiletype markdown' \
    '+lua local ok,err=pcall(function() assert(vim.fn.exists(":MdRender")==2,"MdRender"); assert(vim.fn.exists(":Herdr")==2,"Herdr"); assert(package.loaded["herdr-splits"],"herdr-splits"); require("which-key"); for key in ("neio"):gmatch(".") do assert(vim.fn.maparg("<C-w>"..key,"n")~="",key) end; for name,p in pairs(require("lazy.core.config").plugins) do assert(p._.installed,name) end end); if not ok then print(err); vim.cmd("cquit 1") end' '+qa!' || die 'Neovim 插件验证失败，请检查下载结果后重试。' "Neovim plugin verification failed."
fi

# Restore moved entries in reverse order if any link fails.
mkdir -p "$config_home/herdr"
changed=''
rollback_links() {
  for name in $changed; do
    if [ "$name" = .zshenv ]; then target="$HOME/.zshenv"; else target="$config_home/$name"; fi
    if [ -L "$target" ]; then rm -f "$target"; fi
    if [ -e "$target$backup_suffix" ] || [ -L "$target$backup_suffix" ]; then
      mv "$target$backup_suffix" "$target"
    fi
  done
}
trap 'rollback_links' EXIT
trap 'exit 1' HUP INT TERM
link_component() {
  name=$1; source="$repo_root/$name"; target="$config_home/$name"
  if [ "$name" = .zshenv ]; then source="$repo_root/zsh/.zshenv"; target="$HOME/.zshenv"; fi
  [ -e "$source" ] || return 0
  [ "$source" -ef "$target" ] && return 0
  if [ -e "$target$backup_suffix" ] || [ -L "$target$backup_suffix" ]; then die "备份路径已存在 $target$backup_suffix" "Backup already exists at $target$backup_suffix"; fi
  if [ -e "$target" ] || [ -L "$target" ]; then
    mv "$target" "$target$backup_suffix"
    message "备份：$target$backup_suffix" "backup: $target$backup_suffix"
  fi
  changed="$name $changed"
  ln -s "$source" "$target"
}
if [ "$mode" = full ]; then
  mkdir -p "$config_home/gh"
  for name in aichat git gh/config.yml; do link_component "$name"; done
fi
for name in ghostty lazygit nvim yazi zsh herdr/config.toml starship.toml .zshenv; do link_component "$name"; done
if command -v herdr >/dev/null; then herdr config check || die 'Herdr 配置检查失败，恢复旧配置。' "Herdr configuration check failed. Restoring previous settings."; fi
if [ "$mode" = full ]; then git config --global core.excludesFile "$config_home/git/ignore"; fi
trap - EXIT HUP INT TERM
message "已安装配置，来源：$repo_root" "installed dotfiles from $repo_root"
message "配置目录：$config_home" "config home: $config_home"
message '打开新的 Ghostty 窗口，按 Ctrl-A 查看操作，Option-S 打开菜单，Esc 返回。' 'Open a new Ghostty window. Ctrl-A shows actions, Option-S opens the menu, Esc goes back.'
