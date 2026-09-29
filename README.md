# Eitan's dotfiles

A portable terminal environment built around Ghostty, Neovim, tmux, Yazi,
LazyGit, Starship, and Git with Zsh or PowerShell.

The configuration is designed to keep a consistent light/dark palette, make
Colemak navigation predictable across tools, and start cleanly when optional
programs are not installed. These are personal, opinionated dotfiles; review
the configuration before installing it on a new machine.

## Components

| Path | Purpose |
| --- | --- |
| [`ghostty/`](ghostty/) | Single Ghostty config entry point, adaptive themes, shaders, and shortcuts |
| [`nvim/`](nvim/) | Neovim 0.11+ with `lazy.nvim`, LSP, completion, Git tools, and adaptive theme |
| [`tmux/`](tmux/) | Colemak pane/window navigation, appearance-aware status line, persistence, and TPM plugins |
| [`yazi/`](yazi/) | File manager configuration, plugins, and light/dark Apple-inspired flavors |
| [`lazygit/`](lazygit/) | Git UI colors and Colemak-oriented navigation |
| [`zsh/`](zsh/) | Zsh startup, vi-style editing, completion, FZF, Starship, and Zoxide integration |
| [`starship.toml`](starship.toml) | Minimal prompt using terminal ANSI colors |
| [`git/`](git/) | Global Git ignore rules |
| [`gh/`](gh/) | GitHub CLI preferences; credentials are kept out of the repository |
| [`powershell/`](powershell/) | Windows PowerShell profile bridge |
| [`install.sh`](install.sh), [`install.ps1`](install.ps1) | Unix symlink installer and Windows copy installer |

## Appearance

Ghostty uses one [`ghostty/config.ghostty`](ghostty/config.ghostty) file on all
platforms. Its `theme` setting selects `liquid-light.conf` or
`liquid-dark.conf` from the detected desktop appearance. macOS uses native
window appearance and glass where supported; Linux uses compositor blur when
available. Platform-specific Ghostty options are ignored on other platforms.

The light theme uses dark foregrounds on a light background, including ANSI
white, so applications that request bright white text remain readable. Neovim
follows macOS appearance when available and otherwise uses terminal/background
information. Yazi maps system light and dark themes to `apple-light` and
`apple-dark`. tmux updates its palette on attach, focus, and Ghostty light/dark
theme events.

For shell integrations such as tmux, set `DOTFILES_APPEARANCE=light` or
`DOTFILES_APPEARANCE=dark` to override automatic detection. This variable does
not change Ghostty's own system appearance detection. Neovim also accepts
`NVIM_THEME=light` or `NVIM_THEME=dark`; Yazi accepts `YAZI_APPEARANCE=light`
or `YAZI_APPEARANCE=dark`. Remove the variable to return to automatic detection.

## Colemak navigation

Directional movement is consistent across Neovim, tmux, Yazi, LazyGit, Zsh,
FZF, and Ghostty:

| Key | Direction | Common shifted behavior |
| --- | --- | --- |
| `n` | left | line edge, history back, or larger movement |
| `e` | down | larger downward movement |
| `i` | up | larger upward movement |
| `o` | right | line edge, history forward, or larger movement |

Primary entry points: Neovim leader `Space`; tmux prefix `Ctrl-A`; tmux pane
navigation `Ctrl-A`, then `n/e/i/o`; Ghostty split navigation
`Super-Shift-n/e/i/o`; Zsh insert-to-command mode `jk`.

Ghostty's complete shortcut reference is in [`ghostty/KEYBINDINGS.md`](ghostty/KEYBINDINGS.md).

## Platform support

Install only the layers supported by the host. Components are independent, so
you can also install the programs you use individually.

| Host | Installer and config locations | Notes |
| --- | --- | --- |
| macOS | `install.sh`; configs under `${XDG_CONFIG_HOME:-~/.config}` | Zsh, Ghostty, tmux, Yazi, Neovim, LazyGit, and Starship; native macOS appearance integration |
| Linux | `install.sh`; configs under `${XDG_CONFIG_HOME:-~/.config}` | Zsh, Ghostty, tmux, Yazi, Neovim, LazyGit, and Starship; desktop appearance detection depends on portal/desktop support |
| Windows | `install.ps1`; Ghostty, LazyGit, and Yazi under `%APPDATA%`, Neovim under `%LOCALAPPDATA%`, Starship under `$HOME\.config` | PowerShell profile bridge; use WSL and `install.sh` for the Zsh/tmux environment |

The Unix installer links component directories and `starship.toml` into the
XDG config directory. The Windows installer copies supported components. Both
create timestamped backups when a destination already exists. The Ghostty
configuration directory contains one managed entry point, `config.ghostty`;
the installer does not generate platform-specific config files.

## Requirements

Install applications separately with the package manager for your platform.
The main configuration supports Neovim 0.11+ and tmux 3.6+; other integrations
are used when the corresponding program is available. Common tools include
Ghostty, Yazi/`ya`, LazyGit, GitHub CLI, Starship, FZF, fd, ripgrep, Zoxide,
jq, and a system clipboard utility. JetBrainsMono Nerd Font Mono is recommended
but not required. Neovim manages supported language servers, formatters,
linters, and debuggers through Mason where configured.

## Install

### macOS, Linux, or WSL

Clone the repository and run the installer. Set `XDG_CONFIG_HOME` first if you
want to use a config directory other than `~/.config`.

```bash
git clone https://github.com/EitanWong/dotfiles.git ~/.dotfiles
~/.dotfiles/install.sh
```

The installer links the Ghostty directory, Git settings, and supported app
configurations. It configures Git's global excludes file and links the Zsh
startup file. GitHub CLI authentication such as `gh/hosts.yml` remains local
and is not committed.

### Windows PowerShell

Run from a cloned checkout as the current user:

```powershell
git clone https://github.com/EitanWong/dotfiles.git "$HOME\.dotfiles"
Set-Location "$HOME\.dotfiles"
.\install.ps1
```

The script accepts `-ConfigHome` to override its default `$HOME\.config` path.
It copies supported app settings, configures the global Git ignore file, and
installs the PowerShell profile bridge. Install WSL separately for the Unix
shell and tmux environment.

## Initialize plugins

Neovim installs `lazy.nvim` automatically. Initialize the plugin managers for
the other tools you use:

```bash
nvim --headless "+Lazy! sync" +qa

git clone --depth 1 https://github.com/tmux-plugins/tpm \
  "${XDG_CONFIG_HOME:-$HOME/.config}/tmux/plugins/tpm"
"${XDG_CONFIG_HOME:-$HOME/.config}/tmux/plugins/tpm/bin/install_plugins"

ya pkg install
```

Run only the commands for applications installed on this host. tmux plugins
are managed by TPM; Yazi package versions are recorded in
[`yazi/package.toml`](yazi/package.toml).

## Validate changes

These examples assume the default `~/.config` location. Adjust paths if
`XDG_CONFIG_HOME` or the Windows config locations differ.

```bash
nvim --headless ~/.config/nvim/init.lua "+lua vim.wait(500)" +qa
tmux -L dotfiles-check -f ~/.config/tmux/tmux.conf new-session -d
tmux -L dotfiles-check kill-server
yazi --debug
lazygit --use-config-file ~/.config/lazygit/config.yml --config >/dev/null
zsh -n ~/.config/zsh/.zshenv ~/.config/zsh/.zprofile ~/.config/zsh/.zshrc \
  ~/.config/zsh/keymap.zsh ~/.config/zsh/function.zsh
ghostty +validate-config --config-file ~/.config/ghostty/config.ghostty
```

Run only checks for installed applications. On Windows, Ghostty's installed
config path is `%APPDATA%\ghostty\config.ghostty`.

## Maintenance

- Neovim plugin versions are pinned in [`nvim/lazy-lock.json`](nvim/lazy-lock.json).
- Keep authentication, downloaded plugins, caches, session data, compiled shell files, and generated verification output out of commits.
- Check theme changes in both light and dark appearance modes on the platforms you support.
- The repository's [`ghostty/`](ghostty/) directory should have only one config entry point: `config.ghostty`.

## License

Configuration authored in this repository may be reused with attribution.
Vendored themes, shaders, and plugins retain their respective upstream licenses.
