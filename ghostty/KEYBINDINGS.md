# Ghostty · Colemak 快捷键

这份配置以 macOS 系统外观为源：切换浅色/深色模式后，Ghostty 会自动选择对应的 Liquid Glass 主题；按 `Cmd-R` 可立即重新加载配置与 shader。

## 窗口与标签页

| 快捷键 | 操作 |
| --- | --- |
| `Cmd-N` | 上一个 tab |
| `Cmd-O` | 下一个 tab |
| `Cmd-T` | 新建 tab |
| `Cmd-W` | 关闭当前 surface |
| `Cmd-Alt-W` | 关闭当前 tab |
| `Cmd-Enter` | 全屏 |
| `Cmd-Shift-Enter` | 放大/还原当前分屏 |
| `Cmd-`` | 呼出/隐藏全局 Quick Terminal |

## 分屏

| 快捷键 | 操作 |
| --- | --- |
| `Cmd-\\` | 右侧新建分屏 |
| `Cmd-Shift-\\` | 下方新建分屏 |
| `Cmd-Shift-N` | 移动到左侧分屏 |
| `Cmd-Shift-E` | 移动到下方分屏 |
| `Cmd-Shift-I` | 移动到上方分屏 |
| `Cmd-Shift-O` | 移动到右侧分屏 |
| `Cmd-Ctrl-N/E/I/O` | 向左/下/上/右调整分屏尺寸 |
| `Cmd-Ctrl-=` | 均分所有分屏 |

## Prompt、搜索与字号

| 快捷键 | 操作 |
| --- | --- |
| `Cmd-Alt-N` | 上一条 prompt |
| `Cmd-Alt-O` | 下一条 prompt |
| `Cmd-F` | 开始搜索 |
| `Cmd-G` / `Cmd-Shift-G` | 下一个/上一个搜索结果 |
| `Cmd-=` / `Cmd--` | 放大/缩小字号 |
| `Cmd-0` | 恢复默认字号 |
| `Cmd-Shift-P` | 打开命令面板 |
| `Cmd-R` | 重载配置、主题和 shader |

## 配置同步

- 主配置：`~/.config/ghostty/config`
- 主题：`~/.config/ghostty/themes/*.conf`
- Shader：`~/.config/ghostty/shaders/*.glsl`
- 浅色主题：`liquid-light.conf`
- 深色主题：`liquid-dark.conf`

Ghostty 使用 `theme = light:...,dark:...` 监听 macOS 外观；shader 从当前画面和 cursor 颜色取样，不写死浅色或深色专用颜色，因此主题切换后视觉效果保持一致。配置文件和 shader 已纳入 dotfiles 仓库的同步范围。
