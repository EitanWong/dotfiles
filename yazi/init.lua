local ok, git = pcall(require, "git")
if ok then git:setup { order = 0 } end

require("folder-rules"):setup()

local ready, yatline = pcall(require, "yatline")
if ready then
  local zh = (os.getenv("DOTFILES_LANGUAGE") or os.getenv("LANG") or ""):match("^zh")
  yatline:setup {
    style_a = { fg = "#ffffff", bg = "#1759a6", bg_mode = { normal = "#1759a6", select = "#795500", un_set = "#b42318" } },
    style_b = { fg = "#f5f5f7", bg = "#232629" },
    header_line = {
      left = { section_a = { { type = "line", name = "tabs" } } },
      right = { section_b = { { type = "string", custom = true, name = zh and "Ctrl-I/E 浏览  g 跳转  c 复制  Alt-H 帮助  q 退出" or "Ctrl-I/E Browse  g Go  c Copy  Alt-H Help  q Quit" } } },
    },
  }
end
