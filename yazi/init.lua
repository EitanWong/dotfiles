local ok, git = pcall(require, "git")
if ok then git:setup { order = 0 } end

require("folder-rules"):setup()

local ready, yatline = pcall(require, "yatline")
if ready then
  yatline:setup {
    style_a = { fg = "#ffffff", bg = "#0056ad", bg_mode = { normal = "#0056ad", select = "#805600", un_set = "#b4232e" } },
    style_b = { fg = "#f5f5f7", bg = "#343436" },
    header_line = {
      left = { section_a = { { type = "line", name = "tabs" } } },
      right = { section_b = { { type = "string", custom = true, name = "g Jump   F1 Help" } } },
    },
  }
end
