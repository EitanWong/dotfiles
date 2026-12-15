# Dotfiles quick start

tmux 切窗口：Ctrl-A 后按 Ctrl-H / Ctrl-L。原来的 Alt+n/o 在前缀后改为切分屏。

方向：n ←、e ↓、i ↑、o →。能输入文字时按 Option/Alt 加这四个字母，单按仍打字。Ghostty 直接发送方向键，会占用这四个 Option 组合。
tmux 切分屏：Ctrl-A 后按方向字母；Neovim 切分屏：Ctrl-W 后按方向字母。Telescope 和代码补全用 Alt+i/e 选上/下项；Alt+u/d 滚动预览。Yazi 补全也可用 Ctrl-P 上移，避免 Ctrl-I 与 Tab 冲突。
原生菜单、Atuin 和 LazyGit 优先用 Ghostty 的 Option 组合。其他终端若不支持，请将这四组按键依次映射为左、下、上、右方向键。纯纵向列表不把左右当确认或取消。

本地交互 Zsh 默认进入 tmux。首次打开创建 main；再开终端会共享窗口列表，独立选中新窗口。关闭标签只断开客户端，exit 会结束当前 Shell。
tmux-auto off / tmux-auto on 控制以后新开的终端。单次绕过：DOTFILES_TMUX_MODE=off zsh。Ctrl-A d 分离。proj PATH 切换项目。
Ghostty 在 tmux 中：Cmd+D 左右分屏，Cmd+Shift+D 上下分屏，Cmd+Shift+T 新窗口。Cmd+T 和 Cmd+W 仍由 Ghostty 管理。

输入 task 和空格，停一下看候选；按 Tab 补全。运行 git status 后看简写提示。
Ctrl-R 查本地历史，选中后先回到命令行。未导入旧记录，未开启云同步。
空启动 nvim：f 找文件，/ 搜索，k 查键位，c 查命令。终端输入 help 查看整套说明；Yazi 顶栏仍显示 g 和 F1。
tmux 中先按 Ctrl-A 再按 Space，w 选窗口，p 选分屏。未安装插件时使用原生菜单，Ctrl-A I 安装 TPM 插件。
临时使用旧版补全与历史：DOTFILES_COMPLETION=classic DOTFILES_HISTORY=fzf zsh

在终端输入 help，搜「分屏」「测试」「找文件」。上下键选择，Enter 只显示用法，Esc 取消。没有 fzf 时输入 guide 分屏。

| 现在在哪 | 试一下 | 下一步 |
| --- | --- | --- |
| Zsh | 输入 task 再加空格，按 Tab | 看任务说明；行尾按 → 接受建议，Enter 才执行 |
| Yazi | 按 g 停一下 | 选跳转目标，Esc 返回，F1 查当前面板 |
| Neovim | 正常模式按 Space 等一下 | h 查按键，Shift+h 查命令，Esc 返回 |
| tmux | 先按 Ctrl-A，松开再按空格 | 菜单中选分屏或窗口，Esc 返回 |

旧终端请先新开一个 Zsh，再运行 dots doctor。旧版检查命令可能关闭 tmux。

## 先看位置

运行 whereami。它会显示当前目录、项目根目录、Git 分支和 tmux 上下文。

## 查找命令和快捷键

运行 guide。有 fzf 时会打开可搜索的统一菜单，没有 fzf 时自动显示完整文本列表。

也可以按工具查看帮助。

    dothelp project
    dothelp tmux
    dothelp nvim
    dothelp yazi
    dothelp zsh

## 进入项目

运行 proj。选择项目后会进入对应的 tmux session。项目根目录默认是 ~/Documents/Projects，可以用 DOTFILES_PROJECT_ROOTS 扩展。

## 常用操作

    task test
    task format
    task lint
    wt list

## 核心快捷键

| 场景 | 快捷键 |
| --- | --- |
| tmux 前缀 | Ctrl-A |
| tmux Pane 方向 | Ctrl-A n/e/i/o |
| tmux Session | Ctrl-A s |
| 浮动 Session 选择器 | Ctrl-A Ctrl-S |
| 保存 tmux 会话 | Ctrl-A S |
| Neovim 操作菜单 | Space |
| 搜索 Neovim 快捷键 | Space h |
| 整套 dotfiles 帮助 | help |
| Shell 历史搜索 | Ctrl-R |

## 视觉语言

颜色语义保持一致。蓝色表示焦点和主要动作，绿色表示成功，黄色表示警告，红色表示错误，灰色表示次要信息。Ghostty、tmux、Neovim 和 Yazi 共用浅色与深色的 Apple 风格中性色。

## 自检

运行 dots doctor。
