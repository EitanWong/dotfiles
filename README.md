# Eitan's dotfiles

A portable terminal environment built around Ghostty, Neovim, tmux, Yazi,
LazyGit, Starship, and Git/Zsh or PowerShell.

The configuration follows three rules:

- use a restrained visual system with native light/dark switching where the host supports it;
- keep the editor and shell fast, legible, and dependency-conscious;
- use one ergonomic Colemak navigation language everywhere.

> These are personal, opinionated dotfiles. Optional tools are detected at
> runtime, and platform-specific features are isolated from the shared baseline.

## What is included

| Path | Purpose |
| --- | --- |
| [`ghostty/`](ghostty/) | Portable Ghostty baseline, adaptive palettes, optional macOS glass, shaders, and terminal shortcuts |
| [`nvim/`](nvim/) | Lightweight Neovim 0.11 setup with `lazy.nvim`, LSP, completion, Git, and an adaptive local theme |
| [`tmux/`](tmux/) | Colemak pane/window workflow, compact status line, session persistence, and TPM plugins |
| [`yazi/`](yazi/) | File management with matching navigation, plugins, and an adaptive Apple system flavor |
| [`lazygit/`](lazygit/) | Quiet Git UI with matching colors and Colemak-oriented navigation |
| [`zsh/`](zsh/) | Vi-style shell editing, guarded integrations, completion, FZF, Starship, and Zoxide |
| [`starship.toml`](starship.toml) | Minimal two-sided prompt using terminal-native semantic colors |
| [`git/`](git/) | Global ignore rules |
| [`gh/`](gh/) | Non-secret GitHub CLI preferences; authentication is intentionally excluded |
| [`powershell/`](powershell/) | Optional Windows PowerShell profile bridge |
| [`install.sh`](install.sh) / [`install.ps1`](install.ps1) | Platform-aware installers with backups and XDG paths |

## Design system

The active interface uses system neutrals, semantic status colors, blue accents,
thin separators, rounded selection capsules, and limited visual noise. Ghostty
uses the shared palette everywhere and enables the restrained Liquid Glass,
bloom, and rounded block-cursor shader stack on macOS; tmux uses the same
palette for a small set of rounded status capsules and rounded popups. Neovim reads the same appearance and
reapplies its palette when the mode changes. Yazi, LazyGit, FZF, Starship, and
Zsh use the same semantic ANSI roles so the hierarchy remains readable in both
modes.

The light palette keeps primary text at `#1d1d1f` on `#f5f5f7`; its blue, cyan,
green, yellow, orange, red, and purple accents are intentionally deep enough to
remain legible through regular glass. Dark mode uses the matching Apple system
accent set with warm-white text and quieter secondary grays. Selected controls
use a deeper blue fill so white labels retain sufficient contrast.
Neovim reads macOS appearance when available and falls back to `COLORFGBG` or
its current background elsewhere; set `NVIM_THEME=light` or `NVIM_THEME=dark`
to preview one mode explicitly. Yazi selects `apple-light` and `apple-dark`
flavors independently. Set `DOTFILES_APPEARANCE=light|dark` or
`YAZI_APPEARANCE=light|dark` to force a mode in shell sessions.

## Colemak key language

Directional movement is consistent across Neovim, tmux, Yazi, LazyGit, Zsh,
FZF, and Ghostty:

| Key | Direction | Shift variant |
| --- | --- | --- |
| `n` | left | line edge, history back, or larger movement |
| `e` | down | move down by a larger step |
| `i` | up | move up by a larger step |
| `o` | right | line edge, history forward, or larger movement |

Notable entry points:

- Neovim leader: `Space`
- tmux prefix: `Ctrl-A`
- tmux pane navigation: `Ctrl-A`, then `n/e/i/o`
- Ghostty split navigation: `Super-Shift-n/e/i/o`
- Zsh insert-to-command mode: `jk`

## Platform Support

The repository is one portable baseline. Install only the components supported
by the host:

| Host | Shell entry point | Terminal layer |
| --- | --- | --- |
| macOS | Zsh via `install.sh` | Ghostty glass override, tmux, Yazi, Neovim, LazyGit |
| Linux | Zsh via `install.sh` | Ghostty, tmux, Yazi, Neovim, LazyGit; desktop appearance is detected when available |
| Windows | PowerShell via `install.ps1` | Ghostty, Neovim, Yazi, LazyGit, Starship; use WSL for Zsh/tmux |

Core tools are optional at startup and are used when present: Neovim 0.11+,
tmux 3.6+, Yazi/`ya`, LazyGit, GitHub CLI, Starship, FZF, fd, ripgrep,
Zoxide, jq, and a system clipboard. Install them with the package manager
native to each host. JetBrainsMono Nerd Font Mono is recommended, not required.

Optional language servers, formatters, linters, and debuggers are managed by the
Neovim configuration through Mason where possible.

## Install

### macOS / Linux / WSL

Clone the repository anywhere and run the installer. Existing paths are moved
to timestamped backups before links are created:

```bash
git clone https://github.com/EitanWong/dotfiles.git ~/.dotfiles
~/.dotfiles/install.sh
```

On macOS the installer creates the ignored `ghostty/config.local` from
`ghostty/config.macos`; Linux and WSL use the portable Ghostty baseline.
Authentication files such as `gh/hosts.yml` stay local and are never committed.

### Windows PowerShell

Run PowerShell as the current user from a cloned checkout:

```powershell
git clone https://github.com/EitanWong/dotfiles.git "$HOME\.dotfiles"
Set-Location "$HOME\.dotfiles"
.\install.ps1
```

The Windows installer copies supported application directories into `%APPDATA%`
or `%LOCALAPPDATA%`, installs the PowerShell profile bridge, and configures the
shared Git ignore file. Install WSL separately when you want the Zsh/tmux layer.

## Bootstrap plugins

Neovim bootstraps `lazy.nvim` automatically. The remaining package managers can
be initialized explicitly:

```bash
nvim --headless "+Lazy! sync" +qa

git clone --depth 1 https://github.com/tmux-plugins/tpm \
  "${XDG_CONFIG_HOME:-$HOME/.config}/tmux/plugins/tpm"
"${XDG_CONFIG_HOME:-$HOME/.config}/tmux/plugins/tpm/bin/install_plugins"

ya pkg install
```

## Validate

Run focused checks after changing the configuration:

```bash
nvim --headless ~/.config/nvim/init.lua "+lua vim.wait(500)" +qa
tmux -L dotfiles-check -f ~/.config/tmux/tmux.conf new-session -d
tmux -L dotfiles-check kill-server
yazi --debug
lazygit --use-config-file ~/.config/lazygit/config.yml --config >/dev/null
zsh -n ~/.config/zsh/.zshenv ~/.config/zsh/.zprofile ~/.config/zsh/.zshrc \
  ~/.config/zsh/keymap.zsh ~/.config/zsh/function.zsh
```

Run only the commands available on the current host. Ghostty can validate its
active file with `ghostty +validate-config --config-file ~/.config/ghostty/config`.

## Maintenance

- Neovim plugins are pinned in [`nvim/lazy-lock.json`](nvim/lazy-lock.json).
- Yazi packages are pinned in [`yazi/package.toml`](yazi/package.toml).
- Downloaded plugin trees, session data, caches, compiled shell files, local
  authentication, and generated verification artifacts are ignored.
- Theme changes should be checked in both macOS appearance modes before release.

## License

Configuration authored in this repository may be reused with attribution.
Vendored themes, shaders, and plugins retain their respective upstream licenses.
