# Eitan's dotfiles

A small terminal environment for macOS, Linux, WSL, and Windows with consistent visuals and Colemak-friendly navigation.

面向 macOS、Linux、WSL 和 Windows 的统一终端开发环境，包含 Ghostty、Zsh、tmux、Neovim、Yazi、LazyGit、Starship 和 Git。

## One-line setup | 一键安装

### macOS / Linux / WSL

```bash
git clone https://github.com/EitanWong/dotfiles.git ~/.dotfiles
~/.dotfiles/install.sh
```

### Windows PowerShell

```powershell
git clone https://github.com/EitanWong/dotfiles.git $HOME\.dotfiles
Set-Location $HOME\.dotfiles
.\install.ps1
```

The installers create timestamped backups before linking or copying configuration. Restart your terminal after installation.

安装脚本会先创建时间戳备份，再链接或复制配置。安装完成后重启终端。

## First steps | 第一次使用

```text
help              show the complete help / 查看完整帮助
dothelp           show the quick guide / 查看常用操作
tmux              enter or reuse a session / 进入或复用工作会话
nvim .            open the current project / 打开当前项目
ya                open the file manager / 打开文件管理器
lg                open LazyGit / 打开 LazyGit
```

In Neovim, press `Space` for the action menu. Use `Space h` for shortcuts, `Space H` for commands, and `Space ,` for settings.

Neovim 中按 `Space` 查看操作菜单，`Space h` 搜索快捷键，`Space H` 搜索命令，`Space ,` 打开设置。

## Direction keys | 统一方向键

The same Colemak direction logic is used across Neovim, tmux, Yazi, fzf, Zsh, and LazyGit.

Neovim、tmux、Yazi、fzf、Zsh 和 LazyGit 使用同一套 Colemak 逻辑。

In Ghostty, Ctrl-i sends Up for consistent navigation across terminal pickers. Tab keeps its usual action. In Neovim, use Space + Up for jump-forward history.

Ghostty 会把 Ctrl-i 转成上方向键，统一用于终端选择器；Tab 保留原有操作。Neovim 按 Space + 上方向键执行跳转前进。

| Key | Direction |
| --- | --- |
| `n` | left / 左 |
| `e` | down / 下 |
| `i` | up / 上 |
| `o` | right / 右 |

The default tmux prefix is `Ctrl-a`, followed by `n/e/i/o` for pane movement.

tmux 默认前缀是 `Ctrl-a`，然后使用 `n/e/i/o` 切换面板。

## Python workflow | Python 开发

Neovim uses the project `.venv` with Pyright, Ruff, auto-imports, formatting, diagnostics, and debugging.

Neovim 使用项目 `.venv`，并提供 Pyright、Ruff、自动导入、格式化、诊断和调试支持。

| Action | Key |
| --- | --- |
| completion / 补全 | `Tab`, `Shift-Tab`, `Enter` |
| add imports / 添加导入 | `Space i` |
| organize imports / 组织导入 | `Space o` |
| code actions / 代码操作 | `Space a` |
| format / 格式化 | `Space f` |
| run current file / 运行当前文件 | `Space x` |

## Appearance and settings | 外观与设置

Themes follow the system appearance. Open Neovim settings with `:DotfilesSettings` or `Space ,`.

主题跟随系统浅色或深色模式。使用 `:DotfilesSettings` 或 `Space ,` 打开 Neovim 设置。

## Update | 更新

```bash
cd ~/.dotfiles
git pull
./install.sh
```

## Verify | 检查

```bash
sh -n install.sh
nvim --headless -u ~/.config/nvim/init.lua -c 'qa!'
zsh -n ~/.config/zsh/.zshrc ~/.config/zsh/keymap.zsh ~/.config/zsh/function.zsh
```

## More docs | 目录导航

- `START_HERE.md` detailed onboarding / 详细上手说明
- `ghostty/KEYBINDINGS.md` terminal shortcuts / 终端快捷键
- `tmux/scripts/tmux-help.txt` session and window help / 会话和窗口操作

Personal configuration may be reused with attribution. Third-party components remain under their original licenses.

个人配置可以在注明来源后复用。第三方插件、主题和 shader 按各自许可证使用。
