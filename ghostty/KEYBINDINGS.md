# Ghostty · Colemak 快捷键

按 **Ctrl-A** 后松开，先看可用操作，再按一个键。按 **Esc** 取消。熟悉后可以连按，无需等菜单出现。 Herdr 内按 Ctrl-A ? 查看完整键表，独立 Zsh 中按 Ctrl-A ? 搜索操作。

这份配置在 macOS、Linux 和 Windows 共用同一套快捷键语义：Ghostty
根据系统外观自动选择浅色/深色主题；macOS 26+ 使用原生 Liquid Glass，
支持 blur 的 Linux 桌面使用窗口模糊。按 `Cmd-R`（macOS）或 `Super-R`
（Linux/Windows）可立即重新加载配置。

Ctrl-I 选上一项，Ctrl-E 选下一项。Ghostty 发送标准 CSI A / B，Tab 仍独立用于补全。这对按键也会在列表外移动光标，跳到行尾请用 Cmd-Right。Neovim 跳转前进用 Space 后按 Ctrl-I。

Ctrl-A 是公共前缀。松开后按 t 打开开始菜单，按 l 搜索别名，按 ? 查看帮助。在 Herdr 里，再按 Ctrl-I / Ctrl-E 切换标签，单按 i / e 切换上方或下方面板。

## Herdr 与命令行

- Option-S 打开 Herdr 或 Zsh 开始菜单。Cmd+/ 发送相同的按键。
- Option-H 打开当前工具的帮助，适用于 Zsh、Neovim 普通模式、Yazi 文件列表和 LazyGit。Herdr 自身的帮助仍用 Ctrl-A 后按 ?。
- Option 就是 Alt。Ghostty 将 Option-S 和 Option-H 发给终端应用，这两个组合不再输入 macOS 特殊字符。
- 在 Herdr 中按 Ctrl-A 再按 m，打开 Magpie。按 Ctrl-A 再按 p 打开助手相关文件。

- Cmd+← / Cmd+→ 发送 Home / End。Zsh 输入模式下跳到行首或行尾，Ctrl-A 仍是 Herdr 前缀。
- 在 Herdr 中，Cmd+D、Cmd+Shift+D、Cmd+Shift+T 分别右分屏、下分屏、新建标签。它们会直接发送 Herdr 按键序列。
- 在普通终端用 Cmd+反斜杠、Cmd+Shift+反斜杠、Cmd+T 调用 Ghostty 自己的分屏和标签。
- 在 Herdr 中按 Ctrl-A 后按 u 选择 Orca 本地项目。Orca 终端可用 hp 将当前目录交给已运行的 Herdr。

## 窗口与标签页

| 快捷键                  | 操作                         |
| ----------------------- | ---------------------------- |
| `Cmd/Super-N`           | 上一个 tab                   |
| `Cmd/Super-O`           | 下一个 tab                   |
| `Cmd/Super-T`           | 新建 tab                     |
| `Cmd/Super-W`           | 关闭当前 surface             |
| `Cmd/Super-Alt-W`       | 关闭当前 tab                 |
| `Cmd/Super-Enter`       | 全屏                         |
| `Cmd/Super-Shift-Enter` | 放大/还原当前分屏            |
| Super + 反引号          | 呼出/隐藏全局 Quick Terminal |

## 分屏

| 快捷键                   | 操作                      |
| ------------------------ | ------------------------- |
| `Cmd/Super-\\`           | 右侧新建分屏              |
| `Cmd/Super-Shift-\\`     | 下方新建分屏              |
| `Cmd/Super-Shift-N`      | 移动到左侧分屏            |
| `Cmd/Super-Shift-E`      | 移动到下方分屏            |
| `Cmd/Super-Shift-I`      | 移动到上方分屏            |
| `Cmd/Super-Shift-O`      | 移动到右侧分屏            |
| `Cmd/Super-Ctrl-N/E/I/O` | 向左/下/上/右调整分屏尺寸 |
| `Cmd/Super-Ctrl-=`       | 均分所有分屏              |

## Prompt、搜索与字号

| 快捷键                              | 操作                  |
| ----------------------------------- | --------------------- |
| `Cmd/Super-Alt-N`                   | 上一条 prompt         |
| `Cmd/Super-Alt-O`                   | 下一条 prompt         |
| `Cmd/Super-F`                       | 开始搜索              |
| `Cmd/Super-G` / `Cmd/Super-Shift-G` | 下一个/上一个搜索结果 |
| `Cmd/Super-=` / `Cmd/Super--`       | 放大/缩小字号         |
| `Cmd/Super-0`                       | 恢复默认字号          |
| `Cmd/Super-Shift-P`                 | 打开命令面板          |
| `Cmd/Super-R`                       | 重载配置和主题        |

## 配置同步

- 主配置：`~/.config/ghostty/config.ghostty`
- 主题：`~/.config/ghostty/themes/*.conf`
- Shader：`~/.config/ghostty/shaders/*.glsl`
- 浅色主题：`liquid-light.conf`
- 深色主题：`liquid-dark.conf`

Ghostty 使用 `theme = light:...,dark:...` 监听可用的系统外观。所有平台
都只使用 `config.ghostty`；配置文件、主题和 shader 已纳入 dotfiles
仓库的同步范围。
