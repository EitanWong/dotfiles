# 从这里开始

**Mac 首次安装**　按照 [README 的安装步骤](README.md) 克隆仓库，运行 `sh install.sh --macos`。安装完成后保留克隆目录，打开新的 Ghostty 窗口。

使用本地源码时，在配置根目录运行「sh install.sh --macos」补齐工具并安装。工具已齐全时可用「sh install.sh --starter」。两者都需要联网下载缺少的插件。「sh install.sh --check」只检查必要文件、命令和基础兼容性。

**语言 / Language**　Option-S → 设置 → 界面语言，或 Neovim 运行 :DotfilesSettings。支持跟随系统、简体中文和 English。重新打开终端与 Neovim 生效。

Option-S → Settings → Language. Choose Follow system, English or 简体中文. Reopen your terminal and Neovim after switching.

按 **Ctrl-A** 后松开，先看可用操作，再按一个键。按 **Esc** 取消。熟悉后可以连按，无需等菜单出现。

- Herdr 中按 **t** 打开开始菜单，**l** 查别名，**?** 查看完整键表。仓库使用官方 Herdr，按 **Ctrl-A** 后再按 **?** 展开键表。
- 独立 Zsh 中可选 **t**、**l** 和 **?**。即使命令只写了一半，取消后也能接着写。
- Neovim 普通模式按 **Space** 看操作，再按 **z** 看移动行的选项。**Space A** 查看 AI 操作，**Space V** 全选匹配项。Yazi 按 **g** 看跳转，**c** 看复制。LazyGit 在底部显示当前操作，按 **Alt-H** 查键位。

**按住 Option，轻按 S 打开菜单。** Mac 上 Option（⌥）就是 Alt。下面的 Alt-S 和 Alt-H 都是同时按，不需要 Shift。Ghostty 也保留了 ⌘ /。在 Zsh 里可以输入 `start` 再回车。

| 想做什么 | 同时按 | 用在哪里 |
| --- | --- | --- |
| 上一项 / 下一项 | Ctrl-I / Ctrl-E | Ghostty 里的列表、补全和历史记录 |
| 打开开始菜单 | ⌥ S | Herdr 和 Zsh |
| 查看当前工具的操作 | ⌥ H | Zsh、Neovim 普通模式、Yazi 文件列表、LazyGit |
| 向左、下、上、右移动 | ⌥ N / E / I / O | Ghostty 将它们发成四个方向键 |

## 试一试，不需要先学命令

1. 选「浏览文件」，按回车。按 Ctrl-E 选下一项，Ctrl-I 回到上一项，右边显示预览。
2. 按 `q` 退出。如果有后台任务，选 N 等它完成，再按一次 `q`。
3. 再按 Alt-S，输入 `AI`，按回车选择已安装的助手。需要登录时请使用自己的账户。

菜单里按 Esc 取消。按 Alt-H 看当前工具的帮助。Herdr 里按 Ctrl-A，松开，再按 ? 查看所有快捷键。

## 输入完整命令也可以

输入 `clear` 并回车，终端会先清屏，再提示下次可以用 `c`。直接输入 `c` 清屏，不再重复提示。

按住 Ctrl，轻按 A，松开后按小写 `l`（List）就能查别名。也可以在开始菜单选择「查找别名」。输入 `clear` 或 `git` 筛选，按 Ctrl-I 选上一项，Ctrl-E 选下一项。回车只显示内容，不执行。按 Esc 返回。

Herdr 弹窗读取配置里定义的别名。查看当前窗口临时加的别名时，在这个窗口输入 `aliases` 或 `aliases git`。要一次列出全部，输入 `aliases | cat`。列表包含普通别名、全局别名和后缀别名。

## 管理 AI 助手

- 选择「查看当前模型」查看本机 Magpie 服务状态和 Codex、Claude Code 的模型。也可输入 `start --models`。这里不会发送对话。
- 选择「管理模型」或在 Herdr 里按 Ctrl-A 再按 m 打开 Magpie。调整后重新打开需要更换模型的助手。未安装 Magpie 时，仍可直接使用本地助手。
- 选择「切换项目」打开 Orca 的本地项目。选择「打开项目」查找 `~/Documents/Projects` 下的 Git 项目。目录为空时直接使用「浏览文件」。
- Neovim 里先按 Esc，再输入 `:wq` 并回车保存退出。只查看了文件时用 `:q`。

## 外观与速度

蓝色表示当前选择，红色表示错误。Ghostty 跟随系统外观。命令行执行 `DOTFILES_REDUCE_MOTION=1 nvim` 可关闭新的缩进动效，Ghostty 的快速终端动画时长可单独设为 0。用 `start --language zh-CN`、`start --language en` 或 `start --language auto` 保存语言偏好。服务状态只在选择查看时读取。

## 熟悉之后再用的快捷键

方向：n ←、e ↓、i ↑、o →。能输入文字时按 Option/Alt 加这四个字母，单按仍打字。Ghostty 直接发送方向键，会占用这四个 Option 组合。
需要跨工具操作时先按 Ctrl-A。独立 Zsh 和 Herdr 都支持 Ctrl-A 后按 t 打开开始菜单、按 l 查别名、按 ? 查帮助。Herdr 会从编辑器和其他面板接收前缀。应用内原有的 Space、g 等菜单保留。
Ghostty 单独处理 Ctrl-I 和 Ctrl-E，Tab 仍用于补全。Neovim 用 Space 再按 Ctrl-I 前进到下一个跳转位置，Space z i / e 上移或下移代码行。LazyGit 提交列表用 Ctrl-K / Ctrl-J 移动提交，浏览时只用 Ctrl-I / Ctrl-E。
在不能区分 Ctrl-I 与 Tab 的终端里，用 Option-I / Option-E 作为备用。

本地交互式 Zsh 自动进入 Herdr。运行 herdr-auto off 关闭，herdr-auto on 恢复。
临时跳过自动进入可运行 DOTFILES_HERDR_MODE=off zsh。
在 Herdr 内按 Ctrl-A，松开再按下表按键。按 ? 可查看实时帮助。

| 按键 | 操作 |
| --- | --- |
| n / e / i / o | 左、下、上、右移动，按 Shift 交换位置 |
| - / = / z | 向右分屏、向下分屏、缩放 |
| t / l | 开始菜单、查找别名 |
| h / Ctrl-I / Ctrl-E | 新建、上一个、下一个标签，旧的 Ctrl-H / Ctrl-L 仍可用 |
| s / f / Space | 工作区列表、模糊搜索、面板与 Agent 导航 |
| a / d | 创建工作区、分离并保持会话 |
| [ / Shift-F | 复制模式、用 fzf 搜索回滚内容并复制 |
| p | 工作区有运行中的 Agent 时，选择其相关文件并在 Neovim 侧栏打开，输入文件名可搜索整个仓库 |
| Shift-P / g | 临时 Shell、LazyGit |
| v / Shift-V / Shift-A | Neovim 侧栏、审查改动、标注所选文本 |
| Shift-C | 选择 Agent。普通面板也能运行 ha 或 ha codex |
| Alt-P / Alt-Shift-P | 把当前屏幕或近期历史保存到家目录 |

在 Herdr 内，Ctrl-A 后按 n/e/i/o 会先切换 Neovim 分窗，到边缘再切换 Herdr 面板，最外侧停住。Neovim 普通模式下也可以用 Ctrl-W 或 Space w 后接同样的方向键。

Neovim 里按 Space ac 添加评论，Space al 查看评论，Space ai 引用当前行或选区。Space as 将评论粘贴到 Agent 输入框，Space aS 会直接提交。

Ghostty 的 Cmd+D、Cmd+Shift+D 和 Cmd+Shift+T 分别向 Herdr 发送右分屏、下分屏和新标签快捷键。在普通 Shell 中使用 Cmd+反斜杠或 Cmd+Shift+反斜杠做原生分屏。
Herdr 保持会话，重启时可恢复布局及带原生会话引用的 Agent。默认不保存终端正文。使用 herdr integration status 和 herdr plugin list 查看集成。

输入 task 和空格，停一下看候选；按 Tab 补全。运行 git status 后看简写提示。
Ctrl-R 查本地历史，选中后先回到命令行。未导入旧记录，未开启云同步。
空启动 nvim：f 找文件，/ 搜索，k 查键位，c 查命令。终端输入 help 查看整套说明；Yazi 顶栏显示退出和帮助键。
临时使用旧版补全与历史：DOTFILES_COMPLETION=classic DOTFILES_HISTORY=fzf zsh

在终端输入 help，搜「分屏」「测试」「找文件」。上下键选择，Enter 只显示用法，Esc 取消。没有 fzf 时输入 guide 分屏。

| 现在在哪 | 试一下 | 下一步 |
| --- | --- | --- |
| Zsh | 输入 task 再加空格，按 Tab | 看任务说明；行尾按 → 接受建议，Enter 才执行 |
| Yazi | 按 g 停一下 | 选跳转目标，Esc 返回，Alt-H 查当前面板 |
| Neovim | 正常模式按 Space 等一下 | h 查按键，Shift+h 查命令，Esc 返回 |
| Herdr | dothelp herdr | herdr workspace list 列出工作区 |


## Ghostty、Orca 与 Herdr

在 Ghostty 中按 Cmd+← 或 Cmd+→ 跳到行首或行尾。Herdr 窗口标题显示工作区和标签名。

Orca 内置终端保留原生 Shell 和 Agent 管理。运行 hp 将当前目录交给已经运行的 Herdr，也可用 hp "项目路径"。它会选中 Herdr 中对应的工作区，当前终端仍留在原目录。若服务还没启动，先在 Ghostty 中打开 Herdr。

在 Herdr 中按 Ctrl-A 再按 u，或输入 proj --orca，选择 Orca 登记的本地项目。普通 Zsh 中的 proj --orca 只切换目录。选择器跳过归档、远程和已不存在的目录，按路径去重，不会新建 Orca worktree。

## 先看位置

运行 whereami。它会显示当前目录、项目根目录、Git 分支和 herdr 上下文。

## 查找命令和快捷键

运行 guide。有 fzf 时会打开可搜索的统一菜单，没有 fzf 时自动显示完整文本列表。

也可以按工具查看帮助。

    dothelp project
    dothelp herdr
    dothelp nvim
    dothelp yazi
    dothelp zsh

## 进入项目

运行 proj 或 proj PATH。在 Herdr 内打开工作区，安装 jq 后会复用同一路径的工作区。在普通 Shell 中直接切换目录。

## 常用操作

    task test
    task format
    task lint
    wt list

## 核心快捷键

| 场景 | 快捷键 |
| --- | --- |
| Neovim 操作菜单 | Space |
| 搜索 Neovim 快捷键 | Space h |
| 整套 dotfiles 帮助 | help |
| Shell 历史搜索 | Ctrl-R |

## 视觉语言

颜色语义保持一致。蓝色表示焦点和主要动作，绿色表示成功，黄色表示警告，红色表示错误，灰色表示次要信息。Ghostty、Neovim 和 Yazi 共用浅色与深色的 Apple 风格中性色。

## 自检

运行 dots doctor。
