# Ghostty · Colemak 快捷键

这份配置在 macOS、Linux 和 Windows 共用同一套快捷键语义：Ghostty
根据系统外观自动选择浅色/深色主题；macOS 26+ 使用原生 Liquid Glass，
支持 blur 的 Linux 桌面使用窗口模糊。按 `Cmd-R`（macOS）或 `Super-R`
（Linux/Windows）可立即重新加载配置。

Ctrl-I 会发送标准上方向键，让终端内的补全、搜索和选择弹窗统一向上移动；
Tab 保持各应用原本的操作。Neovim 中按 Space + 上方向键执行原生跳转前进。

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
