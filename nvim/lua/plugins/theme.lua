local t = require("dotfiles_settings").t
local ctrl_i_csi_u = "\27[105;5u"

return {
  {
    "folke/snacks.nvim", priority = 1000, lazy = false,
    opts = {
      picker = {
        ui_select = true,
        win = {
          input = {
            keys = {
              ["<Up>"] = { "list_up", mode = { "i", "n" } },
              [ctrl_i_csi_u] = { "list_up", mode = { "i", "n" } },
              ["<Down>"] = { "list_down", mode = { "i", "n" } },
              ["<M-i>"] = { "list_up", mode = { "i", "n" } },
              ["<M-e>"] = { "list_down", mode = { "i", "n" } },
              ["<C-p>"] = { "history_back", mode = { "i", "n" } },
              ["<C-n>"] = { "history_forward", mode = { "i", "n" } },
              ["<C-e>"] = { "list_down", mode = { "i", "n" } },
            },
          },
          list = { keys = {
            ["<Up>"] = "list_up",
            [ctrl_i_csi_u] = "list_up",
            ["<Down>"] = "list_down",
            ["i"] = "list_up",
            ["e"] = "list_down",
            ["<C-e>"] = "list_down",
          } },
        },
      },
      indent = {
        enabled = true,
        scope = { enabled = true },
        animate = {
          enabled = vim.env.DOTFILES_REDUCE_MOTION ~= "1" and not vim.env.SSH_CONNECTION
            and #vim.api.nvim_list_uis() > 0,
          duration = { step = 8, total = 96 },
        },
      },
      input = { enabled = true },
      notifier = { enabled = true, timeout = 2200, style = "compact" },
      dashboard = {
        enabled = true,
        preset = {
          header = t("Workspace   ·   Neovim", "工作区   ·   Neovim"),
          keys = {
            { key = "f", desc = t("Find files", "查找文件"), action = ":Telescope find_files" },
            { key = "r", desc = t("Recent files", "最近文件"), action = ":Telescope oldfiles" },
            { key = "/", desc = t("Search project", "搜索项目"), action = ":Telescope live_grep" },
            { key = "k", desc = t("Keyboard shortcuts", "快捷键"), action = ":Telescope keymaps" },
            { key = "c", desc = t("Commands", "命令"), action = ":Telescope commands" },
            { key = "a", desc = t("New file", "新建文件"), action = ":enew" },
            { key = "q", desc = t("Quit", "退出"), action = ":qa" },
          },
        },
      },
    },
  },
  {
    "catppuccin/nvim", name = "catppuccin", lazy = false, priority = 1000,
    config = function() require("apple_theme").setup() end,
  },
  {
    "f-person/auto-dark-mode.nvim", event = "VimEnter",
    cond = function()
      local system = vim.uv.os_uname().sysname
      return not require("apple_theme").override() and not vim.env.SSH_CONNECTION
        and (system ~= "Linux" or vim.fn.executable("dbus-send") == 1)
        and (vim.fn.has("win32") == 1 or vim.uv.getuid() ~= 0)
    end,
    opts = { update_interval = 3000, fallback = "dark" },
  },
  {
    "folke/which-key.nvim", event = "VeryLazy",
    opts = {
      preset = "helix", delay = 0,
      triggers = {
        { "<auto>", mode = "nxso" },
        { "s", mode = "n" },
        { "t", mode = "nx" },
      },
      win = { border = "rounded", padding = { 1, 2 }, title = true },
      show_help = true, show_keys = true,
      sort = {
        "local", "order", function(item)
          return ({ h = 0, H = 1, ["?"] = 2, r = 3 })[item.key] or 4
        end,
        "group", "alphanum", "mod",
      },
      spec = {
        { "s", group = t("Split window", "拆分窗口") },
        { "sn", desc = t("Split left", "向左分屏") },
        { "se", desc = t("Split down", "向下分屏") },
        { "si", desc = t("Split up", "向上分屏") },
        { "so", desc = t("Split right", "向右分屏") },
        { mode = { "n", "x" },
          { "t", group = t("Tabs · or type a character to seek", "标签 · 或输入字符查找") },
          { "tt", desc = t("New tab", "新标签") },
          { "tT", desc = t("Duplicate tab", "在新标签打开当前文件") },
          { "tn", desc = t("Previous tab", "上个标签") },
          { "to", desc = t("Next tab", "下个标签") },
          { "tN", desc = t("Move tab left", "左移标签") },
          { "tO", desc = t("Move tab right", "右移标签") },
        },
        { "<leader>z", mode = { "n", "x" }, group = t("Move lines · i/e", "移动行 · i/e") },
        { "<leader>w", group = t("Windows · n/e/i/o", "窗口 · n/e/i/o") },
        { "<leader>g", group = "Git" },
        { "<leader>t", group = t("Tests & preferences", "测试与偏好") },
        { "<leader>D", group = t("Debug", "调试") },
        { "<leader>e", desc = t("Find files", "查找文件") },
        { "<leader>/", desc = t("Search project", "搜索项目") },
        { "<leader>y", desc = t("Yazi file manager", "Yazi 文件管理器") },
        { "<leader>c", desc = t("Comment", "注释") },
        { "<leader>A", mode = { "n", "x" }, group = t("AI assistant", "AI 助手") },
        { "<leader>s", desc = t("Run nearest test", "运行最近的测试") },
      },
    },
    keys = {
      { "<M-h>", function() require("which-key").show { keys = "<leader>" } end,
        desc = t("Show Neovim shortcut menu", "显示 Neovim 快捷键菜单") },
      { "<leader>H", function() require("telescope.builtin").commands() end,
        desc = t("Search commands", "搜索命令") },
      { "<leader>h", function() require("telescope.builtin").keymaps { prompt_title = t("Neovim Keymaps", "Neovim 快捷键") } end,
        desc = t("Search shortcuts", "搜索快捷键") },
    },
  },
}
