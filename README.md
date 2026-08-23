# Eitan's dotfiles

A focused macOS terminal environment built around Ghostty, Neovim, tmux, Yazi,
LazyGit, and Zsh.

The configuration follows three rules:

- use a restrained Apple-inspired visual system with native light/dark switching;
- keep the editor and shell fast, legible, and dependency-conscious;
- use one ergonomic Colemak navigation language everywhere.

> These are personal, opinionated dotfiles. Review paths and tool choices before
> using them on another machine.

## What is included

| Path | Purpose |
| --- | --- |
| [`ghostty/`](ghostty/) | Native macOS glass, adaptive Apple-like palettes, shaders, and terminal shortcuts |
| [`nvim/`](nvim/) | Lightweight Neovim 0.11 setup with `lazy.nvim`, LSP, completion, Git, and an adaptive local theme |
| [`tmux/`](tmux/) | Colemak pane/window workflow, compact status line, session persistence, and TPM plugins |
| [`yazi/`](yazi/) | File management with matching navigation, plugins, and an adaptive Apple system flavor |
| [`lazygit/`](lazygit/) | Quiet Git UI with matching colors and Colemak-oriented navigation |
| [`zsh/`](zsh/) | Vi-style shell editing, guarded integrations, completion, FZF, Starship, and Zoxide |
| [`starship.toml`](starship.toml) | Minimal two-sided prompt using terminal-native semantic colors |
| [`git/`](git/) | Global ignore rules |
| [`gh/`](gh/) | Non-secret GitHub CLI preferences; authentication is intentionally excluded |

## Design system

The active interface uses system neutrals, semantic status colors, blue accents,
thin separators, rounded selection capsules, and limited visual noise. Ghostty
follows the macOS appearance and runs a restrained Liquid Glass, bloom, and
rounded block-cursor shader stack; tmux uses the same palette for a small set of
rounded status capsules and rounded popups. Neovim reads the same appearance and
reapplies its palette when the mode changes. Yazi, LazyGit, FZF, Starship, and
Zsh use the same semantic ANSI roles so the hierarchy remains readable in both
modes.

The light palette keeps primary text at `#1d1d1f` on `#f5f5f7`; its blue, cyan,
green, yellow, orange, red, and purple accents are intentionally deep enough to
remain legible through regular glass. Dark mode uses the matching Apple system
accent set with warm-white text and quieter secondary grays. Selected controls
use a deeper blue fill so white labels retain sufficient contrast.
Neovim reads `AppleInterfaceStyle` at startup, checks again when focus returns,
and polls while it is open; set `NVIM_THEME=light` or `NVIM_THEME=dark` to
preview one mode explicitly. Yazi selects `apple-light` and `apple-dark`
flavors independently, so file metadata does not depend on terminal ANSI
defaults. Its zsh entry point creates a small cached overlay because tmux can
hide Ghostty's background query; set `YAZI_APPEARANCE=light` or
`YAZI_APPEARANCE=dark` to preview either flavor.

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

## Requirements

The current setup targets Apple Silicon macOS and expects these core tools:

- Ghostty and JetBrainsMono Nerd Font Mono
- Neovim 0.11 or newer
- tmux 3.6 or newer
- Yazi and `ya`
- LazyGit, Git, GitHub CLI, Zsh, and Starship
- FZF, fd, ripgrep, Zoxide, jq, and a system clipboard

Optional language servers, formatters, linters, and debuggers are managed by the
Neovim configuration through Mason where possible.

## Install

### Fresh machine

Back up any existing configuration first, then clone directly into the XDG
configuration directory:

```bash
mv ~/.config ~/.config.backup
git clone https://github.com/EitanWong/dotfiles.git ~/.config
ln -sfn ~/.config/zsh/.zshenv ~/.zshenv
```

Restore private or machine-specific files such as `gh/hosts.yml` from the backup
instead of committing them to this repository.

### Existing machine

Clone separately and link only the components you want:

```bash
git clone https://github.com/EitanWong/dotfiles.git ~/.dotfiles

for name in ghostty lazygit nvim tmux yazi zsh; do
  mv "$HOME/.config/$name" "$HOME/.config/$name.backup" 2>/dev/null || true
  ln -s "$HOME/.dotfiles/$name" "$HOME/.config/$name"
done

ln -sfn ~/.dotfiles/starship.toml ~/.config/starship.toml
ln -sfn ~/.dotfiles/zsh/.zshenv ~/.zshenv
```

## Bootstrap plugins

Neovim bootstraps `lazy.nvim` automatically. The remaining package managers can
be initialized explicitly:

```bash
nvim --headless "+Lazy! sync" +qa

git clone --depth 1 https://github.com/tmux-plugins/tpm \
  ~/.config/tmux/plugins/tpm
~/.config/tmux/plugins/tpm/bin/install_plugins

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
zsh -n ~/.config/zsh/.zshenv ~/.config/zsh/.zshrc \
  ~/.config/zsh/keymap.zsh ~/.config/zsh/function.zsh
```

## Maintenance

- Neovim plugins are pinned in [`nvim/lazy-lock.json`](nvim/lazy-lock.json).
- Yazi packages are pinned in [`yazi/package.toml`](yazi/package.toml).
- Downloaded plugin trees, session data, caches, compiled shell files, local
  authentication, and generated verification artifacts are ignored.
- Theme changes should be checked in both macOS appearance modes before release.

## License

Configuration authored in this repository may be reused with attribution.
Vendored themes, shaders, and plugins retain their respective upstream licenses.
