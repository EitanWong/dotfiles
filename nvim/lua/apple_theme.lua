local M = {}

function M.override()
  local value = vim.env.NVIM_THEME or vim.env.DOTFILES_APPEARANCE or require("dotfiles_settings").appearance()
  return (value == "dark" or value == "light") and value or nil
end

function M.setup()
  if M.override() then vim.o.background = M.override() end
  require("catppuccin").setup {
    flavour = "auto",
    background = { light = "latte", dark = "mocha" },
    transparent_background = vim.env.DOTFILES_OPAQUE ~= "1",
    float = { transparent = true, solid = true },
    term_colors = true,
    auto_integrations = true,
    lsp_styles = {
      underlines = {
        errors = { "undercurl" },
        hints = { "undercurl" },
        warnings = { "undercurl" },
        information = { "undercurl" },
      },
    },
    color_overrides = {
      mocha = {
        base = "#232629", mantle = "#1c1c1e", crust = "#111112",
        text = "#f0f2f4", subtext1 = "#c7c7cc", subtext0 = "#a1a1a6",
        surface0 = "#2c2c2e", surface1 = "#3a4a5e", surface2 = "#48484a",
        blue = "#75aaff", green = "#70d98c", red = "#ff6b63",
        yellow = "#ffd166", peach = "#ff9f0a", mauve = "#d2a1ff",
      },
      latte = {
        base = "#e5e5ea", mantle = "#f5f5f7", crust = "#dcdce0",
        text = "#1d1d1f", subtext1 = "#48484a", subtext0 = "#636366",
        surface0 = "#dcdce1", surface1 = "#c9ddf8", surface2 = "#bcbcc2",
        blue = "#1759a6", green = "#176b3a", red = "#b42318",
        yellow = "#795500", peach = "#9c4400", mauve = "#7437b8",
      },
    },
    custom_highlights = function(c)
      return {
        ["@module"] = { fg = c.mauve, italic = true },
        ["@type.builtin"] = { fg = c.peach, italic = true },
        FloatBorder = { fg = c.blue, bg = c.mantle },
        NormalFloat = { fg = c.text, bg = c.mantle },
        CursorLineNr = { fg = c.blue, bold = true },
        Pmenu = { fg = c.text, bg = c.mantle },
        PmenuSel = { fg = c.text, bg = c.surface1, bold = true },
        CmpItemMenu = { fg = c.subtext1 },
        CmpGhostText = { fg = c.subtext0, italic = true },
        CmpItemKindFunction = { fg = c.blue },
        CmpItemKindClass = { fg = c.peach },
        CmpItemKindSnippet = { fg = c.green },
        SnacksIndent = { fg = c.surface0 },
        SnacksIndentScope = { fg = c.blue },
        SnacksDashboardHeader = { fg = c.blue, bold = true },
        SnacksDashboardKey = { fg = c.blue, bold = true },
        TreesitterContext = { bg = c.mantle },
        TelescopeSelection = { fg = c.text, bg = c.surface1, bold = true },
        TelescopePromptTitle = { fg = c.base, bg = c.blue, bold = true },
        TelescopeBorder = { fg = c.surface2 },
        DapUIVariable = { fg = c.text },
        DapUIValue = { fg = c.green },
        DiagnosticUnderlineError = { undercurl = true, sp = c.red },
        ["@function.python"] = { fg = c.blue, bold = true },
        ["@variable.parameter.python"] = { fg = c.peach, italic = true },
        ["@type.python"] = { fg = c.yellow, bold = true },
        ["@keyword.import.python"] = { fg = c.mauve, bold = true },
        CmpItemAbbrMatch = { fg = c.blue, bold = true },
        CmpItemAbbrMatchFuzzy = { link = "CmpItemAbbrMatch" },
        ["@string.documentation.python"] = { fg = c.green, italic = true },
        ["@attribute.python"] = { fg = c.mauve },
        ["@attribute.builtin.python"] = { link = "@attribute.python" },
      }
    end,
  }
  vim.cmd.colorscheme("catppuccin")
end

return M
