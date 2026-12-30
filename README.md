# Eitan’s dotfiles

**Ghostty · Zsh · Herdr · Neovim · Yazi · LazyGit**

一套以 macOS 为主的终端配置。按 **Option-S** 打开开始菜单，查找项目、浏览文件、查看改动或选择 AI 助手。用 **Ctrl-A** 后接 **?** 查看 Herdr 键位。

A macOS terminal setup with Colemak navigation, light and dark themes, and a searchable start menu. Press **Option-S** to get started or type `start` in Zsh.

[第一次使用](START_HERE.md) · [Ghostty 快捷键](ghostty/KEYBINDINGS.md) · [Herdr 配置](herdr/config.toml)

## 安装 · macOS

先安装 [Homebrew](https://brew.sh/) 和 Git，确保可以联网。将下面两行一起复制到终端运行。

With Homebrew and Git installed, run both lines in a terminal with internet access.

```sh
git clone https://github.com/EitanWong/dotfiles.git "$HOME/.dotfiles" &&
  sh "$HOME/.dotfiles/install.sh" --macos
```

安装器通过 Homebrew 补齐工具，下载 Herdr、Yazi 和 Neovim 插件，并在切换前检查配置。需要替换的配置会在原位置旁边保留一份 `.backup.*`。**请保留 `~/.dotfiles` 目录**，终端通过符号链接读取这里的文件。

The installer links configuration from the checkout. Keep the directory in place. Existing files that need replacing are backed up beside the originals. Open a new Ghostty window after installation.

| 在仓库根目录运行 · Command | 用途 · Purpose |
| --- | --- |
| `sh install.sh --check` | 检查文件、工具和版本，不切换配置 · Check prerequisites |
| `sh install.sh --macos` | 补齐 Mac 工具、插件并链接配置 · Install missing tools and set up the environment |
| `sh install.sh --starter` | 已装好工具时安装插件并链接配置 · Set up with existing tools |

Neovim 需要 **0.12 或更新版本**。Herdr 使用官方客户端，仓库不包含本地定制的快捷键面板。安装器不会卸载你已有的 tmux。

Neovim 0.12+ is required. The setup uses stock Herdr. The optional local prefix overlay is not bundled. Existing tmux installations are left alone.

## 第一次使用 · First steps

打开 Ghostty，按 **Option-S**，选择「浏览文件」。按 **Ctrl-E** 选下一个文件，按 **Ctrl-I** 返回上一个，按 **q** 退出 Yazi。菜单中按 **Esc** 返回。

Open Ghostty, press **Option-S**, choose **Browse files**, and press **q** to leave Yazi. On a Mac, Option is Alt. For sequences such as `Ctrl-A` → `p`, release the first chord before pressing the next key.

| 操作 · Action | 按键 · Keys | 位置 · Context |
| --- | --- | --- |
| 开始菜单 · Start | `Option-S` 或 `Ctrl-A` → `t` | Zsh / Herdr |
| 当前工具帮助 · Help | `Option-H` | Zsh / Neovim / Yazi / LazyGit |
| 上一项、下一项 · Previous, next | `Ctrl-I` / `Ctrl-E` | Ghostty 列表 · Pickers |
| 查别名 · Browse aliases | `Ctrl-A` → `l` | Zsh / Herdr |
| 全部键位 · All bindings | `Ctrl-A` → `?` | Herdr |
| 左、下、上、右 · Left, down, up, right | `Ctrl-A` → `n` / `e` / `i` / `o` | Herdr + Neovim |
| 打开助手或项目文件 · Pick a file | `Ctrl-A` → `p` | Herdr → Neovim |
| 编辑器侧栏 · Editor sidebar | `Ctrl-A` → `v` | Herdr |
| 查看改动 · Review diff | `Ctrl-A` → `Shift-V` | Herdr |
| 管理模型 · Models | `Ctrl-A` → `m` | Herdr + Magpie |
| 操作菜单、搜索键位 · Actions, keymaps | `Space` / `Space h` | Neovim 普通模式 · Normal mode |

在 Zsh 里输入 `aliases` 可以搜索当前会话的别名。`clear` 照常清屏，并提示下次可以直接输入 `c`。其他终端可能把 `Ctrl-I` 识别成 Tab。

Type `aliases` in Zsh to include temporary aliases. Both `clear` and `c` work. Outside Ghostty, some terminals send Tab for `Ctrl-I`.

## 语言与工作区 · Language and workspaces

**Option-S → 设置 → 界面语言**，或在 Neovim 执行 `:DotfilesSettings`。默认跟随系统，支持简体中文和英语。重新打开终端和 Neovim 后生效。Herdr 和 Yazi 的静态键位说明及第三方工具输出可能仍显示英文。

Choose **Option-S → Settings → Language** or run one of these commands. Reopen the terminal and Neovim after switching. Static key descriptions and third-party messages may remain in English.

```sh
start --language auto
start --language zh-CN
start --language en
```

本地交互式 Zsh 会尝试进入 Herdr。Orca、SSH 和编辑器内置终端保留普通 Shell。输入 `herdr-auto off` 关闭自动进入，用 `herdr-auto on` 恢复。手动输入 `herdr` 随时进入。

Local interactive shells start Herdr automatically. Orca, SSH and embedded editor terminals keep a plain shell. Use `herdr-auto off` or `herdr-auto on` to change the default.

## 插件与 AI · Plugins and AI

- `herdr-nvim` 与 `herdr-splits.nvim` 连接编辑器与终端分屏。在 Herdr 内的 Neovim 普通模式也能用 `Ctrl-W` 再按 `n/e/i/o` 移动。
- `herdr-reviewr` 和 `herdr-annotate` 用于审查改动和标注选区。运行 `herdr plugin list` 查看状态。
- Magpie 和 AI 助手单独安装、登录。输入 `ha` 选择本机助手，Neovim 中按 `Space A` 查看 AI 操作。

The editor integration supports moving between Neovim splits and Herdr panes. Magpie and coding agents are optional. Install and sign in to your own tools before using `ha`.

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

## 更新与检查 · Update and verify

在原来的克隆目录运行以下命令。若直接检出在 `~/.config`，第一行使用该目录。先保存本地改动。

Run these commands in your existing checkout after saving local changes.

```sh
cd "$HOME/.dotfiles" && git pull --ff-only && sh install.sh --macos
```

在新的 Zsh 里运行 `dots doctor` 检查环境。安装后可在仓库目录执行 `sh scripts/check-shortcut-help.sh`，用独立 Herdr 会话测试快捷键。

Run `dots doctor` in a new Zsh session. The shortcut smoke test uses a disposable Herdr session.

## 其他平台 · Other platforms

Linux / WSL 用户可参考 [install.sh](install.sh) 的依赖和链接步骤。Windows 的 [PowerShell 安装器](install.ps1) 单独维护。本次验证使用 macOS。

For Linux and WSL, review the shell installer and install the required tools first. Windows has a separate PowerShell installer. The setup described above was tested on macOS.

Personal configuration may be reused with attribution. Third-party components remain under their original licenses.

个人配置可以在注明来源后复用。第三方插件、主题和 shader 按各自许可证使用。
